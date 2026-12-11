
package com.akoma.database;

import io.github.cdimascio.dotenv.Dotenv;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class DatabaseConnection {

    private static final Dotenv dotenv = Dotenv.configure()
            .ignoreIfMissing()
            .load();

    private DatabaseConnection() {
    }

    public static Connection getConnection() throws SQLException {

        String url = dotenv.get("AKOMA_DB_URL");
        String username = dotenv.get("AKOMA_DB_USER");
        String password = dotenv.get("AKOMA_DB_PASSWORD");

        if (url == null || username == null || password == null) {
            throw new IllegalStateException(
                    "Database configuration is missing. Set AKOMA_DB_URL, AKOMA_DB_USER, and AKOMA_DB_PASSWORD in the environment or local .env file."
            );
        }

        return DriverManager.getConnection(url, username, password);
    }
}
