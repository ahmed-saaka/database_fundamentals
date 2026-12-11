-- ============================================================
-- Akoma Fitness Studio
-- PostgreSQL Database Schema
-- File: 01_schema.sql
-- Names follow the MODEL.md working copy (session_status,
-- booking_status, delivery_mode, audit_log_id, action_type,
-- action_timestamp, member_note_id, batch_id, and so on).
-- ============================================================

-- btree_gist is needed for GiST exclusion constraints that combine
-- equality on an identifier with a range overlap check.
CREATE EXTENSION IF NOT EXISTS btree_gist;

BEGIN;

-- ============================================================
-- SECTION 1: TABLES
-- Tables are created in dependency order, so referenced tables
-- come before the tables that refer to them.
-- ============================================================

-- ------------------------------------------------------------
-- 1.1 ACTOR
-- Staff members or system processes responsible for changes.
-- Inactive actors cannot perform new operations, but their
-- historical records are kept.
-- ------------------------------------------------------------
CREATE TABLE actor (
    actor_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    actor_name VARCHAR(150) NOT NULL,
    actor_type VARCHAR(20) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT chk_actor_type
        CHECK (actor_type IN ('USER', 'SYSTEM'))
);

-- ------------------------------------------------------------
-- 1.2 MEMBER
-- Registered studio members. Members are deactivated, never deleted.
-- date_joined uses the studio's Africa/Accra business date.
-- ------------------------------------------------------------
CREATE TABLE member (
    member_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(30),
    date_joined DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- ------------------------------------------------------------
-- 1.3 TRAINER
-- Studio trainers. Trainers are deactivated, never deleted.
-- ------------------------------------------------------------
CREATE TABLE trainer (
    trainer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(30),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- ------------------------------------------------------------
-- 1.4 MEMBERSHIP_PLAN
-- Plan definitions. billing_type is MONTHLY, CLASS_PACK or
-- PAY_AS_YOU_GO. classes_included is set only for CLASS_PACK
-- plans and is NULL otherwise.
-- ------------------------------------------------------------
CREATE TABLE membership_plan (
    plan_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_name VARCHAR(100) NOT NULL UNIQUE,
    billing_type VARCHAR(20) NOT NULL,
    classes_included INTEGER,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT chk_plan_billing_type
        CHECK (billing_type IN ('MONTHLY', 'CLASS_PACK', 'PAY_AS_YOU_GO')),

    CONSTRAINT chk_plan_classes_included
        CHECK (
            (billing_type = 'CLASS_PACK' AND classes_included IS NOT NULL AND classes_included > 0)
            OR
            (billing_type <> 'CLASS_PACK' AND classes_included IS NULL)
        )
);

-- ------------------------------------------------------------
-- 1.5 CLASS_TYPE
-- Kinds of class, for example Pilates or Strength.
-- ------------------------------------------------------------
CREATE TABLE class_type (
    class_type_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);


CREATE OR REPLACE FUNCTION prevent_invalid_membership_history_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF EXISTS (
            SELECT 1
            FROM booking
            WHERE member_plan_id = OLD.member_plan_id
        ) THEN
            RAISE EXCEPTION
                'Membership history referenced by bookings cannot be deleted.';
        END IF;

        RETURN OLD;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM booking b
        WHERE b.member_plan_id = OLD.member_plan_id
          AND (
              b.member_id <> NEW.member_id
              OR NOT (NEW.valid_period @>
                  (
                      SELECT (cs.start_time AT TIME ZONE 'Africa/Accra')::date
                      FROM class_session cs
                      WHERE cs.session_id = b.session_id
                  )
              )
          )
    ) THEN
        RAISE EXCEPTION
            'Membership changes would invalidate an existing booking.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM booking
        WHERE member_plan_id = OLD.member_plan_id
    )
    AND NEW.plan_id <> OLD.plan_id THEN
        RAISE EXCEPTION
            'The plan of membership history referenced by bookings cannot be changed.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prevent_invalid_membership_history_changes
BEFORE UPDATE OR DELETE
ON member_plan_history
FOR EACH ROW
EXECUTE FUNCTION prevent_invalid_membership_history_changes();




-- ------------------------------------------------------------
-- 1.6 ROOM
-- Physical rooms used by in-person sessions.
-- ------------------------------------------------------------
CREATE TABLE room (
    room_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    room_name VARCHAR(100) NOT NULL UNIQUE,
    capacity INTEGER NOT NULL,

    CONSTRAINT chk_room_capacity
        CHECK (capacity > 0)
);

