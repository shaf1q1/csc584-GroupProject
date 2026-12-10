package com.residencevoice.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Utility class to manage JDBC connection to Apache Derby (Java DB).
 */
public class DBConnection {

    private static final String DB_URL = "jdbc:derby://localhost:1527/ResidenceVoiceDB";
    private static final String DB_USER = "app";
    private static final String DB_PASSWORD = "app";

    // Returns an active database connection
    public static Connection getConnection() throws SQLException {
        try {
            // Load Apache Derby Client Driver
            Class.forName("org.apache.derby.jdbc.ClientDriver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("Apache Derby JDBC Driver not found.", e);
        }
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
    }
}