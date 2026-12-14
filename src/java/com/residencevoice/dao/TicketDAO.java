package com.residencevoice.dao;

import com.residencevoice.model.Ticket;
import com.residencevoice.model.TicketLog;
import com.residencevoice.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object (DAO) for handling Ticket CRUD, Auto-Routing to Specific
 * Technical Unit Staff, Load Balancing, Reassignment, and SLA Analytics.
 */
public class TicketDAO {

    // HELPER: Find the specific technician with the fewest active tickets in a technical unit
    public String[] findLeastLoadedTechnician(String unit) {
        String[] selectedTech = null; // [0] = USER_ID, [1] = FULL_NAME

        // Match core unit keyword so both 'Plumbing' and 'Plumbing Unit' in USERS table work
        String unitKeyword = "";
        if (unit != null) {
            String upperUnit = unit.trim().toUpperCase();
            if (upperUnit.contains("ELECTRICAL")) {
                unitKeyword = "%ELECTRICAL%";
            } else if (upperUnit.contains("PLUMBING")) {
                unitKeyword = "%PLUMBING%";
            } else if (upperUnit.contains("CIVIL")) {
                unitKeyword = "%CIVIL%";
            } else if (upperUnit.contains("CARPENTRY") || upperUnit.contains("FURNITURE")) {
                unitKeyword = "%CARPENTRY%";
            } else {
                unitKeyword = "%" + upperUnit + "%";
            }
        }

        String sql = "SELECT u.USER_ID, u.FULL_NAME, COUNT(t.TICKET_ID) AS ACTIVE_COUNT "
                   + "FROM USERS u "
                   + "LEFT JOIN TICKETS t ON TRIM(UPPER(u.USER_ID)) = TRIM(UPPER(t.ASSIGNED_TECH_ID)) "
                   + "AND t.STATUS <> 'Resolved' "
                   + "AND (t.IS_DUPLICATE = FALSE OR t.IS_DUPLICATE IS NULL) "
                   + "WHERE TRIM(UPPER(u.ROLE)) = 'TECHNICIAN' "
                   + "AND TRIM(UPPER(u.TECHNICAL_UNIT)) LIKE ? "
                   + "GROUP BY u.USER_ID, u.FULL_NAME "
                   + "ORDER BY ACTIVE_COUNT ASC, u.USER_ID ASC";

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, unitKeyword);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                selectedTech = new String[2];
                selectedTech[0] = rs.getString("USER_ID").trim();
                selectedTech[1] = rs.getString("FULL_NAME").trim();
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return selectedTech;
    }

    // CREATE: Submit complaint & auto-route directly to specific technician in that unit
    public int createTicket(Ticket ticket) {
        String priority = "MEDIUM";
        String unit = "Civil & Structure Unit";

        String category = ticket.getCategory();
        if (category != null) {
            if (category.startsWith("Electrical")) {
                priority = "HIGH";
                unit = "Electrical Unit";
            } else if (category.startsWith("Plumbing")) {
                priority = "MEDIUM";
                unit = "Plumbing Unit";
            } else if (category.startsWith("Furniture")) {
                priority = "LOW";
                unit = "Carpentry Unit";
            } else {
                priority = "MEDIUM";
                unit = "Civil & Structure Unit";
            }
        }

        // Check if an unresolved ticket already exists for the exact same room & category
        int existingTicketId = findActiveTicketId(ticket.getResidentialBlock(), ticket.getRoomNumber(), category);
        boolean isDuplicate = (existingTicketId > 0);

        // Automatically find the specific staff member in the matched technical unit
        String[] assignedTech = findLeastLoadedTechnician(unit);
        String assignedTechId = null;
        String assignedTechName = unit;

        if (assignedTech != null) {
            assignedTechId = assignedTech[0];
            assignedTechName = assignedTech[1];
        }

        String sql = "INSERT INTO TICKETS (STUDENT_ID, RESIDENTIAL_BLOCK, ROOM_NUMBER, CATEGORY, DESCRIPTION, PHOTO_NAME, "
                   + "PRIORITY, ASSIGNED_UNIT, ASSIGNED_TECH_ID, STATUS, TECH_REMARKS, IS_DUPLICATE, DUPLICATE_OF) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'Pending', ?, ?, ?)";

        int generatedId = -1;
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, ticket.getStudentId());
            ps.setString(2, ticket.getResidentialBlock());
            ps.setString(3, ticket.getRoomNumber());
            ps.setString(4, category);
            ps.setString(5, ticket.getDescription());
            ps.setString(6, ticket.getPhotoName());
            ps.setString(7, priority);
            ps.setString(8, unit);

            if (assignedTechId != null) {
                ps.setString(9, assignedTechId);
            } else {
                ps.setNull(9, Types.VARCHAR);
            }

            ps.setString(10, "Auto-assigned to " + assignedTechName + " (" + unit + ")");
            ps.setBoolean(11, isDuplicate);

            if (isDuplicate) {
                ps.setInt(12, existingTicketId);
            } else {
                ps.setNull(12, Types.INTEGER);
            }

            ps.executeUpdate();
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) {
                generatedId = keys.getInt(1);
                String logMsg = "Ticket submitted and routed to " + unit + ".";
                if (assignedTech != null) {
                    logMsg = "Ticket submitted and auto-assigned to " + assignedTechName + " (" + unit + ").";
                }
                addTicketLog(generatedId, "Pending", logMsg);
            }
            keys.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return generatedId;
    }

    // HELPER: Check for existing unresolved ticket in the same block, room & category
    public int findActiveTicketId(String block, String room, String category) {
        int foundId = 0;
        String sql = "SELECT TICKET_ID FROM TICKETS WHERE RESIDENTIAL_BLOCK = ? AND ROOM_NUMBER = ? "
                   + "AND CATEGORY = ? AND STATUS <> 'Resolved' ORDER BY TICKET_ID ASC";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, block);
            ps.setString(2, room);
            ps.setString(3, category);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                foundId = rs.getInt("TICKET_ID");
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return foundId;
    }

    // READ: Get active ticket in student's room for proactive duplicate warning
    public Ticket getActiveRoomTicket(String block, String room) {
        Ticket ticket = null;
        String sql = "SELECT t.*, u.FULL_NAME, tech.FULL_NAME AS TECH_NAME "
                   + "FROM TICKETS t "
                   + "JOIN USERS u ON t.STUDENT_ID = u.USER_ID "
                   + "LEFT JOIN USERS tech ON TRIM(UPPER(t.ASSIGNED_TECH_ID)) = TRIM(UPPER(tech.USER_ID)) "
                   + "WHERE t.RESIDENTIAL_BLOCK = ? AND t.ROOM_NUMBER = ? AND t.STATUS <> 'Resolved' "
                   + "ORDER BY t.TICKET_ID DESC";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, block);
            ps.setString(2, room);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                ticket = mapResultSetToTicket(rs);
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ticket;
    }

    // READ: Student personal ticket history
    public List<Ticket> getTicketsByStudent(String studentId, String statusFilter) {
        List<Ticket> list = new ArrayList<>();
        boolean hasFilter = (statusFilter != null && !statusFilter.isEmpty() && !"ALL".equalsIgnoreCase(statusFilter));

        String sql = "SELECT t.*, u.FULL_NAME, tech.FULL_NAME AS TECH_NAME "
                   + "FROM TICKETS t "
                   + "JOIN USERS u ON t.STUDENT_ID = u.USER_ID "
                   + "LEFT JOIN USERS tech ON TRIM(UPPER(t.ASSIGNED_TECH_ID)) = TRIM(UPPER(tech.USER_ID)) "
                   + "WHERE t.STUDENT_ID = ? ";
        if (hasFilter) {
            sql += "AND t.STATUS = ? ";
        }
        sql += "ORDER BY t.CREATED_AT DESC";

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, studentId);
            if (hasFilter) {
                ps.setString(2, statusFilter);
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapResultSetToTicket(rs));
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // READ + SEARCH: Technician personal assigned work queue (sorted HIGH -> LOW)
    public List<Ticket> getTicketsByTechnician(String techId, String unit, String statusFilter, String keyword) {
        List<Ticket> list = new ArrayList<>();
        boolean hasFilter = (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter.trim()));
        boolean hasKeyword = (keyword != null && !keyword.trim().isEmpty());

        String sql = "SELECT t.*, u.FULL_NAME, tech.FULL_NAME AS TECH_NAME "
                   + "FROM TICKETS t "
                   + "JOIN USERS u ON t.STUDENT_ID = u.USER_ID "
                   + "LEFT JOIN USERS tech ON TRIM(UPPER(t.ASSIGNED_TECH_ID)) = TRIM(UPPER(tech.USER_ID)) "
                   + "WHERE (TRIM(UPPER(t.ASSIGNED_TECH_ID)) = TRIM(UPPER(?)) "
                   + "OR ((t.ASSIGNED_TECH_ID IS NULL OR TRIM(t.ASSIGNED_TECH_ID) = '') AND TRIM(UPPER(t.ASSIGNED_UNIT)) = TRIM(UPPER(?)))) "
                   + "AND (t.IS_DUPLICATE = FALSE OR t.IS_DUPLICATE IS NULL) ";

        if (hasFilter) {
            sql += "AND TRIM(UPPER(t.STATUS)) = TRIM(UPPER(?)) ";
        }
        if (hasKeyword) {
            sql += "AND (CAST(t.TICKET_ID AS CHAR(10)) LIKE ? OR UPPER(t.ROOM_NUMBER) LIKE ? OR UPPER(t.DESCRIPTION) LIKE ?) ";
        }
        sql += "ORDER BY CASE WHEN t.PRIORITY = 'HIGH' THEN 1 WHEN t.PRIORITY = 'MEDIUM' THEN 2 ELSE 3 END, t.CREATED_AT ASC";

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            int idx = 1;
            ps.setString(idx++, (techId != null) ? techId.trim() : "");
            ps.setString(idx++, (unit != null) ? unit.trim() : "");
            if (hasFilter) {
                ps.setString(idx++, statusFilter.trim());
            }
            if (hasKeyword) {
                String pattern = "%" + keyword.trim().toUpperCase().replace("#RV-", "") + "%";
                ps.setString(idx++, pattern);
                ps.setString(idx++, pattern);
                ps.setString(idx++, pattern);
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapResultSetToTicket(rs));
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // READ + SEARCH: Unit-level queue
    public List<Ticket> getTicketsByUnit(String unit, String statusFilter, String keyword) {
        List<Ticket> list = new ArrayList<>();
        boolean hasFilter = (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter.trim()));
        boolean hasKeyword = (keyword != null && !keyword.trim().isEmpty());

        String sql = "SELECT t.*, u.FULL_NAME, tech.FULL_NAME AS TECH_NAME "
                   + "FROM TICKETS t "
                   + "JOIN USERS u ON t.STUDENT_ID = u.USER_ID "
                   + "LEFT JOIN USERS tech ON TRIM(UPPER(t.ASSIGNED_TECH_ID)) = TRIM(UPPER(tech.USER_ID)) "
                   + "WHERE TRIM(UPPER(t.ASSIGNED_UNIT)) = TRIM(UPPER(?)) "
                   + "AND (t.IS_DUPLICATE = FALSE OR t.IS_DUPLICATE IS NULL) ";
        if (hasFilter) {
            sql += "AND TRIM(UPPER(t.STATUS)) = TRIM(UPPER(?)) ";
        }
        if (hasKeyword) {
            sql += "AND (CAST(t.TICKET_ID AS CHAR(10)) LIKE ? OR UPPER(t.ROOM_NUMBER) LIKE ? OR UPPER(t.DESCRIPTION) LIKE ?) ";
        }
        sql += "ORDER BY CASE WHEN t.PRIORITY = 'HIGH' THEN 1 WHEN t.PRIORITY = 'MEDIUM' THEN 2 ELSE 3 END, t.CREATED_AT ASC";

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            int idx = 1;
            ps.setString(idx++, (unit != null) ? unit.trim() : "");
            if (hasFilter) {
                ps.setString(idx++, statusFilter.trim());
            }
            if (hasKeyword) {
                String pattern = "%" + keyword.trim().toUpperCase().replace("#RV-", "") + "%";
                ps.setString(idx++, pattern);
                ps.setString(idx++, pattern);
                ps.setString(idx++, pattern);
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapResultSetToTicket(rs));
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // READ + SEARCH: Admin master ticket registry
    public List<Ticket> getAllTickets(String filterType, String keyword) {
        List<Ticket> list = new ArrayList<>();
        boolean hasKeyword = (keyword != null && !keyword.trim().isEmpty());

        String sql = "SELECT t.*, u.FULL_NAME, tech.FULL_NAME AS TECH_NAME "
                   + "FROM TICKETS t "
                   + "JOIN USERS u ON t.STUDENT_ID = u.USER_ID "
                   + "LEFT JOIN USERS tech ON TRIM(UPPER(t.ASSIGNED_TECH_ID)) = TRIM(UPPER(tech.USER_ID)) "
                   + "WHERE 1=1 ";

        if ("DUPLICATE".equalsIgnoreCase(filterType)) {
            sql += "AND t.IS_DUPLICATE = TRUE ";
        } else if ("HIGH".equalsIgnoreCase(filterType)) {
            sql += "AND t.PRIORITY = 'HIGH' ";
        } else if ("ACTIVE".equalsIgnoreCase(filterType)) {
            sql += "AND t.STATUS <> 'Resolved' ";
        }

        if (hasKeyword) {
            sql += "AND (CAST(t.TICKET_ID AS CHAR(10)) LIKE ? OR UPPER(t.ROOM_NUMBER) LIKE ? OR UPPER(t.STUDENT_ID) LIKE ? OR UPPER(t.DESCRIPTION) LIKE ?) ";
        }
        sql += "ORDER BY t.TICKET_ID DESC";

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (hasKeyword) {
                String pattern = "%" + keyword.trim().toUpperCase().replace("#RV-", "") + "%";
                ps.setString(1, pattern);
                ps.setString(2, pattern);
                ps.setString(3, pattern);
                ps.setString(4, pattern);
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapResultSetToTicket(rs));
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // READ: Single ticket details
    public Ticket getTicketById(int ticketId) {
        Ticket ticket = null;
        String sql = "SELECT t.*, u.FULL_NAME, tech.FULL_NAME AS TECH_NAME "
                   + "FROM TICKETS t "
                   + "JOIN USERS u ON t.STUDENT_ID = u.USER_ID "
                   + "LEFT JOIN USERS tech ON TRIM(UPPER(t.ASSIGNED_TECH_ID)) = TRIM(UPPER(tech.USER_ID)) "
                   + "WHERE t.TICKET_ID = ?";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, ticketId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                ticket = mapResultSetToTicket(rs);
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ticket;
    }

    // READ: Audit timeline logs for a ticket
    public List<TicketLog> getTicketLogs(int ticketId) {
        List<TicketLog> logs = new ArrayList<>();
        String sql = "SELECT * FROM TICKET_LOGS WHERE TICKET_ID = ? ORDER BY LOG_ID ASC";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, ticketId);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                TicketLog log = new TicketLog();
                log.setLogId(rs.getInt("LOG_ID"));
                log.setTicketId(rs.getInt("TICKET_ID"));
                log.setStatus(rs.getString("STATUS"));
                log.setActionNote(rs.getString("ACTION_NOTE"));
                log.setLoggedAt(rs.getTimestamp("LOGGED_AT"));
                logs.add(log);
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return logs;
    }

    // UPDATE: Technician updates ticket status and repair remarks
    public boolean updateTicketStatus(int ticketId, String status, String remarks) {
        String sql;
        if ("Resolved".equalsIgnoreCase(status)) {
            sql = "UPDATE TICKETS SET STATUS = ?, TECH_REMARKS = ?, RESOLVED_AT = CURRENT_TIMESTAMP WHERE TICKET_ID = ?";
        } else {
            sql = "UPDATE TICKETS SET STATUS = ?, TECH_REMARKS = ?, RESOLVED_AT = NULL WHERE TICKET_ID = ?";
        }

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setString(2, remarks);
            ps.setInt(3, ticketId);

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();

            if (rows > 0) {
                addTicketLog(ticketId, status, remarks);
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // UPDATE: Admin reassigns ticket directly to a specific technician
    public boolean reassignTicketToTechnician(int ticketId, String techId, String unit, String techName) {
        String sql = "UPDATE TICKETS SET ASSIGNED_TECH_ID = ?, ASSIGNED_UNIT = ?, TECH_REMARKS = ? WHERE TICKET_ID = ?";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, techId);
            ps.setString(2, unit);
            ps.setString(3, "Reassigned to " + techName + " (" + unit + ") by Admin");
            ps.setInt(4, ticketId);

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();

            if (rows > 0) {
                addTicketLog(ticketId, "Pending", "Admin reassigned ticket directly to " + techName + " (" + unit + ").");
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // UPDATE: Admin reassigns ticket to a different technical unit & auto-picks least-loaded staff
    public boolean reassignTicketUnit(int ticketId, String newUnit) {
        String[] assignedTech = findLeastLoadedTechnician(newUnit);
        String newTechId = null;
        String newTechName = newUnit;

        if (assignedTech != null) {
            newTechId = assignedTech[0];
            newTechName = assignedTech[1];
        }

        String sql = "UPDATE TICKETS SET ASSIGNED_UNIT = ?, ASSIGNED_TECH_ID = ?, TECH_REMARKS = ? WHERE TICKET_ID = ?";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, newUnit);
            if (newTechId != null) {
                ps.setString(2, newTechId);
            } else {
                ps.setNull(2, Types.VARCHAR);
            }
            ps.setString(3, "Reassigned to " + newTechName + " (" + newUnit + ") by Admin");
            ps.setInt(4, ticketId);

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();

            if (rows > 0) {
                String logMsg = "Admin reassigned ticket to " + newUnit + ".";
                if (assignedTech != null) {
                    logMsg = "Admin reassigned ticket to " + newUnit + " (Auto-assigned to " + newTechName + ").";
                }
                addTicketLog(ticketId, "Pending", logMsg);
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // AUTO-INTEGRATION: Assign any unassigned tickets when a new technician is added
    public void autoAssignUnassignedTickets(String unit) {
        String sql = "SELECT TICKET_ID FROM TICKETS WHERE ASSIGNED_TECH_ID IS NULL "
                   + "AND TRIM(UPPER(ASSIGNED_UNIT)) = TRIM(UPPER(?)) AND STATUS <> 'Resolved'";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, unit);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                int ticketId = rs.getInt("TICKET_ID");
                String[] tech = findLeastLoadedTechnician(unit);
                if (tech != null) {
                    reassignTicketToTechnician(ticketId, tech[0], unit, tech[1]);
                }
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // UPDATE: Student submits rating or reopens ticket
    public boolean submitStudentFeedback(int ticketId, int rating, String comment, boolean reopen) {
        String sql;
        if (reopen) {
            sql = "UPDATE TICKETS SET STATUS = 'In Progress', RATING = ?, STUDENT_COMMENT = ?, RESOLVED_AT = NULL WHERE TICKET_ID = ?";
        } else {
            sql = "UPDATE TICKETS SET RATING = ?, STUDENT_COMMENT = ? WHERE TICKET_ID = ?";
        }

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, rating);
            ps.setString(2, comment);
            ps.setInt(3, ticketId);

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();

            if (rows > 0) {
                if (reopen) {
                    addTicketLog(ticketId, "In Progress", "Resident reopened ticket: " + comment);
                } else {
                    addTicketLog(ticketId, "Resolved", "Resident verified repair (" + rating + "/5 stars).");
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // ANALYTICS: Calculate actual average resolution hours by unit
    public double getAverageResolutionHours(String unitFilter) {
        double avgHours = 0.0;
        boolean hasUnit = (unitFilter != null && !unitFilter.isEmpty());
        String sql = "SELECT AVG(CAST({fn TIMESTAMPDIFF(SQL_TSI_MINUTE, CREATED_AT, RESOLVED_AT)} AS DOUBLE) / 60.0) AS AVG_HRS "
                   + "FROM TICKETS WHERE STATUS = 'Resolved' AND RESOLVED_AT IS NOT NULL ";
        if (hasUnit) {
            sql += "AND ASSIGNED_UNIT = ? ";
        }

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (hasUnit) {
                ps.setString(1, unitFilter);
            }

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                avgHours = rs.getDouble("AVG_HRS");
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return Math.round(avgHours * 10.0) / 10.0;
    }

    // ANALYTICS: Calculate actual average resolution hours for a specific technician
    public double getAverageResolutionHoursByTech(String techId) {
        double avgHours = 0.0;
        String sql = "SELECT AVG(CAST({fn TIMESTAMPDIFF(SQL_TSI_MINUTE, CREATED_AT, RESOLVED_AT)} AS DOUBLE) / 60.0) AS AVG_HRS "
                   + "FROM TICKETS WHERE STATUS = 'Resolved' AND RESOLVED_AT IS NOT NULL AND TRIM(UPPER(ASSIGNED_TECH_ID)) = TRIM(UPPER(?))";

        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, techId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                avgHours = rs.getDouble("AVG_HRS");
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return Math.round(avgHours * 10.0) / 10.0;
    }

    // DELETE: Remove a duplicate ticket (Admin) or cancel a pending ticket (Student)
    public boolean deleteTicket(int ticketId) {
        String sql = "DELETE FROM TICKETS WHERE TICKET_ID = ?";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, ticketId);

            int rows = ps.executeUpdate();
            ps.close();
            conn.close();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private void addTicketLog(int ticketId, String status, String note) {
        String sql = "INSERT INTO TICKET_LOGS (TICKET_ID, STATUS, ACTION_NOTE) VALUES (?, ?, ?)";
        try {
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, ticketId);
            ps.setString(2, status);
            ps.setString(3, note);
            ps.executeUpdate();
            ps.close();
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private Ticket mapResultSetToTicket(ResultSet rs) throws SQLException {
        Ticket t = new Ticket();
        t.setTicketId(rs.getInt("TICKET_ID"));
        t.setStudentId(rs.getString("STUDENT_ID"));
        t.setStudentName(rs.getString("FULL_NAME"));
        t.setResidentialBlock(rs.getString("RESIDENTIAL_BLOCK"));
        t.setRoomNumber(rs.getString("ROOM_NUMBER"));
        t.setCategory(rs.getString("CATEGORY"));
        t.setDescription(rs.getString("DESCRIPTION"));
        t.setPhotoName(rs.getString("PHOTO_NAME"));
        t.setPriority(rs.getString("PRIORITY"));
        t.setAssignedUnit(rs.getString("ASSIGNED_UNIT"));
        t.setAssignedTechId(rs.getString("ASSIGNED_TECH_ID"));
        t.setAssignedTechName(rs.getString("TECH_NAME"));
        t.setStatus(rs.getString("STATUS"));
        t.setTechRemarks(rs.getString("TECH_REMARKS"));
        t.setDuplicate(rs.getBoolean("IS_DUPLICATE"));
        t.setDuplicateOf(rs.getInt("DUPLICATE_OF"));
        t.setRating(rs.getInt("RATING"));
        t.setStudentComment(rs.getString("STUDENT_COMMENT"));
        t.setCreatedAt(rs.getTimestamp("CREATED_AT"));
        t.setResolvedAt(rs.getTimestamp("RESOLVED_AT"));
        return t;
    }
}