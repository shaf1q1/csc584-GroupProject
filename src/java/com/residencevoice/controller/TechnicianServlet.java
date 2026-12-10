package com.residencevoice.controller;

import com.residencevoice.dao.TicketDAO;
import com.residencevoice.model.Ticket;
import com.residencevoice.model.TicketLog;
import com.residencevoice.model.User;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Controller Servlet for Technician Portal operations (Assigned Work Queue & Status Updates).
 */
@WebServlet(name = "TechnicianServlet", urlPatterns = {"/TechnicianServlet"})
public class TechnicianServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null || !"TECHNICIAN".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "dashboard";
        }

        TicketDAO ticketDAO = new TicketDAO();

        if ("dashboard".equals(action)) {
            String statusFilter = request.getParameter("status");
            String keyword = request.getParameter("keyword");

            String techId = currentUser.getUserId();
            String techUnit = currentUser.getTechnicalUnit();

            // Fetch all tickets assigned to this specific technician (for KPI summary cards)
            List<Ticket> allMyTickets = ticketDAO.getTicketsByTechnician(techId, techUnit, "ALL", null);
            // Fetch filtered/searched tickets for the work order table
            List<Ticket> filteredTickets = ticketDAO.getTicketsByTechnician(techId, techUnit, statusFilter, keyword);
            double avgResolutionHours = ticketDAO.getAverageResolutionHoursByTech(techId);

            int activeCount = 0;
            int highPriorityCount = 0;
            int inProgressCount = 0;
            int resolvedCount = 0;

            for (Ticket t : allMyTickets) {
                if ("Resolved".equalsIgnoreCase(t.getStatus())) {
                    resolvedCount++;
                } else {
                    activeCount++;
                    if ("HIGH".equalsIgnoreCase(t.getPriority())) {
                        highPriorityCount++;
                    }
                    if ("In Progress".equalsIgnoreCase(t.getStatus())) {
                        inProgressCount++;
                    }
                }
            }

            request.setAttribute("allUnitTickets", allMyTickets);
            request.setAttribute("ticketList", filteredTickets);
            request.setAttribute("selectedStatus", (statusFilter == null) ? "ALL" : statusFilter);
            request.setAttribute("keyword", (keyword == null) ? "" : keyword);
            request.setAttribute("searchKeyword", (keyword == null) ? "" : keyword);

            request.setAttribute("activeCount", activeCount);
            request.setAttribute("highPriorityCount", highPriorityCount);
            request.setAttribute("inProgressCount", inProgressCount);
            request.setAttribute("resolvedCount", resolvedCount);
            request.setAttribute("avgResolutionHours", avgResolutionHours);

            request.getRequestDispatcher("technician/technician-dashboard.jsp").forward(request, response);

        } else if ("details".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("id"));
            Ticket ticket = ticketDAO.getTicketById(ticketId);
            List<TicketLog> logs = ticketDAO.getTicketLogs(ticketId);

            request.setAttribute("ticket", ticket);
            request.setAttribute("logs", logs);
            request.getRequestDispatcher("ticket-details.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null || !"TECHNICIAN".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        TicketDAO ticketDAO = new TicketDAO();

        if ("updateStatus".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("ticketId"));

            String newStatus = request.getParameter("newStatus");
            if (newStatus == null) {
                newStatus = request.getParameter("status");
            }

            String remarks = request.getParameter("techRemarks");
            if (remarks == null) {
                remarks = request.getParameter("remarks");
            }

            String formattedRemarks = (remarks != null && !remarks.trim().isEmpty())
                    ? remarks.trim() + " (Updated by " + currentUser.getFullName() + ")"
                    : "Status updated to " + newStatus + " by " + currentUser.getFullName();

            ticketDAO.updateTicketStatus(ticketId, newStatus, formattedRemarks);

            String redirectTarget = request.getParameter("redirect");
            if ("details".equalsIgnoreCase(redirectTarget)) {
                response.sendRedirect(request.getContextPath() + "/TechnicianServlet?action=details&id=" + ticketId + "&msg=updated");
            } else {
                response.sendRedirect(request.getContextPath() + "/TechnicianServlet?action=dashboard&msg=updated");
            }
        }
    }
}