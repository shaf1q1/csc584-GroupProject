<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.residencevoice.model.User"%>
<%@page import="com.residencevoice.model.Ticket"%>
<%@page import="com.residencevoice.model.Notice"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"STUDENT".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect("../index.jsp");
        return;
    }

    List<Ticket> allMyTickets = (List<Ticket>) request.getAttribute("allMyTickets");
    List<Ticket> ticketList = (List<Ticket>) request.getAttribute("ticketList");
    String selectedStatus = (String) request.getAttribute("selectedStatus");
    Notice latestNotice = (Notice) request.getAttribute("latestNotice");

    int totalCount = (allMyTickets != null) ? allMyTickets.size() : 0;
    int pendingCount = 0;
    int progressCount = 0;
    int resolvedCount = 0;

    if (allMyTickets != null) {
        for (Ticket t : allMyTickets) {
            if ("Pending".equalsIgnoreCase(t.getStatus())) pendingCount++;
            else if ("In Progress".equalsIgnoreCase(t.getStatus())) progressCount++;
            else if ("Resolved".equalsIgnoreCase(t.getStatus())) resolvedCount++;
        }
    }
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Tickets | Residence Voice</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<div class="app-layout">
    <!-- Left Sidebar -->
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">
                <div class="title">Residence<span>Voice</span></div>
                <div class="subtitle">E-Aduan Kolej System</div>
            </div>

            <div class="user-profile-box">
                <span class="user-role-tag">Student Resident</span>
                <div class="user-profile-name"><%= currentUser.getFullName() %></div>
                <div class="user-profile-meta"><%= currentUser.getUserId() %> | Room <%= currentUser.getRoomNumber() %></div>
            </div>

            <div class="sidebar-section-label">Student Menu</div>
            <ul class="sidebar-menu">
                <li><a href="${pageContext.request.contextPath}/StudentServlet?action=dashboard" class="active">My Maintenance Tickets</a></li>
                <li><a href="${pageContext.request.contextPath}/StudentServlet?action=createForm">Submit New Complaint</a></li>
                <li><a href="${pageContext.request.contextPath}/StudentServlet?action=profile">My Room &amp; Profile</a></li>
            </ul>
        </div>

        <div class="sidebar-footer">
            <div class="footer-actions">
                <a href="${pageContext.request.contextPath}/LogoutServlet">Sign Out</a>
            </div>
        </div>
    </aside>

    <!-- Main Workspace -->
    <div class="main-area">
        <div class="topbar">
            <div>
                <div class="breadcrumb">Student Portal / My Maintenance Tickets</div>
                <h1>My Maintenance Tickets</h1>
            </div>
            <div class="topbar-actions">
                <span class="period-pill"><%= currentUser.getResidentialBlock() %> (Room <%= currentUser.getRoomNumber() %>)</span>
                <a href="${pageContext.request.contextPath}/StudentServlet?action=createForm" class="btn btn-primary">+ Submit New Complaint</a>
            </div>
        </div>

        <div class="content-body">
            <% if ("submitted".equals(request.getParameter("msg"))) { %>
                <div style="background:#dcfce7; color:#166534; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Maintenance ticket submitted successfully and routed to the respective technical unit!
                </div>
            <% } else if ("cancelled".equals(request.getParameter("msg"))) { %>
                <div style="background:#fef3c7; color:#92400e; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Pending ticket has been cancelled and removed.
                </div>
            <% } %>

            <!-- KPI Summary Row -->
            <div class="kpi-row">
                <div class="kpi-card">
                    <div class="kpi-header">
                        <span class="kpi-title">Total Submitted</span>
                        <span class="kpi-dot blue"></span>
                    </div>
                    <div class="kpi-value"><%= totalCount %></div>
                    <div class="kpi-sub">Session 2026/2027 records</div>
                </div>

                <div class="kpi-card">
                    <div class="kpi-header">
                        <span class="kpi-title">Pending Review</span>
                        <span class="kpi-dot blue"></span>
                    </div>
                    <div class="kpi-value"><%= pendingCount %></div>
                    <div class="kpi-sub">Awaiting technician visit</div>
                </div>

                <div class="kpi-card amber">
                    <div class="kpi-header">
                        <span class="kpi-title">In Progress</span>
                        <span class="kpi-dot amber"></span>
                    </div>
                    <div class="kpi-value"><%= progressCount %></div>
                    <div class="kpi-sub">Repair currently underway</div>
                </div>

                <div class="kpi-card green">
                    <div class="kpi-header">
                        <span class="kpi-title">Resolved</span>
                        <span class="kpi-dot green"></span>
                    </div>
                    <div class="kpi-value"><%= resolvedCount %></div>
                    <div class="kpi-sub positive">Completed &amp; verified</div>
                </div>
            </div>

            <!-- Scheduled Maintenance Notice (Dynamic from Admin) -->
            <% if (latestNotice != null) { %>
            <div class="panel" style="border-left: 4px solid #ed6c02; padding: 14px 20px;">
                <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap;">
                    <div>
                        <span class="badge prio-med" style="margin-right: 8px;">College Notice</span>
                        <strong><%= latestNotice.getTargetBlock() %></strong>
                        <p class="panel-sub" style="margin-top: 4px;">
                            <%= latestNotice.getNoticeTitle() %>
                        </p>
                    </div>
                    <span class="period-pill" style="margin-right: 0;">Posted by Admin</span>
                </div>
            </div>
            <% } %>

            <!-- Dynamic Tickets Table -->
            <div class="panel" style="margin-bottom: 0;">
                <div class="panel-header">
                    <div>
                        <h2>Complaint History &amp; Repair Status</h2>
                        <p class="panel-sub">Click on any ticket ID or action button to view repair progress and leave service feedback</p>
                    </div>
                    <form action="${pageContext.request.contextPath}/StudentServlet" method="get" class="filter-bar">
                        <input type="hidden" name="action" value="dashboard">
                        <label for="stuStatusFilter">Filter Status:</label>
                        <select id="stuStatusFilter" name="status" onchange="this.form.submit()" style="margin-right: 0;">
                            <option value="ALL" <%= "ALL".equals(selectedStatus) ? "selected" : "" %>>All Tickets (<%= totalCount %>)</option>
                            <option value="Pending" <%= "Pending".equals(selectedStatus) ? "selected" : "" %>>Pending (<%= pendingCount %>)</option>
                            <option value="In Progress" <%= "In Progress".equals(selectedStatus) ? "selected" : "" %>>In Progress (<%= progressCount %>)</option>
                            <option value="Resolved" <%= "Resolved".equals(selectedStatus) ? "selected" : "" %>>Resolved (<%= resolvedCount %>)</option>
                        </select>
                    </form>
                </div>

                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ticket ID</th>
                                <th>Date</th>
                                <th>Category &amp; Issue Description</th>
                                <th>Priority</th>
                                <th>Routed Unit</th>
                                <th>Status</th>
                                <th>Technician Remarks</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (ticketList == null || ticketList.isEmpty()) { %>
                            <tr>
                                <td colspan="8" style="text-align: center; padding: 28px; color: #64748b;">
                                    No maintenance tickets found. Click <strong>+ Submit New Complaint</strong> to report an issue.
                                </td>
                            </tr>
                        <% } else {
                            for (Ticket t : ticketList) {
                                String prioClass = "prio-med";
                                if ("HIGH".equalsIgnoreCase(t.getPriority())) prioClass = "prio-high";
                                else if ("LOW".equalsIgnoreCase(t.getPriority())) prioClass = "prio-low";

                                String statClass = "stat-pending";
                                if ("In Progress".equalsIgnoreCase(t.getStatus())) statClass = "stat-progress";
                                else if ("Resolved".equalsIgnoreCase(t.getStatus())) statClass = "stat-resolved";
                        %>
                            <tr>
                                <td class="nowrap">
                                    <a href="${pageContext.request.contextPath}/StudentServlet?action=details&id=<%= t.getTicketId() %>" style="color: #003366; text-decoration: none;">
                                        <strong>#RV-<%= t.getTicketId() %></strong>
                                    </a>
                                </td>
                                <td class="nowrap"><%= sdf.format(t.getCreatedAt()) %></td>
                                <td><strong><%= t.getCategory() %></strong> &mdash; <%= t.getDescription() %></td>
                                <td class="nowrap"><span class="badge <%= prioClass %>"><%= t.getPriority() %></span></td>
                                <td class="nowrap"><%= t.getAssignedUnit() %></td>
                                <td class="nowrap"><span class="badge <%= statClass %>"><%= t.getStatus() %></span></td>
                                <td><%= t.getTechRemarks() %></td>
                                <td class="nowrap">
                                    <a href="${pageContext.request.contextPath}/StudentServlet?action=details&id=<%= t.getTicketId() %>" class="btn btn-secondary btn-sm">
                                        <%= "Resolved".equalsIgnoreCase(t.getStatus()) ? "Rate / View" : "Track" %>
                                    </a>
                                    <% if ("Pending".equalsIgnoreCase(t.getStatus())) { %>
                                        <a href="${pageContext.request.contextPath}/StudentServlet?action=cancelTicket&id=<%= t.getTicketId() %>"
                                           onclick="return confirm('Cancel and delete this pending complaint?');"
                                           class="btn btn-danger btn-sm">Cancel</a>
                                    <% } %>
                                </td>
                            </tr>
                        <%  }
                           } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

</body>
</html>