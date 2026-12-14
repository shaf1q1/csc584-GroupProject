<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.residencevoice.model.User"%>
<%@page import="com.residencevoice.model.Ticket"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    List<Ticket> allTickets = (List<Ticket>) request.getAttribute("allTickets");
    List<Ticket> ticketList = (List<Ticket>) request.getAttribute("ticketList");
    String selectedFilter = (String) request.getAttribute("selectedFilter");
    String keyword = (String) request.getAttribute("keyword");

    int totalCount = 0;
    if (allTickets != null) {
        totalCount = allTickets.size();
    }

    int validActiveCount = 0;
    int overdueCount = 0;
    int duplicateCount = 0;

    if (allTickets != null) {
        for (Ticket t : allTickets) {
            if (t.isDuplicate()) {
                duplicateCount++;
            } else if (!"Resolved".equalsIgnoreCase(t.getStatus())) {
                validActiveCount++;
                if (t.isOverdue()) {
                    overdueCount++;
                }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ticket &amp; Duplicate Control | Residence Voice</title>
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
                <span class="user-role-tag">College Admin</span>
                <div class="user-profile-name"><%= currentUser.getFullName() %></div>
                <div class="user-profile-meta"><%= currentUser.getUserId() %> | Hostel Management</div>
            </div>

            <div class="sidebar-section-label">Admin Menu</div>
            <ul class="sidebar-menu">
                <li><a href="${pageContext.request.contextPath}/AdminServlet?action=dashboard">Maintenance Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/AdminServlet?action=tickets" class="active">Ticket &amp; Duplicate Control</a></li>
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
                <div class="breadcrumb">Admin Portal / Ticket &amp; Duplicate Control</div>
                <h1>Master Ticket Registry &amp; Duplicate Moderation</h1>
            </div>
            <div class="topbar-actions">
                <span class="period-pill"><%= duplicateCount %> Flagged Duplicates</span>
                <a href="${pageContext.request.contextPath}/AdminServlet?action=dashboard" class="btn btn-secondary">&larr; Back to Analytics</a>
            </div>
        </div>

        <div class="content-body">
            <% String msg = request.getParameter("msg");
               if ("deleted".equals(msg)) { %>
                <div style="background:#dcfce7; color:#166534; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Duplicate ticket removed from the database registry.
                </div>
            <% } else if ("reassigned".equals(msg)) { %>
                <div style="background:#dbeafe; color:#1e40af; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Ticket reassigned to the updated technical unit and technician!
                </div>
            <% } %>

            <!-- KPI Summary Row -->
            <div class="kpi-row">
                <div class="kpi-card">
                    <div class="kpi-header">
                        <span class="kpi-title">Total Registry Tickets</span>
                        <span class="kpi-dot blue"></span>
                    </div>
                    <div class="kpi-value"><%= totalCount %></div>
                    <div class="kpi-sub">All residential blocks</div>
                </div>

                <div class="kpi-card">
                    <div class="kpi-header">
                        <span class="kpi-title">Valid Active Queue</span>
                        <span class="kpi-dot blue"></span>
                    </div>
                    <div class="kpi-value"><%= validActiveCount %></div>
                    <div class="kpi-sub">Non-duplicate open tickets</div>
                </div>

                <div class="kpi-card amber">
                    <div class="kpi-header">
                        <span class="kpi-title">SLA Overdue (&gt;24h)</span>
                        <span class="kpi-dot amber"></span>
                    </div>
                    <div class="kpi-value"><%= overdueCount %></div>
                    <div class="kpi-sub">Requires technician follow-up</div>
                </div>

                <div class="kpi-card red">
                    <div class="kpi-header">
                        <span class="kpi-title">Flagged Duplicates</span>
                        <span class="kpi-dot red"></span>
                    </div>
                    <div class="kpi-value"><%= duplicateCount %></div>
                    <div class="kpi-sub alert"><a href="#ticketRegistry">Pending duplicate removal</a></div>
                </div>
            </div>

            <!-- Master Ticket Registry Table -->
            <div class="panel" id="ticketRegistry" style="margin-bottom: 0;">
                <div class="panel-header">
                    <div>
                        <h2>All Hostel Maintenance Reports</h2>
                        <p class="panel-sub">Reassign technical units, search records, or delete duplicate submissions</p>
                    </div>
                    <form action="${pageContext.request.contextPath}/AdminServlet" method="get" class="filter-bar">
                        <input type="hidden" name="action" value="tickets">
                        <input type="text" name="keyword" value="<%= keyword %>" placeholder="Search ID, room, matric..." style="padding: 6px 10px; border: 1px solid #cbd5e1; border-radius: 5px; font-size: 13px; margin-right: 6px;">
                        <select id="adminTicketFilter" name="filter" onchange="this.form.submit()" style="margin-right: 6px;">
                            <option value="ALL" <%= "ALL".equals(selectedFilter) ? "selected" : "" %>>All System Tickets (<%= totalCount %>)</option>
                            <option value="DUPLICATE" <%= "DUPLICATE".equals(selectedFilter) ? "selected" : "" %>>Flagged Duplicates Only (<%= duplicateCount %>)</option>
                            <option value="HIGH" <%= "HIGH".equals(selectedFilter) ? "selected" : "" %>>High Priority Only</option>
                            <option value="ACTIVE" <%= "ACTIVE".equals(selectedFilter) ? "selected" : "" %>>Active Unresolved Only</option>
                        </select>
                        <button type="submit" class="btn btn-secondary btn-sm">Search</button>
                    </form>
                </div>

                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ticket ID</th>
                                <th>Location &amp; Student</th>
                                <th>Issue Description</th>
                                <th>Priority &amp; SLA</th>
                                <th>Status / Flag</th>
                                <th>Unit Reassignment / Action</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (ticketList == null || ticketList.isEmpty()) { %>
                            <tr>
                                <td colspan="6" style="text-align: center; padding: 28px; color: #64748b;">
                                    No maintenance tickets found matching your filter.
                                </td>
                            </tr>
                        <% } else {
                            for (Ticket t : ticketList) {
                                String prioClass = "prio-med";
                                if ("HIGH".equalsIgnoreCase(t.getPriority())) {
                                    prioClass = "prio-high";
                                } else if ("LOW".equalsIgnoreCase(t.getPriority())) {
                                    prioClass = "prio-low";
                                }

                                String statClass = "stat-pending";
                                if ("In Progress".equalsIgnoreCase(t.getStatus())) {
                                    statClass = "stat-progress";
                                } else if ("Resolved".equalsIgnoreCase(t.getStatus())) {
                                    statClass = "stat-resolved";
                                }

                                String techDisplayName = "Unassigned";
                                if (t.getAssignedTechName() != null && !t.getAssignedTechName().isEmpty()) {
                                    techDisplayName = t.getAssignedTechName();
                                }

                                String rowBg = "";
                                if (t.isDuplicate()) {
                                    rowBg = "background-color: #fff5f5;";
                                }
                        %>
                            <tr style="<%= rowBg %>">
                                <td class="nowrap">
                                    <a href="${pageContext.request.contextPath}/AdminServlet?action=details&id=<%= t.getTicketId() %>" style="color: #003366; text-decoration: none;">
                                        <strong>#RV-<%= t.getTicketId() %></strong>
                                    </a><br>
                                    <small style="color: #64748b;"><%= t.getCategory() %></small>
                                </td>
                                <td class="nowrap">
                                    <%= t.getResidentialBlock() %> (Rm <%= t.getRoomNumber() %>)<br>
                                    <small style="color: #64748b;">Matric: <%= t.getStudentId() %></small>
                                </td>
                                <td><%= t.getDescription() %></td>
                                <td class="nowrap">
                                    <span class="badge <%= prioClass %>"><%= t.getPriority() %></span>
                                    <% if (t.isOverdue()) { %>
                                        <span class="badge stat-dup" style="margin-left: 4px;">SLA Overdue (&gt;24h)</span>
                                    <% } %>
                                </td>
                                <td class="nowrap">
                                    <% if (t.isDuplicate()) { %>
                                        <span class="badge stat-dup">Duplicate of #RV-<%= t.getDuplicateOf() %></span>
                                    <% } else { %>
                                        <span class="badge <%= statClass %>"><%= t.getStatus() %></span>
                                        <div style="font-size: 11px; color: #64748b; margin-top: 4px;">
                                            Tech: <strong><%= techDisplayName %></strong>
                                        </div>
                                    <% } %>
                                </td>
                                <td class="nowrap">
                                    <% if (t.isDuplicate()) { %>
                                        <a href="${pageContext.request.contextPath}/AdminServlet?action=deleteDuplicate&id=<%= t.getTicketId() %>"
                                           onclick="return confirm('Delete duplicate ticket #RV-<%= t.getTicketId() %>?');"
                                           class="btn btn-danger btn-sm">Delete Duplicate</a>
                                    <% } else if (!"Resolved".equalsIgnoreCase(t.getStatus())) { %>
                                        <form action="${pageContext.request.contextPath}/AdminServlet" method="post" class="tech-update-row">
                                            <input type="hidden" name="action" value="reassignUnit">
                                            <input type="hidden" name="ticketId" value="<%= t.getTicketId() %>">
                                            <select name="newUnit">
                                                <option value="Electrical Unit" <%= "Electrical Unit".equalsIgnoreCase(t.getAssignedUnit()) ? "selected" : "" %>>Electrical Unit</option>
                                                <option value="Plumbing Unit" <%= "Plumbing Unit".equalsIgnoreCase(t.getAssignedUnit()) ? "selected" : "" %>>Plumbing Unit</option>
                                                <option value="Civil & Structure Unit" <%= "Civil & Structure Unit".equalsIgnoreCase(t.getAssignedUnit()) ? "selected" : "" %>>Civil &amp; Structure</option>
                                                <option value="Carpentry Unit" <%= "Carpentry Unit".equalsIgnoreCase(t.getAssignedUnit()) ? "selected" : "" %>>Carpentry Unit</option>
                                            </select>
                                            <button type="submit" class="btn btn-secondary btn-sm">Reassign</button>
                                        </form>
                                    <% } else { %>
                                        <small style="color: #2e7d32; font-weight: bold;">Completed</small>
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