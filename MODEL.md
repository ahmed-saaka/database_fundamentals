# Akoma Fitness Studio Database Model

## 1. Introduction and Purpose

This document describes the proposed database design for Akoma Fitness Studio. The purpose of the database is to manage members, membership plans, fitness classes, trainers, bookings, payments and attendance.

The design also considers the existing booking data that will be imported into the database. Since the source data may contain incomplete or inconsistent records, the model includes staging and quarantine tables to support validation before records are accepted.

The database will be implemented using PostgreSQL, with Java and JDBC providing the data-access layer.

The design aims to maintain data accuracy, reduce duplication, preserve important business history and support the reports required by the lab.

The studio will use Africa/Accra as its business timezone when interpreting class dates, membership validity and reporting periods. Timestamp values will be stored using PostgreSQL's `timestamptz` data type, while business dates will use `date`. Reports and membership eligibility checks will use the studio's local calendar date rather than relying on the database server's default timezone.

### 1.1 Conceptual and Logical Data Models

The conceptual data model identifies the main business entities and how they relate to one another. It provides a high-level view of the information required by the studio without focusing on implementation details.

The logical data model adds attributes, primary keys, foreign keys and relationship cardinalities. It provides more detail about how the entities will be organised before the physical PostgreSQL schema is created.

Both models will be included in the project ERD deliverable. The conceptual model communicates the business structure, while the logical model guides the database implementation.

## 2. Business Requirements and Rules

The database must support the following business rules:

1. A member can register for the studio and hold membership plan records over time.
2. The studio offers different membership plans, each with its own pricing and conditions.
3. A member's plan changes must be recorded without removing previous membership history.
4. Classes are scheduled as individual sessions with a date, start time, end time and capacity.
5. A session can have one or more trainers, and a trainer can conduct multiple sessions.
6. Members can book scheduled sessions, subject to membership eligibility and available capacity.
7. A member must not have more than one active booking for the same session.
8. Cancelled bookings must remain in the database for historical reporting.
9. Attendance must be recorded separately from bookings.
10. Payments must record the actual amount received rather than relying on the current price of a membership plan.
11. Imported records must be validated before being accepted into the main database.
12. Important changes to business records must be traceable through history or audit records.
13. Class sessions must not exceed their stated capacity.
14. The same trainer or physical room must not be assigned to overlapping sessions.
15. Every scheduled session must have at least one active trainer assigned.

## 3. Entities and Attributes

The database contains 19 entities grouped according to their responsibilities.

### 3.1 Members and Membership Plans

| Entity | Main attributes | Purpose |
|---|---|---|
| MEMBER | member_id (PK), first_name, middle_name (optional), last_name, email, phone, date_joined, is_active | Stores member details. |
| MEMBERSHIP_PLAN | plan_id (PK), plan_name, description, is_active | Stores available membership plans. |
| PLAN_PRICE_HISTORY | price_history_id (PK), plan_id (FK), amount, valid_period, actor_id (FK) | Preserves changes to plan prices. |
| MEMBER_PLAN_HISTORY | member_plan_id (PK), member_id (FK), plan_id (FK), valid_period, actor_id (FK) | Records each member's membership periods and plan changes. |

### 3.2 Classes and Trainers

| Entity | Main attributes | Purpose |
|---|---|---|
| TRAINER | trainer_id (PK), first_name, middle_name (optional), last_name, email, phone, is_active | Stores trainer information. |
| CLASS_TYPE | class_type_id (PK), class_name, description | Stores the different types of fitness classes. |
| ROOM | room_id (PK), room_name, capacity | Stores the studio's physical rooms. |
| CLASS_SESSION | session_id (PK), class_type_id (FK), room_id (FK, nullable), start_time, end_time, capacity, delivery_mode, meeting_url, status | Stores scheduled class sessions. |
| SESSION_TRAINER | session_id (PK, FK), trainer_id (PK, FK) | Connects trainers to class sessions. |

### 3.3 Bookings, Attendance and Payments

| Entity | Main attributes | Purpose |
|---|---|---|
| BOOKING | booking_id (PK), member_id (FK), session_id (FK), member_plan_id (FK), booking_datetime, current_status | Records member bookings. |
| BOOKING_STATUS_HISTORY | status_history_id (PK), booking_id (FK), old_status, new_status, changed_at, actor_id (FK) | Preserves booking status changes. |
| ATTENDANCE | attendance_id (PK), booking_id (FK), attendance_status, recorded_at | Records whether a member attended a booked session. |
| PAYMENT | payment_id (PK), member_id (FK), member_plan_id (FK), booking_id (FK, nullable), amount_paid, payment_date, payment_method | Records payments received from members. |

