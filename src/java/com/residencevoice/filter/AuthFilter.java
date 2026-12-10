package com.residencevoice.filter;

import com.residencevoice.model.User;
import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Centralized Security Filter for Role-Based Access Control (RBAC).
 * Intercepts requests to protected portals and verifies user session & role.
 */
@WebFilter(urlPatterns = {
    "/student/*", "/technician/*", "/admin/*",
    "/StudentServlet", "/TechnicianServlet", "/AdminServlet", "/ReportServlet"
})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Initialization logic if required
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        HttpSession session = request.getSession(false);

        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String contextPath = request.getContextPath();
        String uri = request.getRequestURI();

        // 1. Redirect to login page if user is not authenticated
        if (currentUser == null) {
            response.sendRedirect(contextPath + "/index.jsp?error=unauthorized");
            return;
        }

        // 2. Enforce role-based access rules
        String role = currentUser.getRole();
        if ((uri.contains("/admin/") || uri.contains("AdminServlet") || uri.contains("ReportServlet"))
                && !"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/index.jsp?error=forbidden");
            return;
        }

        if ((uri.contains("/technician/") || uri.contains("TechnicianServlet"))
                && !"TECHNICIAN".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/index.jsp?error=forbidden");
            return;
        }

        if ((uri.contains("/student/") || uri.contains("StudentServlet"))
                && !"STUDENT".equalsIgnoreCase(role)) {
            response.sendRedirect(contextPath + "/index.jsp?error=forbidden");
            return;
        }

        // 3. Proceed to requested resource
        chain.doFilter(req, res);
    }

    @Override
    public void destroy() {
        // Cleanup logic if required
    }
}