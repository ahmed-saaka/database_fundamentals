
package com.akoma.dao;

import com.akoma.database.DatabaseConnection;
import com.akoma.model.Member;

import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class MemberDao {

    public long create(Member member, long actorId) throws SQLException {

        validateMember(member);
        validateActorId(actorId);

        String sql = """
                INSERT INTO member (
                    first_name, middle_name, last_name,
                    email, phone, date_joined, is_active
                )
                VALUES (?, ?, ?, ?, ?, ?, ?)
                RETURNING member_id
                """;

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                setActorContext(connection, actorId);

                long generatedId;

                try (PreparedStatement statement =
                             connection.prepareStatement(sql)) {

                    statement.setString(1, member.getFirstName());
                    statement.setString(2, member.getMiddleName());
                    statement.setString(3, member.getLastName());
                    statement.setString(4, member.getEmail());
                    statement.setString(5, member.getPhone());

                    if (member.getDateJoined() != null) {
                        statement.setObject(6, member.getDateJoined());
                    } else {
                        statement.setNull(6, Types.DATE);
                    }

                    statement.setBoolean(7, member.isActive());

                    try (ResultSet resultSet = statement.executeQuery()) {
                        if (!resultSet.next()) {
                            throw new SQLException(
                                    "Member insert did not return a generated member_id."
                            );
                        }
                        generatedId = resultSet.getLong("member_id");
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

    public List<Member> findAll() throws SQLException {

        String sql = "SELECT * FROM member ORDER BY member_id";

        List<Member> members = new ArrayList<>();

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {

            while (resultSet.next()) {
                members.add(mapMember(resultSet));
            }
        }

        return members;
    }

    public Member findById(long memberId) throws SQLException {

        String sql = "SELECT * FROM member WHERE member_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setLong(1, memberId);

            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return mapMember(resultSet);
                }
            }
        }

        return null;
    }

    public boolean update(Member member, long actorId) throws SQLException {

        validateMember(member);
        if (member.getMemberId() <= 0) {
            throw new IllegalArgumentException("Member ID must be positive.");
        }
        validateActorId(actorId);

        String sql = """
                UPDATE member
                SET first_name = ?,
                    middle_name = ?,
                    last_name = ?,
                    email = ?,
                    phone = ?,
                    date_joined = ?,
                    is_active = ?
                WHERE member_id = ?
                """;

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                setActorContext(connection, actorId);

                int rowsUpdated;

                try (PreparedStatement statement =
                             connection.prepareStatement(sql)) {

                    statement.setString(1, member.getFirstName());
                    statement.setString(2, member.getMiddleName());
                    statement.setString(3, member.getLastName());
                    statement.setString(4, member.getEmail());
                    statement.setString(5, member.getPhone());

                    if (member.getDateJoined() != null) {
                        statement.setObject(6, member.getDateJoined());
                    } else {
                        statement.setNull(6, Types.DATE);
                    }

                    statement.setBoolean(7, member.isActive());
                    statement.setLong(8, member.getMemberId());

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

    public boolean delete(long memberId, long actorId) throws SQLException {

        if (memberId <= 0) {
            throw new IllegalArgumentException("Member ID must be positive.");
        }
        validateActorId(actorId);

        // Members are deactivated rather than physically deleted.
        String sql = """
                UPDATE member
                SET is_active = FALSE
                WHERE member_id = ?
                  AND is_active = TRUE
                """;

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                setActorContext(connection, actorId);

                int rowsUpdated;

                try (PreparedStatement statement =
                             connection.prepareStatement(sql)) {

                    statement.setLong(1, memberId);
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

    private void validateMember(Member member) {
        if (member == null) {
            throw new IllegalArgumentException("Member must not be null.");
        }
        if (member.getFirstName() == null || member.getFirstName().isBlank()) {
            throw new IllegalArgumentException("Member first name is required.");
        }
        if (member.getLastName() == null || member.getLastName().isBlank()) {
            throw new IllegalArgumentException("Member last name is required.");
        }
    }

    private void validateActorId(long actorId) {
        if (actorId <= 0) {
            throw new IllegalArgumentException("Actor ID must be positive.");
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

    private void setActorContext(
            Connection connection, long actorId) throws SQLException {

        String sql = "SELECT set_config('app.actor_id', ?, true)";

        try (PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, String.valueOf(actorId));
            statement.execute();
        }
    }

    private Member mapMember(ResultSet resultSet) throws SQLException {

        Date joinedDate = resultSet.getDate("date_joined");

        LocalDate dateJoined = joinedDate == null
                ? null
                : joinedDate.toLocalDate();

        return new Member(
                resultSet.getLong("member_id"),
                resultSet.getString("first_name"),
                resultSet.getString("middle_name"),
                resultSet.getString("last_name"),
                resultSet.getString("email"),
                resultSet.getString("phone"),
                dateJoined,
                resultSet.getBoolean("is_active")
        );
    }
}