### 3.4 Auditing and Member Notes

| Entity | Main attributes | Purpose |
|---|---|---|
| ACTOR | actor_id (PK), actor_name, actor_type | Identifies users or system processes responsible for actions. |
| AUDIT_LOG | audit_id (PK), actor_id (FK), entity_name, record_id, action, old_values, new_values, created_at | Records important database changes. |
| NOTE_CATEGORY | category_id (PK), category_name, description, is_active | Stores categories used to classify member notes. |
| MEMBER_NOTE | note_id (PK), member_id (FK), category_id (FK), note_text, created_at, created_by_actor_id (FK) | Stores notes relating to individual members. |

The initial note categories will include INJURY, PREFERENCE, FITNESS_GOAL, PROGRESS and GENERAL. The studio owner can add categories when necessary. Existing categories should be deactivated rather than deleted when they are no longer used.

Each note belongs to one category. Where a member has different types of information to record, separate notes should be created.

### 3.5 Data Import and Validation

| Entity | Main attributes | Purpose |
|---|---|---|
| IMPORT_BOOKING_RAW | source_raw_id (PK), batch_id, source_file, source_row_number, raw_data, imported_at | Preserves the original imported booking records. |
| DATA_QUARANTINE | quarantine_id (PK), source_raw_id (FK), issue_code, issue_description, quarantined_at, resolved_at | Records imported rows that fail validation. |

The raw import table preserves the original source information. Records that cannot be accepted are retained in the quarantine table for review rather than being silently discarded.

### 3.6 Storage of Member Notes

Member notes will be stored in PostgreSQL using the MEMBER_NOTE and NOTE_CATEGORY entities rather than a separate document database.

The notes relate directly to members and need to be queried alongside other member information. Keeping them in the relational database makes it easier to connect notes to members, categories, timestamps and the actors responsible for creating them.

Using a separate document database would introduce another system for information that is closely related to existing relational records.

Member notes will only be accessible to authorised staff who need them for their work. The system will record the actor responsible for creating each note. Existing notes will be retained when a member becomes inactive.

Existing notes will not be silently overwritten or deleted when corrections are needed. A correction will be recorded as a new note linked to the relevant member, with the responsible actor and creation timestamp. This preserves the original note and provides a record of subsequent corrections.

## 4. Relationships and Cardinality

The main relationships are:

| Relationship | Cardinality |
|---|---|
| MEMBER to MEMBER_PLAN_HISTORY | One-to-many |
| MEMBERSHIP_PLAN to MEMBER_PLAN_HISTORY | One-to-many |
| MEMBERSHIP_PLAN to PLAN_PRICE_HISTORY | One-to-many |
| MEMBER to BOOKING | One-to-many |
| CLASS_SESSION to BOOKING | One-to-many |
| MEMBER_PLAN_HISTORY to BOOKING | One-to-many |
| CLASS_TYPE to CLASS_SESSION | One-to-many |
| ROOM to CLASS_SESSION | One-to-many, where applicable |
| CLASS_SESSION to TRAINER | Many-to-many through SESSION_TRAINER |
| BOOKING to BOOKING_STATUS_HISTORY | One-to-many |
| BOOKING to ATTENDANCE | One-to-zero-or-one |
| MEMBER to PAYMENT | One-to-many |
| MEMBER_PLAN_HISTORY to PAYMENT | One-to-many |
| BOOKING to PAYMENT | One-to-many, optional on the payment side |
| ACTOR to AUDIT_LOG | One-to-many |
| MEMBER to MEMBER_NOTE | One-to-many |
| NOTE_CATEGORY to MEMBER_NOTE | One-to-many |
| ACTOR to MEMBER_NOTE | One-to-many |
| IMPORT_BOOKING_RAW to DATA_QUARANTINE | One-to-many |

The SESSION_TRAINER entity resolves the many-to-many relationship between trainers and class sessions.

Each scheduled session must have at least one assigned active trainer. A session can be created as a draft before its trainer assignment is completed, but it must not become scheduled without an assignment.

Each attendance record belongs to one booking. A booking may have no attendance record or one attendance record.

