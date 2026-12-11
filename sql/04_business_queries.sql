
-- ============================================================
-- AKOMA FITNESS STUDIO
-- BUSINESS REPORTING QUERIES
-- PostgreSQL
-- Reporting period: February 2025
-- Business timezone: Africa/Accra
-- ============================================================


-- ============================================================
-- QUESTION 1: CLASS OCCUPANCY REPORT
-- How full was each scheduled class during a reporting period?
-- Includes sessions with no bookings.
-- ============================================================

WITH report_period AS (
    SELECT
        DATE '2025-02-01' AS start_date,
        DATE '2025-03-01' AS end_date
)
SELECT
    ct.class_name,
    cs.session_id,
    cs.start_time,
    cs.end_time,
    cs.session_status,
    cs.capacity,

    COUNT(b.booking_id) AS active_bookings,

    cs.capacity - COUNT(b.booking_id) AS available_places,

    ROUND(
        COUNT(b.booking_id) * 100.0
        / NULLIF(cs.capacity, 0),
        2
    ) AS occupancy_percentage

FROM class_session cs

JOIN class_type ct
    ON ct.class_type_id = cs.class_type_id

CROSS JOIN report_period rp

LEFT JOIN booking b
    ON b.session_id = cs.session_id
   AND b.booking_status = 'BOOKED'

WHERE cs.start_time >= (
    rp.start_date::TIMESTAMP AT TIME ZONE 'Africa/Accra'
)
AND cs.start_time < (
    rp.end_date::TIMESTAMP AT TIME ZONE 'Africa/Accra'
)

GROUP BY
    ct.class_name,
    cs.session_id,
    cs.start_time,
    cs.end_time,
    cs.session_status,
    cs.capacity

ORDER BY cs.start_time;


-- ============================================================
-- QUESTION 2: TRAINER BOOKING REPORT
-- How many bookings were associated with each trainer?
-- Shows one overall total per trainer and their session details.
-- ============================================================

WITH report_period AS (
    SELECT
        DATE '2025-02-01' AS start_date,
        DATE '2025-03-01' AS end_date
),
trainer_sessions AS (
    SELECT
        t.trainer_id,

        CONCAT_WS(
            ' ',
            t.first_name,
            t.middle_name,
            t.last_name
        ) AS trainer_name,

        cs.session_id,
        ct.class_name,
        cs.start_time,

        COUNT(DISTINCT b.booking_id) AS session_bookings

    FROM trainer t

    LEFT JOIN session_trainer st
        ON st.trainer_id = t.trainer_id

    LEFT JOIN class_session cs
        ON cs.session_id = st.session_id
       AND cs.start_time >= (
           (SELECT start_date FROM report_period)::TIMESTAMP
           AT TIME ZONE 'Africa/Accra'
       )
       AND cs.start_time < (
           (SELECT end_date FROM report_period)::TIMESTAMP
           AT TIME ZONE 'Africa/Accra'
       )

    LEFT JOIN class_type ct
        ON ct.class_type_id = cs.class_type_id

    LEFT JOIN booking b
        ON b.session_id = cs.session_id
       AND b.booking_status = 'BOOKED'

    GROUP BY
        t.trainer_id,
        t.first_name,
        t.middle_name,
        t.last_name,
        cs.session_id,
        ct.class_name,
        cs.start_time
)
SELECT
    trainer_id,
    trainer_name,

    COALESCE(
        SUM(session_bookings),
        0
    ) AS total_bookings,

    COALESCE(
        JSONB_AGG(
            JSONB_BUILD_OBJECT(
                'session_id', session_id,
                'class_name', class_name,
                'start_time', start_time,
                'bookings', session_bookings
            )
            ORDER BY start_time
        ) FILTER (
            WHERE session_id IS NOT NULL
        ),
        '[]'::JSONB
    ) AS session_details

FROM trainer_sessions

GROUP BY
    trainer_id,
    trainer_name

ORDER BY
    total_bookings DESC,
    trainer_name;


-- ============================================================
-- QUESTION 3: MEMBER ATTENDANCE REPORT
-- Which members did not attend any class during a period?
-- Includes members who have never attended a class.
-- ============================================================

