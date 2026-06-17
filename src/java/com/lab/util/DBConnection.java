package com.lab.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    // ---------------------------------------------------------------
    // CONFIGURE THESE TO MATCH YOUR MYSQL SETUP
    // ---------------------------------------------------------------
    private static final String HOST     = "localhost";
    private static final String PORT     = "3307";   // Change to 3306 if needed
    private static final String DATABASE = "hotelmanagementsystem";
    private static final String USER     = "root";
    private static final String PASSWORD = "";        // Add your MySQL password here if set
    // ---------------------------------------------------------------

    private static final String URL =
        "jdbc:mysql://" + HOST + ":" + PORT + "/" + DATABASE
        + "?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";

    public static Connection getConnection() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("DB SUCCESS: Connected to " + DATABASE + " on port " + PORT);
            return conn;
        } catch (ClassNotFoundException e) {
            System.err.println("DB ERROR: mysql-connector JAR not found - " + e.getMessage());
        } catch (SQLException e) {
            System.err.println("DB ERROR: Connection failed - " + e.getMessage());
            System.err.println("  URL tried: " + URL);
            System.err.println("  User: " + USER);
            System.err.println("  Check: Is MySQL running? Is the database name correct? Is the password correct?");
        }
        return null; // Connection failed
    }
}