A payment must reference a membership history record. Its member must match the member associated with that membership history record. If a payment also references a booking, the booking must belong to the same member.

## 5. Normalisation and Transaction Management

The database is designed to follow Third Normal Form (3NF).

**First Normal Form (1NF)** requires each field to contain a single value rather than a list of values. For example, trainer assignments are not stored as multiple trainer IDs in CLASS_SESSION. Instead, SESSION_TRAINER stores each trainer assignment as a separate record.

**Second Normal Form (2NF)** requires a table to satisfy 1NF and every non-key attribute to depend on the whole primary key rather than only part of it. SESSION_TRAINER uses a composite primary key made up of session_id and trainer_id and contains no additional non-key attributes. Therefore, it has no partial dependency. Other tables use single-column primary keys, so partial dependency on part of a composite key does not arise in those tables.

**Third Normal Form (3NF)** requires a table to satisfy 2NF and prevents non-key attributes from depending on other non-key attributes. For example, membership plan details are stored in MEMBERSHIP_PLAN rather than being repeated in every member's membership history record. Plan prices are stored separately in PLAN_PRICE_HISTORY so that price changes do not overwrite previous values.

Historical information is preserved in separate history tables instead of overwriting previous records.

Related database operations should be performed within transactions. For example:

- Creating a booking and its initial status history must succeed or fail together.
- Changing a booking status and recording the change must happen together.
- Changing a member's plan must close the previous period and create the new period together.
- Cancelling a session and updating its active bookings must happen together.

This prevents incomplete changes from being left in the database.

## 6. Data Integrity and Constraints

PostgreSQL constraints and controlled database operations will be used to protect the data.

### 6.1 Primary and Foreign Keys

Every entity must have a primary key. Foreign keys will maintain valid relationships between related records.

Composite unique constraints will also be used where necessary to ensure that a member's booking and membership references belong to the same member. In particular, BOOKING and PAYMENT will use the appropriate composite foreign-key relationships to ensure that the referenced membership history belongs to the same member.

### 6.2 Uniqueness

- Member email addresses must be unique regardless of letter case.
- Trainer email addresses must be unique regardless of letter case.
- A member must not have multiple active bookings for the same session.
- A booking must have only one attendance record.
- A trainer must not be assigned to the same session more than once.
- A booking status history must contain only one initial status event.

A partial unique index will be created on BOOKING using member_id and session_id, applying only to records with the BOOKED status. This prevents duplicate active bookings while allowing previous cancelled bookings to remain in the database. A new booking record must be created if a member wants to reserve the same session again.

### 6.3 Required Values and Valid Ranges

- Class capacity must be greater than zero.
- Session end time must be later than its start time.
- Payment amounts must be positive.
- Required member, session and membership references must not be null.
- Membership and plan-price validity periods must be non-empty.
- Membership and plan-price periods must not overlap where they relate to the same member or plan.

Membership history periods will use PostgreSQL daterange values with inclusive start dates and exclusive end dates. The btree_gist extension and a GiST exclusion constraint will prevent overlapping membership periods for the same member.

PLAN_PRICE_HISTORY will also use effective date ranges with inclusive start dates and exclusive end dates. A GiST exclusion constraint will prevent overlapping price periods for the same membership plan. This ensures that only one historical price applies to a particular plan on any given date.

### 6.4 Date and Time Handling

The business timezone is Africa/Accra. Timestamp values will be stored using timestamptz, while business dates will use date.

Reporting periods and membership eligibility checks will use the appropriate local business date.

Reports will receive an explicit reference date or timestamp rather than relying on the database server's current date.

### 6.5 Referential Actions

Foreign keys will maintain relationships between related records. Historical business records must not be deleted simply because a member, trainer or membership plan becomes inactive.

Members and trainers will be marked inactive rather than deleted. Existing bookings, membership history, payments, attendance records and notes will be retained when a member becomes inactive. Deactivation prevents new bookings but does not remove or alter historical records.

Existing trainer assignments will also be retained when a trainer becomes inactive. Inactive trainers cannot be assigned to new sessions.

Important historical relationships will use ON DELETE RESTRICT or NO ACTION where deletion could remove or invalidate business history.

IMPORT_BOOKING_RAW records will be retained as source evidence. DATA_QUARANTINE records will reference their original raw import records through a foreign key using ON DELETE RESTRICT. This prevents a raw import record from being deleted while quarantine records still reference it.

Cascade deletion will only be considered for dependent data that has no independent historical or business value.

