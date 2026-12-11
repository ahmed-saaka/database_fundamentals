
package com.akoma.dao;

import com.akoma.database.DatabaseConnection;
import com.akoma.model.ClassSession;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ClassSessionDao {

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

                long roomValue = resultSet.getLong("room_id");
                Long roomId = resultSet.wasNull() ? null : roomValue;

                ClassSession session = new ClassSession(
                        resultSet.getLong("session_id"),
                        resultSet.getLong("class_type_id"),
                        roomId,
                        resultSet.getObject(
                                "start_time",
                                java.time.OffsetDateTime.class
                        ),
                        resultSet.getObject(
                                "end_time",
                                java.time.OffsetDateTime.class
                        ),
                        resultSet.getInt("capacity"),
                        resultSet.getString("delivery_mode"),
                        resultSet.getString("meeting_url"),
                        resultSet.getString("session_status")
                );

                sessions.add(session);
            }
        }

        return sessions;
    }
}
