
-- ============================================================
-- Akoma Fitness Studio
-- Seed data
-- File: 02_seed_data.sql
-- ============================================================

BEGIN;

-- ------------------------------------------------------------
-- 1. ACTORS
-- These actors identify users and the data-import process.
-- ------------------------------------------------------------

INSERT INTO actor (actor_name, actor_type)
SELECT v.actor_name, v.actor_type
FROM (VALUES
    ('Front desk (Esi)', 'USER'),
    ('Owner', 'USER'),
    ('Data import process', 'SYSTEM')
) AS v(actor_name, actor_type)
WHERE NOT EXISTS (
    SELECT 1
    FROM actor a
    WHERE a.actor_name = v.actor_name
);

-- Set the actor used by database audit operations
-- during this transaction.
SELECT set_config(
    'app.actor_id',
    (
        SELECT actor_id::TEXT
        FROM actor
        WHERE actor_name = 'Data import process'
        LIMIT 1
    ),
    TRUE
);

-- ------------------------------------------------------------
-- 2. MEMBERSHIP PLANS
-- Values are taken from plans.csv.
-- ------------------------------------------------------------

INSERT INTO membership_plan (
    plan_name,
    billing_type,
    classes_included,
    description
)
VALUES
    (
        'MONTHLY',
        'MONTHLY',
        NULL,
        'Monthly membership plan'
    ),
    (
        'CLASS_PACK',
        'CLASS_PACK',
        10,
        'Ten-class membership pack'
    ),
    (
        'PAY_AS_YOU_GO',
        'PAY_AS_YOU_GO',
        NULL,
        'Payment per class attended'
    )
ON CONFLICT (plan_name) DO NOTHING;

-- ------------------------------------------------------------
-- 3. CLASS TYPES
-- Taken from the class names in class_bookings.csv.
-- ------------------------------------------------------------

INSERT INTO class_type (class_name)
VALUES
    ('HIIT'),
    ('Pilates'),
    ('Yoga'),
    ('Spin'),
    ('Strength')
ON CONFLICT (class_name) DO NOTHING;

-- ------------------------------------------------------------
-- 4. TRAINERS
-- Preserve the abbreviated surnames supplied in the CSV.
-- Do not invent full names or contact information.
-- ------------------------------------------------------------

INSERT INTO trainer (
    first_name,
    last_name
)
SELECT
    v.first_name,
    v.last_name
FROM (VALUES
    ('Daniel', 'K.'),
    ('Comfort', 'A.'),
    ('Priscilla', 'O.')
) AS v(first_name, last_name)
WHERE NOT EXISTS (
    SELECT 1
    FROM trainer t
    WHERE t.first_name = v.first_name
      AND t.last_name = v.last_name
);

-- ------------------------------------------------------------
-- 5. NOTE CATEGORIES
-- Categories support classification of member notes.
-- ------------------------------------------------------------

INSERT INTO note_category (
    category_name,
    description
)
VALUES
    (
        'HEALTH',
        'Health-related information relevant to sessions'
    ),
    (
        'PREFERENCE',
        'Member preferences'
    ),
    (
        'GOAL',
        'Member fitness goals'
    ),
    (
        'OTHER',
        'Other member information'
    )
ON CONFLICT (category_name) DO NOTHING;

COMMIT;

-- ============================================================
-- END OF REFERENCE DATA SEED
-- ============================================================

-- Members, rooms, plan prices, sessions, bookings,
-- attendance and payments will be handled separately
-- using verified source information.