## 7. Booking, Capacity and Scheduling Management

### 7.1 Booking and Capacity Management

Bookings will only be accepted for class sessions that are open for booking and have not been cancelled. Before creating a booking, the database will verify that the session is eligible for booking, the member is active, the membership is valid for the session date and sufficient capacity is available.

The booking operation will lock the relevant CLASS_SESSION record before checking the number of active bookings and creating a new booking. This prevents two transactions from independently seeing the same available space and both booking it.

The capacity check and booking creation will take place within the same transaction. If the session has reached its capacity, the new booking will be rejected.

Only bookings with status BOOKED count towards active occupancy. CANCELLED and LATE_CANCELLED bookings do not count towards capacity.

A member cannot hold more than one active booking for the same session. A cancelled booking remains in the database, and a new booking must be created if the member wants to reserve the session again.

When the capacity of a class session is reduced, the database will check the number of existing active bookings before accepting the change. The new capacity must not be lower than the current number of active bookings. The capacity update and validation will be performed within the same transaction while locking the session record.

When a class session is cancelled, its status will be changed to CANCELLED and all active bookings for that session will be cancelled within the same database transaction. Corresponding BOOKING_STATUS_HISTORY records will be created for each affected booking. If any part of the operation fails, the entire transaction will be rolled back.

Cancelling a booking will update its status and create a corresponding record in BOOKING_STATUS_HISTORY. The original booking record will not be deleted. If an attendance record already exists, it will be retained rather than automatically deleted when the booking is cancelled.

Every new booking will start with the BOOKED status and have an initial record in BOOKING_STATUS_HISTORY. For the initial history record, old_status will be NULL because the booking has no earlier status, while new_status will be BOOKED. For subsequent status changes, both the previous and new statuses will be recorded.

The booking update and its corresponding history record must be created within the same database transaction. Booking status changes will be performed through a controlled database operation so that changes cannot bypass the history records.

### 7.2 Trainer and Room Scheduling

A trainer must not be assigned to overlapping class sessions. The same physical room must not be allocated to overlapping sessions.

Room scheduling conflicts will be prevented using a database exclusion constraint that checks overlapping time periods for the same physical room.

Trainer scheduling conflicts will be checked through a controlled database operation or trigger because trainer assignments and session times are stored in separate tables. The operation will check the trainer's existing assignments and prevent the same trainer from being assigned to overlapping sessions. Appropriate locking will be used to protect against simultaneous scheduling changes.

Cancelled sessions will not block future room or trainer assignments.

When a trainer becomes inactive, their existing session assignments will be retained as historical records. The trainer will not be assigned to new sessions while inactive. Any necessary replacement of a trainer on a future session must be recorded through the normal assignment and auditing process.

Once a class session has been completed, its trainer assignments will be treated as historical records and will not be changed through normal scheduling operations. Any exceptional correction must be authorised and recorded in the audit log, including the reason, the actor and the date and time of the change.

Changes to trainer assignments will be recorded in AUDIT_LOG, including the session, the trainer added or removed, the action performed, the date and time, and the actor responsible.

### 7.3 In-Person and Virtual Sessions

CLASS_SESSION will support both IN_PERSON and VIRTUAL values in its delivery_mode attribute.

An IN_PERSON session must reference a physical room and must not have a meeting URL.

A VIRTUAL session must have a meeting URL and must not reference a physical room.

These rules will be enforced through database constraints so that the two formats are stored consistently.

A class session's status will be managed through controlled database operations. A scheduled session may become COMPLETED after it has taken place or CANCELLED if it will not take place.

A completed session cannot be changed to CANCELLED through normal operations because attendance and other historical records may already exist. Any exceptional correction to a session's status must be authorised and recorded in AUDIT_LOG, including the previous status, corrected status, responsible actor, date and time, and reason.

### 7.4 Trainer Assignment Requirement

A class session may be created before a trainer is assigned, but it cannot be changed to SCHEDULED unless at least one active trainer has been assigned through SESSION_TRAINER.

The database will enforce this requirement through a controlled operation or database trigger. This prevents sessions from being scheduled without a trainer and ensures that trainer assignments remain valid.

## 8. Membership, Payments and Attendance

### 8.1 Membership Management

A member can have multiple membership history records over time. Each record identifies the membership plan and the period during which it applies.

When a member changes membership plans, the existing membership history record will be closed by setting its end date, and a new record will be created for the new plan. Previous membership records will be retained so that the studio can identify which plan a member held during any past period.

