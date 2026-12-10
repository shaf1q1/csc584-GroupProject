package com.residencevoice.dao;

import com.residencevoice.model.Notice;
import com.residencevoice.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Data Access Object (DAO) for managing hostel maintenance announcements.
 */
public class NoticeDAO {

    // CREATE: Publish a new maintenance notice
    public boolean publishNotice(String targetBlock, String title) {
        String sql = "INSERT INTO NOTICES (TARGET_BLOCK, NOTICE_TITLE) VALUES (?, ?)";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, targetBlock);
            ps.setString(2, title);

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // READ (Enhancement #6): Retrieve latest notice matching the student's residential block or All Blocks
    public Notice getLatestNoticeForBlock(String studentBlock) {
        Notice notice = null;
        String sql = "SELECT * FROM NOTICES WHERE TARGET_BLOCK = 'All Residential Blocks' "
                   + "OR TARGET_BLOCK = ? OR ? LIKE '%' || TARGET_BLOCK || '%' "
                   + "ORDER BY NOTICE_ID DESC";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, studentBlock);
            ps.setString(2, studentBlock);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                notice = new Notice();
                notice.setNoticeId(rs.getInt("NOTICE_ID"));
                notice.setTargetBlock(rs.getString("TARGET_BLOCK"));
                notice.setNoticeTitle(rs.getString("NOTICE_TITLE"));
                notice.setCreatedAt(rs.getTimestamp("CREATED_AT"));
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return notice;
    }

    // READ: Retrieve overall latest notice for Admin Dashboard
    public Notice getLatestNotice() {
        Notice notice = null;
        String sql = "SELECT * FROM NOTICES ORDER BY NOTICE_ID DESC";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                notice = new Notice();
                notice.setNoticeId(rs.getInt("NOTICE_ID"));
                notice.setTargetBlock(rs.getString("TARGET_BLOCK"));
                notice.setNoticeTitle(rs.getString("NOTICE_TITLE"));
                notice.setCreatedAt(rs.getTimestamp("CREATED_AT"));
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return notice;
    }
}