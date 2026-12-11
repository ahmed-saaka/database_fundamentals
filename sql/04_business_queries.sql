
-- ============================================================
-- AKOMA FITNESS STUDIO
-- BUSINESS REPORTING QUERIES
-- PostgreSQL
-- ============================================================


-- ============================================================
-- QUESTION 1: CLASS OCCUPANCY REPORT
-- How full was each scheduled class during a reporting period?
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
        COUNT(b.booking_id) * 100.0 / NULLIF(cs.capacity, 0),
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
-- ============================================================

WITH report_period AS (
    SELECT
        DATE '2025-02-01' AS start_date,
        DATE '2025-03-01' AS end_date
)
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

    COUNT(DISTINCT b.booking_id) AS total_bookings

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

ORDER BY trainer_name, cs.start_time;


-- ============================================================
-- QUESTION 3: MEMBER ATTENDANCE REPORT
-- Which members did not attend any class during a period?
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
-- Replace the email address below with the member's email.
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
    b.booking_status

ORDER BY cs.start_time DESC;


-- ============================================================
-- QUESTION 5: MEMBERSHIP PLAN HISTORY
-- Which membership plan did a member hold on a particular date?
-- Replace the email and date with the values being investigated.
-- ============================================================

WITH search_parameters AS (
    SELECT
        'kwame.o@example.com'::VARCHAR AS member_email,
        DATE '2025-02-15' AS reference_date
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
    ON LOWER(m.email) = LOWER(sp.member_email)

JOIN member_plan_history mph
    ON mph.member_id = m.member_id
   AND mph.valid_period @> sp.reference_date

JOIN membership_plan mp
    ON mp.plan_id = mph.plan_id

ORDER BY mph.valid_period;
