
package com.akoma.dao;

import com.akoma.database.DatabaseConnection;
import com.akoma.model.Member;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class MemberDao {

    public List<Member> findAll() throws SQLException {

        String sql = """
                SELECT member_id, first_name, middle_name,
                       last_name, email, phone, date_joined, is_active
                FROM member
                ORDER BY member_id
                """;

        List<Member> members = new ArrayList<>();

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {

            while (resultSet.next()) {

                Member member = new Member(
                        resultSet.getLong("member_id"),
                        resultSet.getString("first_name"),
                        resultSet.getString("middle_name"),
                        resultSet.getString("last_name"),
                        resultSet.getString("email"),
                        resultSet.getString("phone"),
                        resultSet.getDate("date_joined") == null
                                ? null
                                : resultSet.getDate("date_joined").toLocalDate(),
                        resultSet.getBoolean("is_active")
                );

                members.add(member);
            }
        }

        return members;
    }

    public Member findById(long memberId) throws SQLException {

        String sql = """
                SELECT member_id, first_name, middle_name,
                       last_name, email, phone, date_joined, is_active
                FROM member
                WHERE member_id = ?
                """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setLong(1, memberId);

            try (ResultSet resultSet = statement.executeQuery()) {

                if (resultSet.next()) {
                    return new Member(
                            resultSet.getLong("member_id"),
                            resultSet.getString("first_name"),
                            resultSet.getString("middle_name"),
                            resultSet.getString("last_name"),
                            resultSet.getString("email"),
                            resultSet.getString("phone"),
                            resultSet.getDate("date_joined") == null
                                    ? null
                                    : resultSet.getDate("date_joined").toLocalDate(),
                            resultSet.getBoolean("is_active")
                    );
                }
            }
        }

        return null;
    }
}
