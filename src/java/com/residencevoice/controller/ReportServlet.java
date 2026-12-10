package com.residencevoice.controller;

import com.residencevoice.dao.TicketDAO;
import com.residencevoice.model.Ticket;
import com.residencevoice.model.User;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Controller Servlet to export maintenance records as a downloadable CSV (Excel) report.
 */
@WebServlet(name = "ReportServlet", urlPatterns = {"/ReportServlet"})
public class ReportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        TicketDAO ticketDAO = new TicketDAO();
        List<Ticket> tickets = ticketDAO.getAllTickets("ALL", null);
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

        // Configure HTTP headers for CSV file download
        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=\"ResidenceVoice_Maintenance_Report.csv\"");

        PrintWriter out = response.getWriter();
        // CSV Column Headers
        out.println("Ticket ID,Student Matric,Student Name,Residential Block,Room,Category,Priority,Assigned Unit,Status,Duplicate,Rating,Submitted Date,Resolved Date");

        for (Ticket t : tickets) {
            String submitted = (t.getCreatedAt() != null) ? sdf.format(t.getCreatedAt()) : "";
            String resolved = (t.getResolvedAt() != null) ? sdf.format(t.getResolvedAt()) : "Pending";
            String safeName = t.getStudentName().replace(",", " ");

            out.println(
                "RV-" + t.getTicketId() + "," +
                t.getStudentId() + "," +
                safeName + "," +
                t.getResidentialBlock() + "," +
                t.getRoomNumber() + "," +
                t.getCategory() + "," +
                t.getPriority() + "," +
                t.getAssignedUnit() + "," +
                t.getStatus() + "," +
                (t.isDuplicate() ? "Yes" : "No") + "," +
                (t.getRating() > 0 ? t.getRating() + "/5" : "N/A") + "," +
                submitted + "," +
                resolved
            );
        }
        out.flush();
    }
}