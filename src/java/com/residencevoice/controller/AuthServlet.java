package com.residencevoice.controller;

import com.residencevoice.dao.UserDAO;
import com.residencevoice.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Controller Servlet for handling user authentication (Sign In) and Student Registration.
 */
@WebServlet(name = "AuthServlet", urlPatterns = {"/AuthServlet"})
public class AuthServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        UserDAO userDAO = new UserDAO();

        // Action 1: Student Registration
        if ("register".equals(action)) {
            User newUser = new User();
            newUser.setUserId(request.getParameter("regMatric").trim());
            newUser.setFullName(request.getParameter("regName").trim());
            newUser.setPhone(request.getParameter("regPhone").trim());
            newUser.setResidentialBlock(request.getParameter("regBlock"));
            newUser.setRoomNumber(request.getParameter("regRoom").trim());
            newUser.setPassword(request.getParameter("regPass"));

            boolean isRegistered = userDAO.registerStudent(newUser);
            if (isRegistered) {
                response.sendRedirect("index.jsp?registered=true");
            } else {
                request.setAttribute("errorMsg", "Registration failed. Matric Number may already exist.");
                request.getRequestDispatcher("register.jsp").forward(request, response);
            }

        // Action 2: User Login
        } else if ("login".equals(action)) {
            String userId = request.getParameter("loginId").trim();
            String password = request.getParameter("loginPass");

            User user = userDAO.authenticate(userId, password);
            if (user != null) {
                // Store authenticated user in HttpSession
                HttpSession session = request.getSession();
                session.setAttribute("currentUser", user);

                // Redirect to respective role controller
                if ("ADMIN".equalsIgnoreCase(user.getRole())) {
                    response.sendRedirect("AdminServlet?action=dashboard");
                } else if ("TECHNICIAN".equalsIgnoreCase(user.getRole())) {
                    response.sendRedirect("TechnicianServlet?action=dashboard");
                } else {
                    response.sendRedirect("StudentServlet?action=dashboard");
                }
            } else {
                request.setAttribute("errorMsg", "Invalid Matric Number / Staff ID or password.");
                request.getRequestDispatcher("index.jsp").forward(request, response);
            }
        }
    }
}