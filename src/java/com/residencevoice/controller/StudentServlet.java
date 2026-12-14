package com.residencevoice.controller;

import com.residencevoice.dao.NoticeDAO;
import com.residencevoice.dao.TicketDAO;
import com.residencevoice.dao.UserDAO;
import com.residencevoice.model.Notice;
import com.residencevoice.model.Ticket;
import com.residencevoice.model.TicketLog;
import com.residencevoice.model.User;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

/**
 * Controller Servlet for all Student Portal operations (CRUD).
 */
@WebServlet(name = "StudentServlet", urlPatterns = {"/StudentServlet"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,    // 1 MB
    maxFileSize = 1024 * 1024 * 5,      // 5 MB
    maxRequestSize = 1024 * 1024 * 10   // 10 MB
)
public class StudentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = null;
        if (session != null) {
            currentUser = (User) session.getAttribute("currentUser");
        }

        if (currentUser == null || !"STUDENT".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "dashboard";
        }

        TicketDAO ticketDAO = new TicketDAO();
        NoticeDAO noticeDAO = new NoticeDAO();

        if ("dashboard".equals(action)) {
            String statusFilter = request.getParameter("status");
            if (statusFilter == null) {
                statusFilter = "ALL";
            }

            List<Ticket> allMyTickets = ticketDAO.getTicketsByStudent(currentUser.getUserId(), "ALL");
            List<Ticket> filteredTickets = ticketDAO.getTicketsByStudent(currentUser.getUserId(), statusFilter);
            Notice latestNotice = noticeDAO.getLatestNoticeForBlock(currentUser.getResidentialBlock());

            request.setAttribute("allMyTickets", allMyTickets);
            request.setAttribute("ticketList", filteredTickets);
            request.setAttribute("selectedStatus", statusFilter);
            request.setAttribute("latestNotice", latestNotice);
            request.getRequestDispatcher("student/student-dashboard.jsp").forward(request, response);

        } else if ("createForm".equals(action)) {
            Ticket activeRoomTicket = ticketDAO.getActiveRoomTicket(
                    currentUser.getResidentialBlock(), currentUser.getRoomNumber());
            request.setAttribute("activeRoomTicket", activeRoomTicket);
            request.getRequestDispatcher("student/student-create.jsp").forward(request, response);

        } else if ("profile".equals(action)) {
            List<Ticket> allMyTickets = ticketDAO.getTicketsByStudent(currentUser.getUserId(), "ALL");
            request.setAttribute("totalTickets", allMyTickets.size());
            request.getRequestDispatcher("student/student-profile.jsp").forward(request, response);

        } else if ("details".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("id"));
            Ticket ticket = ticketDAO.getTicketById(ticketId);
            List<TicketLog> logs = ticketDAO.getTicketLogs(ticketId);

            request.setAttribute("ticket", ticket);
            request.setAttribute("logs", logs);
            request.getRequestDispatcher("ticket-details.jsp").forward(request, response);

        } else if ("cancelTicket".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("id"));
            Ticket t = ticketDAO.getTicketById(ticketId);
            if (t != null && t.getStudentId().equals(currentUser.getUserId()) && "Pending".equalsIgnoreCase(t.getStatus())) {
                ticketDAO.deleteTicket(ticketId);
            }
            response.sendRedirect(request.getContextPath() + "/StudentServlet?action=dashboard&msg=cancelled");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = null;
        if (session != null) {
            currentUser = (User) session.getAttribute("currentUser");
        }

        if (currentUser == null || !"STUDENT".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        TicketDAO ticketDAO = new TicketDAO();
        UserDAO userDAO = new UserDAO();

        // Action 1: Submit New Maintenance Ticket
        if ("submitTicket".equals(action)) {
            Ticket ticket = new Ticket();
            ticket.setStudentId(currentUser.getUserId());
            ticket.setResidentialBlock(request.getParameter("ticketBlock"));
            ticket.setRoomNumber(request.getParameter("ticketRoom").trim());
            ticket.setCategory(request.getParameter("ticketCategory"));
            ticket.setDescription(request.getParameter("ticketDesc").trim());

            // Save uploaded photo into permanent folder in user home directory
            String fileName = "";
            try {
                Part filePart = request.getPart("ticketPhoto");
                if (filePart != null && filePart.getSize() > 0) {
                    String submittedName = new File(filePart.getSubmittedFileName()).getName();
                    if (!submittedName.isEmpty()) {
                        fileName = System.currentTimeMillis() + "_" + submittedName;
                        String uploadPath = System.getProperty("user.home") + File.separator + "ResidenceVoice_Uploads";

                        File uploadDir = new File(uploadPath);
                        if (!uploadDir.exists()) {
                            uploadDir.mkdirs();
                        }

                        File targetFile = new File(uploadDir, fileName);
                        InputStream in = filePart.getInputStream();
                        FileOutputStream out = new FileOutputStream(targetFile);

                        byte[] buffer = new byte[4096];
                        int bytesRead;
                        while ((bytesRead = in.read(buffer)) != -1) {
                            out.write(buffer, 0, bytesRead);
                        }

                        in.close();
                        out.close();
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
                fileName = "";
            }
            ticket.setPhotoName(fileName);

            ticketDAO.createTicket(ticket);
            response.sendRedirect(request.getContextPath() + "/StudentServlet?action=dashboard&msg=submitted");

        // Action 2: Update Student Profile & Room Placement
        } else if ("updateProfile".equals(action)) {
            String phone = request.getParameter("stuPhone").trim();
            String block = request.getParameter("updateBlock");
            String room = request.getParameter("updateRoom").trim();
            String newPass = request.getParameter("newPass");
            String confirmPass = request.getParameter("confirmPass");

            if (newPass != null && !newPass.isEmpty() && !newPass.equals(confirmPass)) {
                request.setAttribute("errorMsg", "New password and confirmation password do not match.");
                List<Ticket> allMyTickets = ticketDAO.getTicketsByStudent(currentUser.getUserId(), "ALL");
                request.setAttribute("totalTickets", allMyTickets.size());
                request.getRequestDispatcher("student/student-profile.jsp").forward(request, response);
                return;
            }

            currentUser.setPhone(phone);
            currentUser.setResidentialBlock(block);
            currentUser.setRoomNumber(room);

            userDAO.updateStudentProfile(currentUser, newPass);
            session.setAttribute("currentUser", currentUser);
            response.sendRedirect(request.getContextPath() + "/StudentServlet?action=profile&msg=updated");

        // Action 3: Submit Service Rating or Reopen Ticket
        } else if ("submitFeedback".equals(action)) {
            int ticketId = Integer.parseInt(request.getParameter("ticketId"));
            int rating = Integer.parseInt(request.getParameter("serviceRating"));
            String comment = request.getParameter("studentComment").trim();
            boolean reopen = (rating == 0);

            ticketDAO.submitStudentFeedback(ticketId, rating, comment, reopen);
            response.sendRedirect(request.getContextPath() + "/StudentServlet?action=details&id=" + ticketId + "&msg=rated");
        }
    }
}