Plan price changes will also create new records in PLAN_PRICE_HISTORY with their effective dates. Existing price history records will not be overwritten when a new price is introduced.

### 8.2 Membership Eligibility for Bookings

Each booking must reference a MEMBER_PLAN_HISTORY record belonging to the same member.

The membership period must cover the local business date of the scheduled class session. This ensures that a member cannot use an expired or future membership period to make a booking.

Membership validity periods will use an inclusive start date and an exclusive end date. This allows one membership period to end on the same date that another begins without creating an overlap.

A database constraint will prevent overlapping membership periods for the same member. The booking operation will also verify that the referenced membership period is valid before accepting the booking.

Each booking will retain its reference to the MEMBER_PLAN_HISTORY record used when the booking was created. If the member later changes membership plans, the existing booking will not be reassigned to the new membership record.

Inactive members cannot create new bookings.

### 8.3 Payment Management

Each payment must reference a MEMBER_PLAN_HISTORY record, even when the payment is not linked to a specific booking. The member associated with the payment must match the member associated with that membership history record.

A payment may also reference a booking, but this reference is optional. If a booking is provided, it must belong to the same member as the payment.

The payment date does not have to fall within the membership validity period. This allows the database to preserve the actual date a payment was received without incorrectly assuming that it must match the period covered by the membership.

The actual amount received will be stored independently of the plan's current price so that historical payments remain accurate even when prices change.

When a payment is associated with a membership plan, the applicable plan price will be determined using the PLAN_PRICE_HISTORY record whose effective period covers the relevant pricing date. The price history will be used as a reference for expected charges, while PAYMENT.amount_paid will record the actual amount received.

Payment records will be retained as historical financial records and will not be silently deleted or overwritten. If a payment is recorded incorrectly, the correction must be authorised and recorded in AUDIT_LOG, including the original and corrected values, the responsible actor, the date and time, and the reason.

Refund processing is outside the scope of this design and can be introduced later through separate financial transaction records.

### 8.4 Attendance Management

Attendance will be stored separately from bookings because making a booking does not mean that a member attended the class.

Each attendance record must reference one booking, and a booking can have no more than one attendance record.

Attendance can only be recorded after the scheduled session has ended and its status is COMPLETED. The attendance status will be either ATTENDED or ABSENT.

Attendance cannot be recorded for a cancelled session. Keeping attendance separate allows the studio to distinguish between members who reserved a place and members who actually attended.

Any correction to an attendance record must be authorised and recorded in AUDIT_LOG. The audit entry will identify the affected attendance record, the previous and corrected values, the actor responsible, the date and time, and the reason for the correction.

## 9. Data Import and Handling Invalid Records

The original booking data will first be loaded into IMPORT_BOOKING_RAW. This allows the original records to be retained before validation and transformation.

Records that fail validation will be recorded in DATA_QUARANTINE with an explanation of the problem.

Imported records will be validated before they are added to the main booking tables. Original spreadsheet values will be preserved in IMPORT_BOOKING_RAW, while records that fail validation will be stored in DATA_QUARANTINE with the reason for rejection.

The source data does not provide all the information required by the new database. In particular, some booking timestamps, historical membership details, attendance records, payments and complete session schedules are missing.

Missing historical information, such as the original booking date, payment status or attendance status, will not be invented. Where the lab requires a provisional BOOKED status for otherwise valid imported records, this will be treated as an explicit import assumption. The initial status-history timestamp will represent the import event, not an unknown original booking time.

Quarantined records will remain available for review and correction rather than being silently discarded.

Two known data-quality issues require attention:

- The Strength session dated 7 February 2025 has nine booking rows against a stated capacity of eight. All nine related rows should be quarantined together until the conflict is resolved.
- The two Kwame Pilates records, IDs 6 and 95, have email addresses that differ only by letter case. They should be quarantined pending confirmation rather than automatically treated as separate valid bookings.

Original source rows must remain available even when they are quarantined.

## 10. Reporting Requirements

The database must support reports covering:

1. Class occupancy and booking numbers.
2. Trainer assignments and bookings associated with their sessions.
3. Member attendance.
4. Booking status and booking history.
5. Membership plan changes and membership history.
6. Payments received.

Class occupancy reports must include sessions with no bookings where appropriate. Trainer reports must include trainers who have no bookings. Attendance reports should also make it possible to identify members who have no recorded attendance.

