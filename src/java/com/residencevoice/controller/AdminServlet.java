package com.residencevoice.controller;

import com.residencevoice.dao.NoticeDAO;
import com.residencevoice.dao.TicketDAO;
import com.residencevoice.dao.UserDAO;
import com.residencevoice.model.Notice;
import com.residencevoice.model.Ticket;
import com.residencevoice.model.TicketLog;
import com.residencevoice.model.User;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Controller Servlet for Admin Analytics, Ticket Moderation, and Technician Staff CRUD.
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/AdminServlet"})
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "dashboard";
        }

        TicketDAO ticketDAO = new TicketDAO();
        UserDAO userDAO = new UserDAO();
        NoticeDAO noticeDAO = new NoticeDAO();

        if ("dashboard".equals(action)) {
            List<Ticket> allTickets = ticketDAO.getAllTickets("ALL", null);
            List<User> technicians = userDAO.getAllTechnicians();
            Notice latestNotice = noticeDAO.getLatestNotice();
            double overallAvgHours = ticketDAO.getAverageResolutionHours(null);

            // Calculate real average resolution hours per technical unit
            Map<String, Double> unitAvgMap = new HashMap<>();
            for (User tech : technicians) {
                String unit = tech.getTechnicalUnit();
                if (!unitAvgMap.containsKey(unit)) {
                    unitAvgMap.put(unit, ticketDAO.getAverageResolutionHours(unit));
                }
            }

            request.setAttribute("allTickets", allTickets);
            request.setAttribute("technicians", technicians);
            request.setAttribute("latestNotice", latestNotice);
            request.setAttribute("overallAvgHours", overallAvgHours);
            request.setAttribute("unitAvgMap", unitAvgMap);
            request.getRequestDispatcher("admin/admin-dashboard.jsp").forward(request, response);

        } else if ("tickets".equals(action)) {
            String filter = request.getParameter("filter");
            String keyword = request.getParameter("keyword");
            List<Ticket> allTickets = ticketDAO.getAllTickets("ALL", null);
            List<Ticket> filteredTickets = ticketDAO.getAllTickets(filter, keyword);

            request.setAttribute("allTickets", allTickets);
            request.setAttribute("ticketList", filteredTickets);
            request.setAttribute("selectedFilter", (filter == null) ? "ALL" : filter);
            request.setAttribute("keyword", (keyword == null) ? "" : keyword);
            request.getRequestDispatcher("admin/admin-tickets.jsp").forward(request, response);

        } else if ("details".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("id"));
            Ticket ticket = ticketDAO.getTicketById(ticketId);
            List<TicketLog> logs = ticketDAO.getTicketLogs(ticketId);

            request.setAttribute("ticket", ticket);
            request.setAttribute("logs", logs);
            request.getRequestDispatcher("ticket-details.jsp").forward(request, response);

        } else if ("deleteDuplicate".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("id"));
            ticketDAO.deleteTicket(ticketId);
            response.sendRedirect(request.getContextPath() + "/AdminServlet?action=tickets&msg=deleted");

        } else if ("deleteTechnician".equals(action)) {
            String staffId = request.getParameter("id");
            userDAO.deleteTechnician(staffId);
            response.sendRedirect(request.getContextPath() + "/AdminServlet?action=dashboard&msg=staffDeleted");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("publishNotice".equals(action)) {
            String targetBlock = request.getParameter("noticeBlock");
            String noticeTitle = request.getParameter("noticeTitle").trim();
            NoticeDAO noticeDAO = new NoticeDAO();
            noticeDAO.publishNotice(targetBlock, noticeTitle);
            response.sendRedirect(request.getContextPath() + "/AdminServlet?action=dashboard&msg=noticePublished");

        } else if ("addTechnician".equals(action)) {
            User tech = new User();
            tech.setUserId(request.getParameter("staffId").trim());
            tech.setFullName(request.getParameter("staffName").trim());
            tech.setPhone(request.getParameter("staffPhone").trim());
            tech.setTechnicalUnit(request.getParameter("staffUnit"));
            tech.setPassword(request.getParameter("staffPass").trim());

            UserDAO userDAO = new UserDAO();
            boolean added = userDAO.addTechnician(tech);
            if (added) {
                response.sendRedirect(request.getContextPath() + "/AdminServlet?action=dashboard&msg=staffAdded");
            } else {
                response.sendRedirect(request.getContextPath() + "/AdminServlet?action=dashboard&msg=staffError");
            }

        } else if ("reassignUnit".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("ticketId"));
            String newUnit = request.getParameter("newUnit");
            TicketDAO ticketDAO = new TicketDAO();
            ticketDAO.reassignTicketUnit(ticketId, newUnit);
            response.sendRedirect(request.getContextPath() + "/AdminServlet?action=tickets&msg=reassigned");
        }
    }
}