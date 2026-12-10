package com.residencevoice.dao;

import com.residencevoice.model.User;
import com.residencevoice.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object (DAO) for handling CRUD operations on the USERS table.
 */
public class UserDAO {

    // CREATE: Register a new student account
    public boolean registerStudent(User user) {
        String sql = "INSERT INTO USERS (USER_ID, FULL_NAME, PHONE, RESIDENTIAL_BLOCK, ROOM_NUMBER, TECHNICAL_UNIT, PASSWORD, ROLE) "
                   + "VALUES (?, ?, ?, ?, ?, NULL, ?, 'STUDENT')";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, user.getUserId());
            ps.setString(2, user.getFullName());
            ps.setString(3, user.getPhone());
            ps.setString(4, user.getResidentialBlock());
            ps.setString(5, user.getRoomNumber());
            ps.setString(6, user.getPassword());

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // CREATE (Admin Staff CRUD): Register a new technician staff account
    public boolean addTechnician(User tech) {
        String sql = "INSERT INTO USERS (USER_ID, FULL_NAME, PHONE, RESIDENTIAL_BLOCK, ROOM_NUMBER, TECHNICAL_UNIT, PASSWORD, ROLE) "
                   + "VALUES (?, ?, ?, 'Maintenance Office', 'B-00', ?, ?, 'TECHNICIAN')";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, tech.getUserId());
            ps.setString(2, tech.getFullName());
            ps.setString(3, tech.getPhone());
            ps.setString(4, tech.getTechnicalUnit());
            ps.setString(5, tech.getPassword());

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // READ: Validate user login credentials (plaintext)
    public User authenticate(String userId, String password) {
        User user = null;
        String sql = "SELECT * FROM USERS WHERE USER_ID = ? AND PASSWORD = ?";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, userId);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                user = mapResultSetToUser(rs);
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return user;
    }

    // UPDATE: Update student contact details, room placement, and optional password
    public boolean updateStudentProfile(User user, String newPassword) {
        boolean changePassword = (newPassword != null && !newPassword.trim().isEmpty());
        String sql;
        if (changePassword) {
            sql = "UPDATE USERS SET PHONE = ?, RESIDENTIAL_BLOCK = ?, ROOM_NUMBER = ?, PASSWORD = ? WHERE USER_ID = ?";
        } else {
            sql = "UPDATE USERS SET PHONE = ?, RESIDENTIAL_BLOCK = ?, ROOM_NUMBER = ? WHERE USER_ID = ?";
        }

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, user.getPhone());
            ps.setString(2, user.getResidentialBlock());
            ps.setString(3, user.getRoomNumber());

            if (changePassword) {
                ps.setString(4, newPassword.trim());
                ps.setString(5, user.getUserId());
            } else {
                ps.setString(4, user.getUserId());
            }

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // READ: Retrieve all technician accounts for Admin management & analytics
    public List<User> getAllTechnicians() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM USERS WHERE ROLE = 'TECHNICIAN' ORDER BY USER_ID ASC";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapResultSetToUser(rs));
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // DELETE (Admin Staff CRUD): Remove a technician account
    public boolean deleteTechnician(String staffId) {
        String sql = "DELETE FROM USERS WHERE USER_ID = ? AND ROLE = 'TECHNICIAN'";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, staffId);

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Helper method to convert a ResultSet row into a User object
    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getString("USER_ID"));
        u.setFullName(rs.getString("FULL_NAME"));
        u.setPhone(rs.getString("PHONE"));
        u.setResidentialBlock(rs.getString("RESIDENTIAL_BLOCK"));
        u.setRoomNumber(rs.getString("ROOM_NUMBER"));
        u.setTechnicalUnit(rs.getString("TECHNICAL_UNIT"));
        u.setRole(rs.getString("ROLE"));
        return u;
    }
}