Historical booking reports will use BOOKING_STATUS_HISTORY to determine the status of each booking at the requested reporting date. The report will consider the most recent status change recorded on or before that date rather than relying on the booking's current status.

Where a session has multiple trainers, its bookings may be attributed to each assigned trainer in trainer-level reports. As a result, the sum of bookings across individual trainers may be greater than the studio's total number of unique bookings. Studio-wide booking totals will count each booking only once.

For the February 2025 reporting period, the date range is 1 February 2025 to 1 March 2025, with the end date excluded.

### 10.1 Additional Improvement: Member Engagement View

An additional improvement will be a PostgreSQL view called MEMBER_ENGAGEMENT_VIEW.

The view will use existing MEMBER, BOOKING, ATTENDANCE and CLASS_SESSION records to show each member's most recent attendance date and the number of days since that attendance.

Members who have never attended a recorded class will also be included. This will be achieved using LEFT JOIN operations so that members without attendance records are not excluded.

The view will help the studio identify inactive members and support follow-up activities without introducing another table or duplicating existing data.

## 11. Security, Auditing and Data Retention

The database should use appropriate access permissions to protect member and business information.

The Java application should connect using a dedicated database account with only the permissions required by the application. SQL statements should use parameters, and database credentials should not be stored directly in source code.

Member notes may contain sensitive personal information, particularly injury-related information. Access to these notes should therefore be more restricted than access to ordinary booking information.

Member, trainer, booking, payment and membership history records should be retained where they are needed for business operations and historical reporting. Records should not be permanently deleted simply because a member or trainer becomes inactive.

AUDIT_LOG will store general information about important changes, including the affected entity, record ID, action, timestamp and responsible actor.

Because record IDs in AUDIT_LOG may refer to different tables, the entity name and record ID will not use a single conventional foreign key to the affected records. The database will enforce the actor relationship through a foreign key, while application or database-level auditing logic will ensure that audit entries are created for valid changes.

Where a specific history table is used, such as BOOKING_STATUS_HISTORY, normal foreign keys will maintain the relationship with the affected business records.

BOOKING_STATUS_HISTORY records will capture the previous status, new status, date and time of the change, and responsible actor. PLAN_PRICE_HISTORY preserves previous prices and their validity periods. MEMBER_PLAN_HISTORY preserves membership changes.

Trainer assignment changes and authorised corrections to attendance, payments and completed session records will also be recorded in AUDIT_LOG. These records will identify the affected information and the actor responsible for the change.

Regular database backups and appropriate retention procedures should be maintained to protect the information.

## 12. Ambiguity Log and Design Decisions

Some details in the source data and business requirements required interpretation before the database could be designed. The following decisions document how these ambiguities have been handled.

| Area | Decision | Reason |
|---|---|---|
| Trainer assignments | Use SESSION_TRAINER to support one or more trainers per session. | Allows the studio to assign multiple trainers without storing repeated trainer IDs in one field. |
| Booking cancellation | Retain cancelled bookings and record status changes. | Preserves booking history and supports historical reporting. |
| Membership changes | Use MEMBER_PLAN_HISTORY. | Preserves previous membership plans and their validity periods. |
| Plan pricing | Use PLAN_PRICE_HISTORY. | Prevents new prices from replacing historical prices. |
| Class capacity | Use database-side capacity checks, locking and transactions. | Prevents simultaneous bookings from exceeding capacity. |
| Trainer and room conflicts | Prevent overlapping assignments for the same trainer or physical room. | Avoids scheduling conflicts. |
| Member notes | Store notes in PostgreSQL using MEMBER_NOTE and NOTE_CATEGORY. | Keeps notes connected to members and other relational data. |
| Virtual classes | Support IN_PERSON and VIRTUAL session formats. | Allows the design to support future online classes. |
| Attendance | Store attendance separately from bookings. | A reservation does not prove that a member attended. |
| Auditing | Use ACTOR, AUDIT_LOG and specific history tables. | Identifies who made changes and preserves important business history. |
| Incomplete imports | Preserve raw records and quarantine invalid records. | Prevents missing or invalid information from being silently accepted. |
| Membership validity | Prevent overlapping membership periods for the same member. | Ensures that a member has a clear membership period on any given date. |

The decisions above provide a consistent basis for the conceptual and logical ERDs, PostgreSQL schema, seed data, SQL reports and Java data-access layer.