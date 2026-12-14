<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.residencevoice.model.User"%>
<%@page import="com.residencevoice.model.Ticket"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"TECHNICIAN".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    List<Ticket> allUnitTickets = (List<Ticket>) request.getAttribute("allUnitTickets");
    List<Ticket> ticketList = (List<Ticket>) request.getAttribute("ticketList");
    String selectedStatus = (String) request.getAttribute("selectedStatus");
    String keyword = (String) request.getAttribute("keyword");

    double unitAvgHours = 0.0;
    if (request.getAttribute("avgResolutionHours") != null) {
        unitAvgHours = (Double) request.getAttribute("avgResolutionHours");
    }

    int activeCount = 0;
    int highPrioCount = 0;
    int overdueCount = 0;
    int progressCount = 0;
    int resolvedCount = 0;

    if (allUnitTickets != null) {
        for (Ticket t : allUnitTickets) {
            if ("Resolved".equalsIgnoreCase(t.getStatus())) {
                resolvedCount++;
            } else {
                activeCount++;
                if ("HIGH".equalsIgnoreCase(t.getPriority())) {
                    highPrioCount++;
                }
                if ("In Progress".equalsIgnoreCase(t.getStatus())) {
                    progressCount++;
                }
                if (t.isOverdue()) {
                    overdueCount++;
                }
            }
        }
    }
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Technician Queue | Residence Voice</title>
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
                <span class="user-role-tag">Technician Staff</span>
                <div class="user-profile-name"><%= currentUser.getFullName() %></div>
                <div class="user-profile-meta"><%= currentUser.getUserId() %> | <%= currentUser.getTechnicalUnit() %></div>
            </div>

            <div class="sidebar-section-label">Technician Menu</div>
            <ul class="sidebar-menu">
                <li><a href="${pageContext.request.contextPath}/TechnicianServlet?action=dashboard" class="active">Assigned Repair Queue</a></li>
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
                <div class="breadcrumb">Technician Portal / Assigned Repair Queue</div>
                <h1>Assigned Repair Queue &mdash; <%= currentUser.getTechnicalUnit() %></h1>
            </div>
            <div class="topbar-actions">
                <span class="period-pill" style="margin-right: 0;">Auto-Sorted: HIGH &rarr; LOW</span>
            </div>
        </div>

        <div class="content-body">
            <% if ("updated".equals(request.getParameter("msg"))) { %>
                <div style="background:#dcfce7; color:#166534; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Work order status and repair notes updated in audit timeline!
                </div>
            <% } %>

            <!-- KPI Summary Row -->
            <div class="kpi-row">
                <div class="kpi-card">
                    <div class="kpi-header">
                        <span class="kpi-title">Assigned Active</span>
                        <span class="kpi-dot blue"></span>
                    </div>
                    <div class="kpi-value"><%= activeCount %></div>
                    <div class="kpi-sub"><%= currentUser.getTechnicalUnit() %> work orders</div>
                </div>

                <div class="kpi-card red">
                    <div class="kpi-header">
                        <span class="kpi-title">High Priority</span>
                        <span class="kpi-dot red"></span>
                    </div>
                    <div class="kpi-value"><%= highPrioCount %></div>
                    <div class="kpi-sub alert"><%= overdueCount %> ticket(s) exceeding 24h SLA</div>
                </div>

                <div class="kpi-card amber">
                    <div class="kpi-header">
                        <span class="kpi-title">In Progress</span>
                        <span class="kpi-dot amber"></span>
                    </div>
                    <div class="kpi-value"><%= progressCount %></div>
                    <div class="kpi-sub">Currently being repaired</div>
                </div>

                <div class="kpi-card green">
                    <div class="kpi-header">
                        <span class="kpi-title">Resolved Total</span>
                        <span class="kpi-dot green"></span>
                    </div>
                    <div class="kpi-value"><%= resolvedCount %></div>
                    <div class="kpi-sub positive">Avg resolution: <%= unitAvgHours %> hrs</div>
                </div>
            </div>

            <!-- Repair Queue Table -->
            <div class="panel" id="workOrders" style="margin-bottom: 0;">
                <div class="panel-header">
                    <div>
                        <h2>Assigned Work Orders (Sorted: HIGH &rarr; LOW)</h2>
                        <p class="panel-sub">Click any ticket ID to inspect photo evidence, or update repair status directly below</p>
                    </div>
                    <form action="${pageContext.request.contextPath}/TechnicianServlet" method="get" class="filter-bar">
                        <input type="hidden" name="action" value="dashboard">
                        <input type="text" name="keyword" value="<%= keyword %>" placeholder="Search ID, room, keyword..." style="padding: 6px 10px; border: 1px solid #cbd5e1; border-radius: 5px; font-size: 13px; margin-right: 6px;">
                        <select id="techStatusFilter" name="status" onchange="this.form.submit()" style="margin-right: 6px;">
                            <option value="ALL" <%= "ALL".equals(selectedStatus) ? "selected" : "" %>>All Statuses (<%= (allUnitTickets != null ? allUnitTickets.size() : 0) %>)</option>
                            <option value="Pending" <%= "Pending".equals(selectedStatus) ? "selected" : "" %>>Pending</option>
                            <option value="In Progress" <%= "In Progress".equals(selectedStatus) ? "selected" : "" %>>In Progress</option>
                            <option value="Resolved" <%= "Resolved".equals(selectedStatus) ? "selected" : "" %>>Resolved</option>
                        </select>
                        <button type="submit" class="btn btn-secondary btn-sm">Search</button>
                    </form>
                </div>

                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ticket ID</th>
                                <th>Location</th>
                                <th>Issue Description</th>
                                <th>Priority &amp; SLA</th>
                                <th>Status</th>
                                <th>Update Status &amp; Remarks</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (ticketList == null || ticketList.isEmpty()) { %>
                            <tr>
                                <td colspan="6" style="text-align: center; padding: 28px; color: #64748b;">
                                    No work orders found matching your filter.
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
                        %>
                            <tr>
                                <td class="nowrap">
                                    <a href="${pageContext.request.contextPath}/TechnicianServlet?action=details&id=<%= t.getTicketId() %>" style="color: #003366; text-decoration: none;">
                                        <strong>#RV-<%= t.getTicketId() %></strong>
                                    </a><br>
                                    <small style="color: #64748b;"><%= sdf.format(t.getCreatedAt()) %></small>
                                </td>
                                <td class="nowrap"><%= t.getResidentialBlock() %> &mdash; <strong>Room <%= t.getRoomNumber() %></strong></td>
                                <td><%= t.getDescription() %></td>
                                <td class="nowrap">
                                    <span class="badge <%= prioClass %>"><%= t.getPriority() %></span>
                                    <% if (t.isOverdue()) { %>
                                        <span class="badge stat-dup" style="margin-left: 4px;">SLA Overdue (&gt;24h)</span>
                                    <% } %>
                                </td>
                                <td class="nowrap"><span class="badge <%= statClass %>"><%= t.getStatus() %></span></td>
                                <td class="nowrap">
                                    <form action="${pageContext.request.contextPath}/TechnicianServlet" method="post" class="tech-update-row">
                                        <input type="hidden" name="action" value="updateStatus">
                                        <input type="hidden" name="ticketId" value="<%= t.getTicketId() %>">
                                        <select name="newStatus">
                                            <option value="Pending" <%= "Pending".equalsIgnoreCase(t.getStatus()) ? "selected" : "" %>>Pending</option>
                                            <option value="In Progress" <%= "In Progress".equalsIgnoreCase(t.getStatus()) ? "selected" : "" %>>In Progress</option>
                                            <option value="Resolved" <%= "Resolved".equalsIgnoreCase(t.getStatus()) ? "selected" : "" %>>Resolved</option>
                                        </select>
                                        <input type="text" name="remarks" value="<%= t.getTechRemarks() %>" placeholder="Action note...">
                                        <button type="submit" class="btn btn-green btn-sm">Save</button>
                                    </form>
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