-- ------------------------------------------------------------
-- 1.7 PLAN_PRICE_HISTORY
-- Plan prices with effective periods. A half-open daterange
-- [start, end) means one price can end on the day the next one starts.
-- ------------------------------------------------------------
CREATE TABLE plan_price_history (
    price_history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_id BIGINT NOT NULL,
    amount NUMERIC(12, 2) NOT NULL,
    valid_period DATERANGE NOT NULL,
    created_by_actor_id BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_price_plan
        FOREIGN KEY (plan_id)
        REFERENCES membership_plan (plan_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_price_actor
        FOREIGN KEY (created_by_actor_id)
        REFERENCES actor (actor_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_price_amount
        CHECK (amount > 0),

    CONSTRAINT chk_price_valid_period
        CHECK (
            NOT isempty(valid_period)
            AND lower_inc(valid_period)
            AND NOT upper_inc(valid_period)
            AND lower(valid_period) IS NOT NULL
        ),

    -- Two prices for the same plan may not cover the same date.
    CONSTRAINT ex_plan_price_period
        EXCLUDE USING GIST (
            plan_id WITH =,
            valid_period WITH &&
        )
);

-- ------------------------------------------------------------
-- 1.8 MEMBER_PLAN_HISTORY
-- Membership periods held by each member. A plan change closes
-- the old period and opens a new one.
-- ------------------------------------------------------------
CREATE TABLE member_plan_history (
    member_plan_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id BIGINT NOT NULL,
    plan_id BIGINT NOT NULL,
    valid_period DATERANGE NOT NULL,
    changed_by_actor_id BIGINT NOT NULL,

    CONSTRAINT fk_member_plan_member
        FOREIGN KEY (member_id)
        REFERENCES member (member_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_member_plan_plan
        FOREIGN KEY (plan_id)
        REFERENCES membership_plan (plan_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_member_plan_actor
        FOREIGN KEY (changed_by_actor_id)
        REFERENCES actor (actor_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_member_plan_valid_period
        CHECK (
            NOT isempty(valid_period)
            AND lower_inc(valid_period)
            AND NOT upper_inc(valid_period)
            AND lower(valid_period) IS NOT NULL
        ),

    -- Lets booking and payment rows reference (membership, member) as a pair.
    CONSTRAINT uq_member_plan_reference
        UNIQUE (member_plan_id, member_id),

    -- A member's membership periods may not overlap.
    CONSTRAINT ex_member_plan_period
        EXCLUDE USING GIST (
            member_id WITH =,
            valid_period WITH &&
        );


CREATE TRIGGER trg_prevent_invalid_membership_history_changes
BEFORE UPDATE OR DELETE
ON member_plan_history
FOR EACH ROW
EXECUTE FUNCTION prevent_invalid_membership_history_changes();



-- ------------------------------------------------------------
-- 1.9 CLASS_SESSION
-- Scheduled sessions. session_status is DRAFT, SCHEDULED,
-- COMPLETED or CANCELLED. delivery_mode is IN_PERSON or VIRTUAL.
-- ------------------------------------------------------------
CREATE TABLE class_session (
    session_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_type_id BIGINT NOT NULL,
    room_id BIGINT,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    capacity INTEGER NOT NULL,
    delivery_mode VARCHAR(20) NOT NULL,
    meeting_url TEXT,
    session_status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',

    CONSTRAINT fk_session_class_type
        FOREIGN KEY (class_type_id)
        REFERENCES class_type (class_type_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_session_room
        FOREIGN KEY (room_id)
        REFERENCES room (room_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_session_capacity
        CHECK (capacity > 0),

    CONSTRAINT chk_session_time
        CHECK (end_time > start_time),

    CONSTRAINT chk_session_delivery_mode
        CHECK (delivery_mode IN ('IN_PERSON', 'VIRTUAL')),

    CONSTRAINT chk_session_status
        CHECK (session_status IN ('DRAFT', 'SCHEDULED', 'COMPLETED', 'CANCELLED')),

    -- In-person sessions need a room and no meeting link.
    -- Virtual sessions need a meeting link and no room.
    CONSTRAINT chk_session_delivery_details
        CHECK (
            (delivery_mode = 'IN_PERSON' AND room_id IS NOT NULL AND meeting_url IS NULL)
            OR
            (delivery_mode = 'VIRTUAL' AND room_id IS NULL AND meeting_url IS NOT NULL)
        )
);

-- ------------------------------------------------------------
-- 1.10 SESSION_TRAINER
-- Trainer assignments. Assignments are kept as history.
-- ------------------------------------------------------------
CREATE TABLE session_trainer (
    session_id BIGINT NOT NULL,
    trainer_id BIGINT NOT NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_session_trainer
        PRIMARY KEY (session_id, trainer_id),

    CONSTRAINT fk_session_trainer_session
        FOREIGN KEY (session_id)
        REFERENCES class_session (session_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_session_trainer_trainer
        FOREIGN KEY (trainer_id)
        REFERENCES trainer (trainer_id)
        ON DELETE RESTRICT
);

-- ------------------------------------------------------------
-- 1.11 BOOKING
-- A member's reservation for a session. booking_status is
-- BOOKED, CANCELLED or LATE_CANCELLED. A new booking must start
-- as BOOKED; this is enforced by validate_booking(), not by a
-- table constraint, so that later cancellations remain possible.
-- ------------------------------------------------------------
CREATE TABLE booking (
    booking_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id BIGINT NOT NULL,
    session_id BIGINT NOT NULL,
    member_plan_id BIGINT NOT NULL,
    booking_datetime TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    booking_status VARCHAR(20) NOT NULL DEFAULT 'BOOKED',

    CONSTRAINT fk_booking_member
        FOREIGN KEY (member_id)
        REFERENCES member (member_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_booking_session
        FOREIGN KEY (session_id)
        REFERENCES class_session (session_id)
        ON DELETE RESTRICT,

    -- The membership must belong to the same member as the booking.
    CONSTRAINT fk_booking_member_plan
        FOREIGN KEY (member_plan_id, member_id)
        REFERENCES member_plan_history (member_plan_id, member_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_booking_status
        CHECK (booking_status IN ('BOOKED', 'CANCELLED', 'LATE_CANCELLED')),

    CONSTRAINT uq_booking_reference
        UNIQUE (booking_id, member_id)
);

-- A member may hold only one active (BOOKED) booking per session.
-- Cancelled bookings stay in the table.
CREATE UNIQUE INDEX uq_booking_active_member_session
    ON booking (member_id, session_id)
    WHERE booking_status = 'BOOKED';

-- ------------------------------------------------------------
-- 1.12 BOOKING_STATUS_HISTORY
-- Every booking creation and status change. The first event for
-- each booking has old_status NULL.
-- ------------------------------------------------------------
CREATE TABLE booking_status_history (
    status_history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id BIGINT NOT NULL,
    old_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actor_id BIGINT NOT NULL,

    CONSTRAINT fk_booking_history_booking
        FOREIGN KEY (booking_id)
        REFERENCES booking (booking_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_booking_history_actor
        FOREIGN KEY (actor_id)
        REFERENCES actor (actor_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_booking_history_old_status
        CHECK (old_status IS NULL OR old_status IN ('BOOKED', 'CANCELLED', 'LATE_CANCELLED')),

    CONSTRAINT chk_booking_history_new_status
        CHECK (new_status IN ('BOOKED', 'CANCELLED', 'LATE_CANCELLED')),

    CONSTRAINT chk_booking_history_transition
        CHECK (old_status IS DISTINCT FROM new_status)
);

-- Exactly one initial event per booking.
CREATE UNIQUE INDEX uq_booking_history_initial_event
    ON booking_status_history (booking_id)
    WHERE old_status IS NULL;

-- ------------------------------------------------------------
-- 1.13 ATTENDANCE
-- Whether a member attended a booked session. At most one record
-- per booking.
-- ------------------------------------------------------------
CREATE TABLE attendance (
    attendance_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id BIGINT NOT NULL UNIQUE,
    attendance_status VARCHAR(20) NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    recorded_by_actor_id BIGINT NOT NULL,

    CONSTRAINT fk_attendance_booking
        FOREIGN KEY (booking_id)
        REFERENCES booking (booking_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_actor
        FOREIGN KEY (recorded_by_actor_id)
        REFERENCES actor (actor_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_attendance_status
        CHECK (attendance_status IN ('ATTENDED', 'ABSENT'))
);

-- ------------------------------------------------------------
-- 1.14 PAYMENT
-- Money actually received. The booking reference is optional.
-- When it is given, the booking must belong to the same member.
-- ------------------------------------------------------------
CREATE TABLE payment (
    payment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id BIGINT NOT NULL,
    member_plan_id BIGINT NOT NULL,
    booking_id BIGINT,
    amount_paid NUMERIC(12, 2) NOT NULL,
    payment_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(30) NOT NULL,
    payment_reference VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payment_member
        FOREIGN KEY (member_id)
        REFERENCES member (member_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_payment_member_plan
        FOREIGN KEY (member_plan_id, member_id)
        REFERENCES member_plan_history (member_plan_id, member_id)
        ON DELETE RESTRICT,

    -- MATCH SIMPLE: this check is skipped when booking_id is NULL.
    CONSTRAINT fk_payment_booking
        FOREIGN KEY (booking_id, member_id)
        REFERENCES booking (booking_id, member_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_payment_amount
        CHECK (amount_paid > 0)
);

-- ------------------------------------------------------------
-- 1.15 NOTE_CATEGORY
-- Categories for member notes. Deactivate, never delete.
-- ------------------------------------------------------------
CREATE TABLE note_category (
    category_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- ------------------------------------------------------------
-- 1.16 MEMBER_NOTE
-- Notes about a member. Corrections are added as new notes.
-- ------------------------------------------------------------
CREATE TABLE member_note (
    member_note_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    note_text TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_actor_id BIGINT NOT NULL,

    CONSTRAINT fk_member_note_member
        FOREIGN KEY (member_id)
        REFERENCES member (member_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_member_note_category
        FOREIGN KEY (category_id)
        REFERENCES note_category (category_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_member_note_actor
        FOREIGN KEY (created_by_actor_id)
        REFERENCES actor (actor_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_member_note_text
        CHECK (length(btrim(note_text)) > 0)
);



-- ------------------------------------------------------------
-- 1.17 AUDIT_LOG
-- Important changes to business records.
-- Exceptional corrections must include a reason.
-- ------------------------------------------------------------
CREATE TABLE audit_log (
    audit_log_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    actor_id BIGINT NOT NULL,
    action_type VARCHAR(20) NOT NULL,
    entity_name VARCHAR(100) NOT NULL,
    record_id BIGINT NOT NULL,
    old_values JSONB,
    new_values JSONB,
    change_reason TEXT,
    action_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_audit_actor
        FOREIGN KEY (actor_id)
        REFERENCES actor (actor_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_audit_action_type
        CHECK (action_type IN ('INSERT', 'UPDATE', 'DELETE')),

    CONSTRAINT chk_audit_change_reason
        CHECK (
            change_reason IS NULL
            OR length(btrim(change_reason)) > 0
        )
);




-- ------------------------------------------------------------
-- 1.18 IMPORT_BOOKING_RAW
-- Original imported booking rows, kept as evidence.
-- ------------------------------------------------------------
CREATE TABLE import_booking_raw (
    source_raw_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    batch_id VARCHAR(100) NOT NULL,
    source_file VARCHAR(255) NOT NULL,
    source_row_number INTEGER NOT NULL,
    raw_data JSONB NOT NULL,
    imported_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_import_source_row_number
        CHECK (source_row_number > 0),

    CONSTRAINT uq_import_source_row
        UNIQUE (batch_id, source_file, source_row_number)
);

-- ------------------------------------------------------------
-- 1.19 DATA_QUARANTINE
-- Imported rows that failed validation. A row is resolved when
-- resolved_at and resolved_by_actor_id are both set.
-- ------------------------------------------------------------
CREATE TABLE data_quarantine (
    quarantine_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_raw_id BIGINT NOT NULL,
    issue_code VARCHAR(100) NOT NULL,
    issue_description TEXT NOT NULL,
    quarantined_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMPTZ,
    resolved_by_actor_id BIGINT,

    CONSTRAINT fk_quarantine_raw
        FOREIGN KEY (source_raw_id)
        REFERENCES import_booking_raw (source_raw_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_quarantine_actor
        FOREIGN KEY (resolved_by_actor_id)
        REFERENCES actor (actor_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_quarantine_issue
        UNIQUE (source_raw_id, issue_code),

    CONSTRAINT chk_quarantine_resolution
        CHECK (
            (resolved_at IS NULL AND resolved_by_actor_id IS NULL)
            OR
            (resolved_at IS NOT NULL AND resolved_by_actor_id IS NOT NULL)
        )
);

-- ============================================================
-- SECTION 2: INDEXES AND UNIQUENESS RULES
-- ============================================================

-- Member and trainer emails are unique regardless of letter case.
CREATE UNIQUE INDEX uq_member_email_lower
    ON member (LOWER(email))
    WHERE email IS NOT NULL;

CREATE UNIQUE INDEX uq_trainer_email_lower
    ON trainer (LOWER(email))
    WHERE email IS NOT NULL;

-- Query support. Each index serves a specific access pattern.
CREATE INDEX idx_class_session_start_time
    ON class_session (start_time);

CREATE INDEX idx_booking_session_status
    ON booking (session_id, booking_status);

CREATE INDEX idx_booking_member
    ON booking (member_id);

CREATE INDEX idx_booking_history_changed_at
    ON booking_status_history (booking_id, changed_at);

CREATE INDEX idx_payment_member_date
    ON payment (member_id, payment_date);

CREATE INDEX idx_member_note_member
    ON member_note (member_id, created_at);

-- A physical room may not host overlapping sessions that are not
-- cancelled. Cancelled sessions are excluded, so they do not block the room.
ALTER TABLE class_session
    ADD CONSTRAINT ex_room_session_overlap
    EXCLUDE USING GIST (
        room_id WITH =,
        tstzrange(start_time, end_time, '[)') WITH &&
    )
    WHERE (
        delivery_mode = 'IN_PERSON'
        AND session_status <> 'CANCELLED'
    );

-- ============================================================
-- SECTION 3: ACTOR VALIDATION AND AUDIT
-- ============================================================

-- Returns the validated actor ID for this session.
-- The application must set app.actor_id before each operation,
-- for example: SELECT set_config('app.actor_id', '1', true);
CREATE OR REPLACE FUNCTION get_current_actor_id()
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    raw_actor_id TEXT;
    checked_actor_id BIGINT;
    actor_active BOOLEAN;
BEGIN
    raw_actor_id := current_setting('app.actor_id', TRUE);

    IF raw_actor_id IS NULL OR btrim(raw_actor_id) = '' THEN
        RAISE EXCEPTION 'An actor ID must be provided before this operation.';
    END IF;

    IF btrim(raw_actor_id) !~ '^[0-9]+$' THEN
        RAISE EXCEPTION 'The actor ID "%" is not a valid number.', raw_actor_id;
    END IF;

    checked_actor_id := btrim(raw_actor_id)::BIGINT;

    SELECT is_active
    INTO actor_active
    FROM actor
    WHERE actor_id = checked_actor_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Actor % does not exist.', checked_actor_id;
    END IF;

    IF actor_active IS DISTINCT FROM TRUE THEN
        RAISE EXCEPTION 'Actor % is inactive and cannot perform operations.', checked_actor_id;
    END IF;

    RETURN checked_actor_id;
END;
$$;

-- Writes one audit_log row per change. TG_ARGV[0] names the
-- primary-key column of the table being audited.
CREATE OR REPLACE FUNCTION record_audit_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_actor_id BIGINT;
    v_record_id BIGINT;
    v_old_values JSONB;
    v_new_values JSONB;
    v_change_reason TEXT;
BEGIN
    v_actor_id := get_current_actor_id();

    -- Read the reason supplied by the controlled correction operation.
    v_change_reason := NULLIF(
        btrim(current_setting('app.change_reason', TRUE)),
        ''
    );

    IF TG_OP = 'INSERT' THEN
        v_new_values := to_jsonb(NEW);
        v_record_id := (v_new_values ->> TG_ARGV[0])::BIGINT;

    ELSIF TG_OP = 'UPDATE' THEN
        v_old_values := to_jsonb(OLD);
        v_new_values := to_jsonb(NEW);
        v_record_id := (v_new_values ->> TG_ARGV[0])::BIGINT;

    ELSIF TG_OP = 'DELETE' THEN
        v_old_values := to_jsonb(OLD);
        v_record_id := (v_old_values ->> TG_ARGV[0])::BIGINT;
    END IF;

    INSERT INTO audit_log (
        actor_id,
        action_type,
        entity_name,
        record_id,
        old_values,
        new_values,
        change_reason
    )
    VALUES (
        v_actor_id,
        TG_OP,
        TG_TABLE_NAME,
        v_record_id,
        v_old_values,
        v_new_values,
        v_change_reason
    );

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$;
-- ============================================================
-- SECTION 4: ROOM CAPACITY RULES
-- ============================================================

-- An in-person session's capacity may not exceed its room's capacity.
-- The room row is locked FOR SHARE, so a concurrent room capacity
-- reduction (which takes a row lock on the room) must finish first.
CREATE OR REPLACE FUNCTION validate_session_room_capacity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_room_capacity INTEGER;
BEGIN
    IF NEW.delivery_mode = 'VIRTUAL' THEN
        RETURN NEW;
    END IF;

    SELECT capacity
    INTO v_room_capacity
    FROM room
    WHERE room_id = NEW.room_id
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'The selected room does not exist.';
    END IF;

    IF NEW.capacity > v_room_capacity THEN
        RAISE EXCEPTION
            'Session capacity (%) cannot exceed room capacity (%).',
            NEW.capacity, v_room_capacity;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_session_room_capacity
BEFORE INSERT OR UPDATE OF room_id, capacity, delivery_mode
ON class_session
FOR EACH ROW
EXECUTE FUNCTION validate_session_room_capacity();

-- A room's capacity may not be reduced below the capacity of any
-- non-cancelled in-person session assigned to it.
CREATE OR REPLACE FUNCTION validate_room_capacity_reduction()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.capacity < OLD.capacity AND EXISTS (
        SELECT 1
        FROM class_session
        WHERE room_id = NEW.room_id
          AND delivery_mode = 'IN_PERSON'
          AND session_status <> 'CANCELLED'
          AND capacity > NEW.capacity
    ) THEN
        RAISE EXCEPTION
            'Room capacity cannot be reduced to % because an assigned session exceeds that capacity.',
            NEW.capacity;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_room_capacity_reduction
BEFORE UPDATE OF capacity
ON room
FOR EACH ROW
EXECUTE FUNCTION validate_room_capacity_reduction();

-- ============================================================
-- SECTION 5: SESSION STATUS AND SESSION CAPACITY
-- ============================================================

-- A COMPLETED session cannot be cancelled, and a CANCELLED session
-- cannot be reinstated, through normal operations.
CREATE OR REPLACE FUNCTION validate_session_status_transition()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.session_status = 'COMPLETED' AND NEW.session_status <> 'COMPLETED' THEN
        RAISE EXCEPTION 'A completed session cannot change status.';
    END IF;

    IF OLD.session_status = 'CANCELLED' AND NEW.session_status <> 'CANCELLED' THEN
        RAISE EXCEPTION 'A cancelled session cannot be reinstated.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_session_status_transition
BEFORE UPDATE OF session_status
ON class_session
FOR EACH ROW
EXECUTE FUNCTION validate_session_status_transition();

-- When a session is cancelled, its active bookings are cancelled in
-- the same transaction. Each change is recorded in booking_status_history
-- by record_booking_status_change().
CREATE OR REPLACE FUNCTION cancel_bookings_for_cancelled_session()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.session_status = 'CANCELLED' AND OLD.session_status <> 'CANCELLED' THEN
        UPDATE booking
        SET booking_status = 'CANCELLED'
        WHERE session_id = NEW.session_id
          AND booking_status = 'BOOKED';
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_cancel_bookings_for_cancelled_session
AFTER UPDATE OF session_status
ON class_session
FOR EACH ROW
EXECUTE FUNCTION cancel_bookings_for_cancelled_session();

-- A session's capacity may not be reduced below its active bookings.
-- The UPDATE locks the session row, so concurrent bookings wait.
CREATE OR REPLACE FUNCTION validate_session_capacity_reduction()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_active_bookings BIGINT;
BEGIN
    IF NEW.capacity < OLD.capacity THEN
        SELECT COUNT(*)
        INTO v_active_bookings
        FROM booking
        WHERE session_id = NEW.session_id
          AND booking_status = 'BOOKED';

        IF NEW.capacity < v_active_bookings THEN
            RAISE EXCEPTION
                'Session capacity cannot be reduced to %. There are already % active bookings.',
                NEW.capacity, v_active_bookings;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_session_capacity_reduction
BEFORE UPDATE OF capacity
ON class_session
FOR EACH ROW
EXECUTE FUNCTION validate_session_capacity_reduction();

-- ============================================================
-- SECTION 6: BOOKINGS
-- ============================================================

-- Validates new bookings and moves into BOOKED status.
-- Cancellations need no capacity check.
-- The session row is locked FOR UPDATE, so two concurrent bookings
-- for the last place cannot both succeed.
CREATE OR REPLACE FUNCTION validate_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
v_member_is_active BOOLEAN;
    v_session class_session%ROWTYPE;
    v_member_active BOOLEAN;
    v_membership_valid BOOLEAN;
    v_active_bookings BIGINT;
    v_session_date DATE;
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.booking_status <> 'BOOKED' THEN
            RAISE EXCEPTION 'A new booking must start with status BOOKED.';
        END IF;
    ELSE
        -- Once a booking leaves BOOKED, it cannot be changed again.
        -- In particular, a cancelled booking cannot be reinstated.
        IF OLD.booking_status <> 'BOOKED'
           AND NEW.booking_status IS DISTINCT FROM OLD.booking_status THEN
            RAISE EXCEPTION 'A % booking cannot change status.', OLD.booking_status;
        END IF;

        -- Cancellations and unchanged bookings need no capacity check.
        IF NEW.booking_status <> 'BOOKED' THEN
            RETURN NEW;
        END IF;

        -- A booking that stays BOOKED for the same session, member and
        -- membership already holds its place.
        IF OLD.booking_status = 'BOOKED'
           AND OLD.session_id = NEW.session_id
           AND OLD.member_id = NEW.member_id
           AND OLD.member_plan_id = NEW.member_plan_id THEN
            RETURN NEW;
        END IF;
    END IF;

    -- Lock the session row so concurrent bookings are serialised.
    SELECT *
    INTO v_session
    FROM class_session
    WHERE session_id = NEW.session_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'The selected class session does not exist.';
    END IF;

    IF v_session.session_status <> 'SCHEDULED' THEN
        RAISE EXCEPTION 'Bookings are only allowed for scheduled sessions.';
    END IF;

    SELECT is_active
INTO v_member_is_active
FROM member
WHERE member_id = NEW.member_id
FOR SHARE;

    IF v_member_is_active IS DISTINCT FROM TRUE THEN
        RAISE EXCEPTION 'Only active members can make bookings.';
    END IF;

    -- Use the studio's business date for the session, not the server's date.
    v_session_date := (v_session.start_time AT TIME ZONE 'Africa/Accra')::DATE;

    SELECT EXISTS (
        SELECT 1
        FROM member_plan_history mph
        WHERE mph.member_plan_id = NEW.member_plan_id
          AND mph.member_id = NEW.member_id
          AND mph.valid_period @> v_session_date
    )
    INTO v_membership_valid;

    IF NOT v_membership_valid THEN
        RAISE EXCEPTION 'The member does not have a valid membership for this session date.';
    END IF;

    SELECT COUNT(*)
    INTO v_active_bookings
    FROM booking
    WHERE session_id = NEW.session_id
      AND booking_status = 'BOOKED'
      AND (TG_OP = 'INSERT' OR booking_id <> NEW.booking_id);

    IF v_active_bookings >= v_session.capacity THEN
        RAISE EXCEPTION
            'This session is full. Capacity: %, active bookings: %.',
            v_session.capacity, v_active_bookings;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_booking
BEFORE INSERT OR UPDATE OF session_id, member_id, member_plan_id, booking_status
ON booking
FOR EACH ROW
EXECUTE FUNCTION validate_booking();

-- Records the creation of every booking and every status change.
CREATE OR REPLACE FUNCTION record_booking_status_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO booking_status_history (booking_id, old_status, new_status, actor_id)
        VALUES (NEW.booking_id, NULL, NEW.booking_status, get_current_actor_id());
    ELSIF OLD.booking_status IS DISTINCT FROM NEW.booking_status THEN
        INSERT INTO booking_status_history (booking_id, old_status, new_status, actor_id)
        VALUES (NEW.booking_id, OLD.booking_status, NEW.booking_status, get_current_actor_id());
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_record_booking_status_change
AFTER INSERT OR UPDATE OF booking_status
ON booking
FOR EACH ROW
EXECUTE FUNCTION record_booking_status_change();

-- ============================================================
-- SECTION 7: TRAINERS
-- ============================================================

-- An inactive trainer cannot be assigned. The trainer row is locked
-- FOR SHARE, so a concurrent deactivation waits for this check.
CREATE OR REPLACE FUNCTION validate_trainer_assignment()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_trainer_active BOOLEAN;
BEGIN
    SELECT is_active
    INTO v_trainer_active
    FROM trainer
    WHERE trainer_id = NEW.trainer_id
    FOR SHARE;

    IF v_trainer_active IS DISTINCT FROM TRUE THEN
        RAISE EXCEPTION 'An inactive trainer cannot be assigned to a class.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_trainer_assignment
BEFORE INSERT OR UPDATE OF trainer_id
ON session_trainer
FOR EACH ROW
EXECUTE FUNCTION validate_trainer_assignment();

-- Checks that one trainer has no overlapping non-cancelled session.
-- The trainer row is locked FOR UPDATE first, so changes for the same
-- trainer are serialised and cannot both pass the check.
CREATE OR REPLACE FUNCTION assert_trainer_available_for_session(p_session_id BIGINT, p_trainer_id BIGINT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR(20);
    v_start TIMESTAMPTZ;
    v_end TIMESTAMPTZ;
    v_conflict BOOLEAN;
BEGIN
    SELECT session_status, start_time, end_time
    INTO v_status, v_start, v_end
    FROM class_session
    WHERE session_id = p_session_id;

    IF NOT FOUND OR v_status = 'CANCELLED' THEN
        RETURN;
    END IF;

    PERFORM 1
    FROM trainer
    WHERE trainer_id = p_trainer_id
    FOR UPDATE;

    SELECT EXISTS (
        SELECT 1
        FROM session_trainer st
        JOIN class_session cs
            ON cs.session_id = st.session_id
        WHERE st.trainer_id = p_trainer_id
          AND st.session_id <> p_session_id
          AND cs.session_status <> 'CANCELLED'
          AND tstzrange(cs.start_time, cs.end_time, '[)')
              && tstzrange(v_start, v_end, '[)')
    )
    INTO v_conflict;

    IF v_conflict THEN
        RAISE EXCEPTION 'This trainer is already assigned to an overlapping session.';
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION prevent_completed_session_trainer_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_old_session_id BIGINT;
    v_new_session_id BIGINT;
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        v_old_session_id := OLD.session_id;
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        v_new_session_id := NEW.session_id;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM class_session
        WHERE session_status = 'COMPLETED'
          AND session_id IN (
              v_old_session_id,
              v_new_session_id
          )
    ) THEN
        RAISE EXCEPTION
            'Trainer assignments for completed sessions cannot be changed through normal operations.';
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prevent_completed_session_trainer_changes
BEFORE INSERT OR UPDATE OR DELETE
ON session_trainer
FOR EACH ROW
EXECUTE FUNCTION prevent_completed_session_trainer_changes();




-- New or moved assignments are checked before they are written.
CREATE OR REPLACE FUNCTION validate_new_trainer_schedule()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM assert_trainer_available_for_session(NEW.session_id, NEW.trainer_id);
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_new_trainer_schedule
BEFORE INSERT OR UPDATE OF trainer_id, session_id
ON session_trainer
FOR EACH ROW
EXECUTE FUNCTION validate_new_trainer_schedule();

-- If a session's times or status change, every trainer already assigned
-- to it is rechecked. Trainers are locked in ascending ID order to avoid deadlocks.
CREATE OR REPLACE FUNCTION recheck_trainers_after_session_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    assigned RECORD;
BEGIN
    FOR assigned IN
        SELECT trainer_id
        FROM session_trainer
        WHERE session_id = NEW.session_id
        ORDER BY trainer_id
    LOOP
        PERFORM assert_trainer_available_for_session(NEW.session_id, assigned.trainer_id);
    END LOOP;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_recheck_trainers_after_session_change
AFTER UPDATE OF start_time, end_time, session_status
ON class_session
FOR EACH ROW
EXECUTE FUNCTION recheck_trainers_after_session_change();

-- A trainer cannot be deactivated while they are the only active trainer
-- for a scheduled session.
CREATE OR REPLACE FUNCTION prevent_deactivating_last_session_trainer()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.is_active = TRUE AND NEW.is_active = FALSE AND EXISTS (
        SELECT 1
        FROM session_trainer st
        JOIN class_session cs
            ON cs.session_id = st.session_id
        WHERE st.trainer_id = NEW.trainer_id
          AND cs.session_status = 'SCHEDULED'
          AND NOT EXISTS (
              SELECT 1
              FROM session_trainer other_st
              JOIN trainer other_t
                  ON other_t.trainer_id = other_st.trainer_id
              WHERE other_st.session_id = st.session_id
                AND other_t.is_active = TRUE
                AND other_t.trainer_id <> NEW.trainer_id
          )
    ) THEN
        RAISE EXCEPTION
            'This trainer cannot be deactivated because they are the only active trainer for a scheduled session.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prevent_deactivating_last_trainer
BEFORE UPDATE OF is_active
ON trainer
FOR EACH ROW
EXECUTE FUNCTION prevent_deactivating_last_session_trainer();


CREATE OR REPLACE FUNCTION prevent_completed_session_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.session_status = 'COMPLETED' THEN
        RAISE EXCEPTION
            'Completed sessions cannot be modified through normal operations.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prevent_completed_session_changes
BEFORE UPDATE
ON class_session
FOR EACH ROW
EXECUTE FUNCTION prevent_completed_session_changes();



CREATE OR REPLACE FUNCTION prevent_completed_session_deletion()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.session_status = 'COMPLETED' THEN
        RAISE EXCEPTION
            'Completed sessions cannot be deleted.';
    END IF;

    RETURN OLD;
END;
$$;


CREATE TRIGGER trg_prevent_completed_session_deletion
BEFORE DELETE
ON class_session
FOR EACH ROW
EXECUTE FUNCTION prevent_completed_session_deletion();

-- ============================================================
-- SECTION 8: SCHEDULED SESSIONS MUST HAVE AN ACTIVE TRAINER
-- Deferred constraint triggers run at COMMIT, so a session can be
-- created as DRAFT, assigned a trainer and then set to SCHEDULED in one transaction.
-- ============================================================

CREATE OR REPLACE FUNCTION check_session_has_active_trainer(p_session_id BIGINT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM class_session
        WHERE session_id = p_session_id
          AND session_status = 'SCHEDULED'
    )
    AND NOT EXISTS (
        SELECT 1
        FROM session_trainer st
        JOIN trainer t
            ON t.trainer_id = st.trainer_id
        WHERE st.session_id = p_session_id
          AND t.is_active = TRUE
    ) THEN
        RAISE EXCEPTION 'A scheduled session must have at least one active trainer.';
    END IF;
END;
$$;

-- Runs for the session row itself.
CREATE OR REPLACE FUNCTION check_class_session_trainer_at_commit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM check_session_has_active_trainer(NEW.session_id);
    RETURN NULL;
END;
$$;

-- Runs for assignments. For a move, both the old and new sessions are
-- checked, because the old session may have lost its only trainer.
CREATE OR REPLACE FUNCTION check_assignment_trainer_at_commit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        PERFORM check_session_has_active_trainer(OLD.session_id);
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        PERFORM check_session_has_active_trainer(NEW.session_id);
    END IF;

    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_check_session_has_trainer
AFTER INSERT OR UPDATE ON class_session
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION check_class_session_trainer_at_commit();

CREATE CONSTRAINT TRIGGER trg_check_assignment_has_trainer
AFTER INSERT OR UPDATE OR DELETE ON session_trainer
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION check_assignment_trainer_at_commit();

-- ============================================================
-- SECTION 9: ATTENDANCE
-- ============================================================

-- Attendance may only be recorded for a booking that is still BOOKED,
-- for a COMPLETED session whose end time has passed.
CREATE OR REPLACE FUNCTION validate_attendance()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_booking_status VARCHAR(20);
    v_session_status VARCHAR(20);
    v_session_end TIMESTAMPTZ;
BEGIN
    SELECT b.booking_status, cs.session_status, cs.end_time
    INTO v_booking_status, v_session_status, v_session_end
    FROM booking b
    JOIN class_session cs
        ON cs.session_id = b.session_id
    WHERE b.booking_id = NEW.booking_id;

    IF v_booking_status IS DISTINCT FROM 'BOOKED' THEN
        RAISE EXCEPTION 'Attendance cannot be recorded for a cancelled booking.';
    END IF;

    IF v_session_status IS DISTINCT FROM 'COMPLETED' OR v_session_end > CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION 'Attendance can only be recorded after a session has been completed.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_attendance
BEFORE INSERT OR UPDATE OF booking_id, attendance_status
ON attendance
FOR EACH ROW
EXECUTE FUNCTION validate_attendance();

-- ============================================================
-- SECTION 10: AUDIT TRIGGERS
-- Every business table listed here writes to audit_log.
-- audit_log itself and the status history tables are not audited,
-- so the audit trail cannot recurse.
-- ============================================================

CREATE TRIGGER trg_audit_member
AFTER INSERT OR UPDATE OR DELETE ON member
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('member_id');

CREATE TRIGGER trg_audit_trainer
AFTER INSERT OR UPDATE OR DELETE ON trainer
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('trainer_id');

CREATE TRIGGER trg_audit_membership_plan
AFTER INSERT OR UPDATE OR DELETE ON membership_plan
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('plan_id');

CREATE TRIGGER trg_audit_plan_price_history
AFTER INSERT OR UPDATE OR DELETE ON plan_price_history
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('price_history_id');

CREATE TRIGGER trg_audit_member_plan_history
AFTER INSERT OR UPDATE OR DELETE ON member_plan_history
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('member_plan_id');

CREATE TRIGGER trg_audit_class_session
AFTER INSERT OR UPDATE OR DELETE ON class_session
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('session_id');

CREATE TRIGGER trg_audit_session_trainer
AFTER INSERT OR UPDATE OR DELETE ON session_trainer
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('session_id');

CREATE TRIGGER trg_audit_booking
AFTER INSERT OR UPDATE OR DELETE ON booking
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('booking_id');

CREATE TRIGGER trg_audit_attendance
AFTER INSERT OR UPDATE OR DELETE ON attendance
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('attendance_id');

CREATE TRIGGER trg_audit_payment
AFTER INSERT OR UPDATE OR DELETE ON payment
FOR EACH ROW
EXECUTE FUNCTION record_audit_change('payment_id');

-- ============================================================
-- END OF SCHEMA
-- ============================================================

COMMIT;