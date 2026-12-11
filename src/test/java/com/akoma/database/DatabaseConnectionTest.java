
package com.akoma.database;

import org.junit.jupiter.api.Test;

import java.sql.Connection;
import java.sql.SQLException;

import static org.junit.jupiter.api.Assertions.assertTrue;

class DatabaseConnectionTest {

    @Test
    void shouldConnectToAkomaDatabase() throws SQLException {

        try (Connection connection = DatabaseConnection.getConnection()) {

            assertTrue(connection.isValid(2));
        }
    }
}
