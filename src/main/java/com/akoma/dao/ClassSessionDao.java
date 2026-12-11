
package com.akoma.dao;

import com.akoma.database.DatabaseConnection;
import com.akoma.model.ClassSession;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

public class ClassSessionDao {

    // CREATE
    // Creates a DRAFT session, assigns a trainer, and then
    // changes it to the requested status within one transaction.
    public long create(
            ClassSession session,
            long trainerId,
            long actorId
    ) throws SQLException {

        validateSession(session, actorId);
        if (trainerId <= 0) {
            throw new IllegalArgumentException("Trainer ID must be positive.");
        }

        if (!"DRAFT".equals(session.getSessionStatus())
                && !"SCHEDULED".equals(session.getSessionStatus())) {
            throw new IllegalArgumentException(
                    "A new session must have DRAFT or SCHEDULED status."
            );
        }

        String insertSql = """
                INSERT INTO class_session (
                    class_type_id, room_id, start_time, end_time,
                    capacity, delivery_mode, meeting_url, session_status
                )
                VALUES (?, ?, ?, ?, ?, ?, ?, 'DRAFT')
                RETURNING session_id
                """;

        String assignmentSql = """
                INSERT INTO session_trainer (session_id, trainer_id)
                VALUES (?, ?)
                """;

        String scheduleSql = """
                UPDATE class_session
                SET session_status = ?
                WHERE session_id = ?
                """;

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                setActorContext(connection, actorId);

                long generatedId;

                // Insert the session as DRAFT first.
                try (PreparedStatement statement =
                             connection.prepareStatement(insertSql)) {

                    statement.setLong(1, session.getClassTypeId());

                    if (session.getRoomId() == null) {
                        statement.setNull(2, Types.BIGINT);
                    } else {
                        statement.setLong(2, session.getRoomId());
                    }

                    statement.setObject(3, session.getStartTime());
                    statement.setObject(4, session.getEndTime());
                    statement.setInt(5, session.getCapacity());
                    statement.setString(6, session.getDeliveryMode());
                    statement.setString(7, session.getMeetingUrl());

                    try (ResultSet resultSet = statement.executeQuery()) {
                        if (!resultSet.next()) {
                            throw new SQLException(
                                    "Session insert did not return a generated session_id."
                            );
                        }
                        generatedId = resultSet.getLong("session_id");
                    }
                }

                // Assign the trainer before scheduling.
                try (PreparedStatement statement =
                             connection.prepareStatement(assignmentSql)) {

                    statement.setLong(1, generatedId);
                    statement.setLong(2, trainerId);
                    statement.executeUpdate();
                }

                // Schedule only after a trainer has been assigned.
                if ("SCHEDULED".equals(session.getSessionStatus())) {

                    try (PreparedStatement statement =
                                 connection.prepareStatement(scheduleSql)) {

                        statement.setString(1, "SCHEDULED");
                        statement.setLong(2, generatedId);
                        statement.executeUpdate();
                    }
                }

                connection.commit();
                return generatedId;

            } catch (SQLException | RuntimeException exception) {
                rollbackPreservingOriginal(connection, exception);
                throw exception;
            }
        }
    }

    // READ ALL
    public List<ClassSession> findAll() throws SQLException {

        String sql = """
                SELECT session_id, class_type_id, room_id,
                       start_time, end_time, capacity,
                       delivery_mode, meeting_url, session_status
                FROM class_session
                ORDER BY start_time
                """;

        List<ClassSession> sessions = new ArrayList<>();

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {

            while (resultSet.next()) {
                sessions.add(mapSession(resultSet));
            }
        }

        return sessions;
    }

    // READ ONE
    public ClassSession findById(long sessionId) throws SQLException {

        String sql = """
                SELECT session_id, class_type_id, room_id,
                       start_time, end_time, capacity,
                       delivery_mode, meeting_url, session_status
                FROM class_session
                WHERE session_id = ?
                """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setLong(1, sessionId);

            try (ResultSet resultSet = statement.executeQuery()) {

                if (resultSet.next()) {
                    return mapSession(resultSet);
                }
            }
        }

        return null;
    }

    // UPDATE
    public boolean update(
            ClassSession session,
            long actorId
    ) throws SQLException {

        validateSession(session, actorId);
        if (session.getSessionId() <= 0) {
            throw new IllegalArgumentException("Session ID must be positive.");
        }

        String sql = """
                UPDATE class_session
                SET class_type_id = ?,
                    room_id = ?,
                    start_time = ?,
                    end_time = ?,
                    capacity = ?,
                    delivery_mode = ?,
                    meeting_url = ?,
                    session_status = ?
                WHERE session_id = ?
                """;

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                setActorContext(connection, actorId);

                int rowsUpdated;

                try (PreparedStatement statement =
                             connection.prepareStatement(sql)) {

                    statement.setLong(1, session.getClassTypeId());

                    if (session.getRoomId() == null) {
                        statement.setNull(2, Types.BIGINT);
                    } else {
                        statement.setLong(2, session.getRoomId());
                    }

                    statement.setObject(3, session.getStartTime());
                    statement.setObject(4, session.getEndTime());
                    statement.setInt(5, session.getCapacity());
                    statement.setString(6, session.getDeliveryMode());
                    statement.setString(7, session.getMeetingUrl());
                    statement.setString(8, session.getSessionStatus());
                    statement.setLong(9, session.getSessionId());

                    rowsUpdated = statement.executeUpdate();
                }

                connection.commit();
                return rowsUpdated > 0;

            } catch (SQLException | RuntimeException exception) {
                rollbackPreservingOriginal(connection, exception);
                throw exception;
            }
        }
    }

    // DELETE (SOFT DELETE / CANCELLATION)
    public boolean delete(
            long sessionId,
            long actorId
    ) throws SQLException {

        if (sessionId <= 0) {
            throw new IllegalArgumentException("Session ID must be positive.");
        }
        if (actorId <= 0) {
            throw new IllegalArgumentException("Actor ID must be positive.");
        }

        String sql = """
                UPDATE class_session
                SET session_status = 'CANCELLED'
                WHERE session_id = ?
                  AND session_status NOT IN ('CANCELLED', 'COMPLETED')
                """;

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                setActorContext(connection, actorId);

                int rowsUpdated;

                try (PreparedStatement statement =
                             connection.prepareStatement(sql)) {

                    statement.setLong(1, sessionId);
                    rowsUpdated = statement.executeUpdate();
                }

                connection.commit();
                return rowsUpdated > 0;

            } catch (SQLException | RuntimeException exception) {
                rollbackPreservingOriginal(connection, exception);
                throw exception;
            }
        }
    }

    private void validateSession(
            ClassSession session,
            long actorId
    ) {
        if (session == null) {
            throw new IllegalArgumentException("Class session must not be null.");
        }
        if (actorId <= 0) {
            throw new IllegalArgumentException("Actor ID must be positive.");
        }
        if (session.getClassTypeId() <= 0) {
            throw new IllegalArgumentException("Class type ID must be positive.");
        }
        if (session.getStartTime() == null || session.getEndTime() == null
                || !session.getEndTime().isAfter(session.getStartTime())) {
            throw new IllegalArgumentException(
                    "Session end time must be after its start time."
            );
        }
        if (session.getCapacity() <= 0) {
            throw new IllegalArgumentException("Session capacity must be positive.");
        }

        String deliveryMode = session.getDeliveryMode();
        if ("IN_PERSON".equals(deliveryMode)) {
            if (session.getRoomId() == null || session.getRoomId() <= 0
                    || session.getMeetingUrl() != null) {
                throw new IllegalArgumentException(
                        "An in-person session requires a room and no meeting URL."
                );
            }
        } else if ("VIRTUAL".equals(deliveryMode)) {
            if (session.getRoomId() != null
                    || session.getMeetingUrl() == null
                    || session.getMeetingUrl().isBlank()) {
                throw new IllegalArgumentException(
                        "A virtual session requires a meeting URL and no room."
                );
            }
        } else {
            throw new IllegalArgumentException(
                    "Delivery mode must be IN_PERSON or VIRTUAL."
            );
        }

        if (session.getSessionStatus() == null
                || !List.of("DRAFT", "SCHEDULED", "COMPLETED", "CANCELLED")
                        .contains(session.getSessionStatus())) {
            throw new IllegalArgumentException("Session status is invalid.");
        }
    }

    private void rollbackPreservingOriginal(
            Connection connection,
            Throwable originalException
    ) {
        try {
            connection.rollback();
        } catch (SQLException rollbackException) {
            originalException.addSuppressed(rollbackException);
        }
    }

    // SET AUDIT ACTOR
    private void setActorContext(
            Connection connection,
            long actorId
    ) throws SQLException {

        String sql = "SELECT set_config('app.actor_id', ?, true)";

        try (PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, String.valueOf(actorId));
            statement.execute();
        }
    }

    // MAP DATABASE ROW TO JAVA OBJECT
    private ClassSession mapSession(
            ResultSet resultSet
    ) throws SQLException {

        long roomValue = resultSet.getLong("room_id");
        Long roomId = resultSet.wasNull() ? null : roomValue;

        OffsetDateTime startTime =
                resultSet.getObject("start_time", OffsetDateTime.class);

        OffsetDateTime endTime =
                resultSet.getObject("end_time", OffsetDateTime.class);

        return new ClassSession(
                resultSet.getLong("session_id"),
                resultSet.getLong("class_type_id"),
                roomId,
                startTime,
                endTime,
                resultSet.getInt("capacity"),
                resultSet.getString("delivery_mode"),
                resultSet.getString("meeting_url"),
                resultSet.getString("session_status")
        );
    }
}