WITH report_period AS (
    SELECT
        DATE '2025-02-01' AS start_date,
        DATE '2025-03-01' AS end_date
)
SELECT
    m.member_id,

    CONCAT_WS(
        ' ',
        m.first_name,
        m.middle_name,
        m.last_name
    ) AS member_name,

    m.email,
    m.phone

FROM member m

WHERE NOT EXISTS (
    SELECT 1

    FROM booking b

    JOIN attendance a
        ON a.booking_id = b.booking_id

    JOIN class_session cs
        ON cs.session_id = b.session_id

    CROSS JOIN report_period rp

    WHERE b.member_id = m.member_id
      AND a.attendance_status = 'ATTENDED'

      AND cs.start_time >= (
          rp.start_date::TIMESTAMP
          AT TIME ZONE 'Africa/Accra'
      )

      AND cs.start_time < (
          rp.end_date::TIMESTAMP
          AT TIME ZONE 'Africa/Accra'
      )
)

ORDER BY member_name;


-- ============================================================
-- QUESTION 4: MEMBER BOOKING HISTORY
-- What is the booking history of an individual member?
-- Includes the membership plan used for each booking.
-- ============================================================

WITH selected_member AS (
    SELECT
        member_id,
        first_name,
        middle_name,
        last_name,
        email
    FROM member
    WHERE LOWER(email) = LOWER('kwame.o@example.com')
)
SELECT
    sm.member_id,

    CONCAT_WS(
        ' ',
        sm.first_name,
        sm.middle_name,
        sm.last_name
    ) AS member_name,

    sm.email,

    b.booking_id,
    ct.class_name,
    cs.start_time,
    cs.end_time,
    b.booking_datetime,
    b.booking_status,

    mp.plan_name AS membership_plan,

    mph.valid_period AS membership_valid_period,

    COALESCE(
        JSONB_AGG(
            JSONB_BUILD_OBJECT(
                'old_status', bsh.old_status,
                'new_status', bsh.new_status,
                'changed_at', bsh.changed_at,
                'actor_id', bsh.actor_id
            )
            ORDER BY bsh.changed_at
        ) FILTER (
            WHERE bsh.status_history_id IS NOT NULL
        ),
        '[]'::JSONB
    ) AS status_changes

FROM selected_member sm

JOIN booking b
    ON b.member_id = sm.member_id

JOIN class_session cs
    ON cs.session_id = b.session_id

JOIN class_type ct
    ON ct.class_type_id = cs.class_type_id

JOIN member_plan_history mph
    ON mph.member_plan_id = b.member_plan_id
   AND mph.member_id = b.member_id

JOIN membership_plan mp
    ON mp.plan_id = mph.plan_id

LEFT JOIN booking_status_history bsh
    ON bsh.booking_id = b.booking_id

GROUP BY
    sm.member_id,
    sm.first_name,
    sm.middle_name,
    sm.last_name,
    sm.email,
    b.booking_id,
    ct.class_name,
    cs.start_time,
    cs.end_time,
    b.booking_datetime,
    b.booking_status,
    mp.plan_name,
    mph.valid_period

ORDER BY cs.start_time DESC;


-- ============================================================
-- QUESTION 5: MEMBERSHIP PLAN HISTORY
-- Which membership plan did a member hold on a particular date?
-- Business example: Yaa Boateng on 1 February 2025.
-- ============================================================

WITH search_parameters AS (
    SELECT
        'Yaa'::VARCHAR AS first_name,
        'Boateng'::VARCHAR AS last_name,
        DATE '2025-02-01' AS reference_date
)
SELECT
    m.member_id,

    CONCAT_WS(
        ' ',
        m.first_name,
        m.middle_name,
        m.last_name
    ) AS member_name,

    m.email,

    mp.plan_name,
    mp.billing_type,
    mph.valid_period,

    sp.reference_date

FROM search_parameters sp

JOIN member m
    ON LOWER(m.first_name) = LOWER(sp.first_name)
   AND LOWER(m.last_name) = LOWER(sp.last_name)

JOIN member_plan_history mph
    ON mph.member_id = m.member_id
   AND mph.valid_period @> sp.reference_date

JOIN membership_plan mp
    ON mp.plan_id = mph.plan_id

ORDER BY mph.valid_period;
