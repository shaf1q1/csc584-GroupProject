<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="com.residencevoice.model.User"%>
<%@page import="com.residencevoice.model.Ticket"%>
<%@page import="com.residencevoice.model.Notice"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    List<Ticket> allTickets = (List<Ticket>) request.getAttribute("allTickets");
    List<User> technicians = (List<User>) request.getAttribute("technicians");
    Notice latestNotice = (Notice) request.getAttribute("latestNotice");
    Map<String, Double> unitAvgMap = (Map<String, Double>) request.getAttribute("unitAvgMap");

    double overallAvgHours = 0.0;
    if (request.getAttribute("overallAvgHours") != null) {
        overallAvgHours = (Double) request.getAttribute("overallAvgHours");
    }

    int totalTickets = 0;
    if (allTickets != null) {
        totalTickets = allTickets.size();
    }

    int pendingCount = 0;
    int progressCount = 0;
    int duplicateCount = 0;
    int elecCount = 0;
    int plumbCount = 0;
    int civilCount = 0;
    int furnCount = 0;

    if (allTickets != null) {
        for (Ticket t : allTickets) {
            if ("Pending".equalsIgnoreCase(t.getStatus())) {
                pendingCount++;
            } else if ("In Progress".equalsIgnoreCase(t.getStatus())) {
                progressCount++;
            }
            if (t.isDuplicate()) {
                duplicateCount++;
            }

            if (t.getCategory().startsWith("Electrical")) {
                elecCount++;
            } else if (t.getCategory().startsWith("Plumbing")) {
                plumbCount++;
            } else if (t.getCategory().startsWith("Civil")) {
                civilCount++;
            } else {
                furnCount++;
            }
        }
    }

    int elecPct = 0;
    int plumbPct = 0;
    int civilPct = 0;
    int furnPct = 0;
    if (totalTickets > 0) {
        elecPct = elecCount * 100 / totalTickets;
        plumbPct = plumbCount * 100 / totalTickets;
        civilPct = civilCount * 100 / totalTickets;
        furnPct = furnCount * 100 / totalTickets;
    }

    int staffCount = 0;
    if (technicians != null) {
        staffCount = technicians.size();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Analytics | Residence Voice</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        @media print {
            .sidebar, .topbar-actions, .no-print { display: none !important; }
            .main-area { margin-left: 0 !important; width: 100% !important; }
        }
    </style>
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
                <li><a href="${pageContext.request.contextPath}/AdminServlet?action=dashboard" class="active">Maintenance Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/AdminServlet?action=tickets">Ticket &amp; Duplicate Control</a></li>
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
                <div class="breadcrumb">Admin Portal / Maintenance Analytics</div>
                <h1>Residential College Maintenance Analytics</h1>
            </div>
            <div class="topbar-actions">
                <a href="${pageContext.request.contextPath}/ReportServlet" class="btn btn-green">Export CSV Report</a>
                <button type="button" onclick="window.print()" class="btn btn-secondary">Print Summary</button>
                <a href="${pageContext.request.contextPath}/AdminServlet?action=tickets" class="btn btn-primary">Manage Tickets &rarr;</a>
            </div>
        </div>

        <div class="content-body">
            <% String msg = request.getParameter("msg");
               if ("noticePublished".equals(msg)) { %>
                <div style="background:#dcfce7; color:#166534; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Hostel maintenance notice published to the Student Portal!
                </div>
            <% } else if ("staffAdded".equals(msg)) { %>
                <div style="background:#dcfce7; color:#166534; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    New technician account registered successfully!
                </div>
            <% } else if ("staffDeleted".equals(msg)) { %>
                <div style="background:#fef3c7; color:#92400e; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Technician staff account removed from the system.
                </div>
            <% } else if ("staffError".equals(msg)) { %>
                <div style="background:#fee2e2; color:#991b1b; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Could not add technician. Staff ID may already exist or has active assigned tickets.
                </div>
            <% } %>

            <!-- KPI Summary Cards -->
            <div class="kpi-row">
                <div class="kpi-card">
                    <div class="kpi-header">
                        <span class="kpi-title">Total System Tickets</span>
                        <span class="kpi-dot blue"></span>
                    </div>
                    <div class="kpi-value"><%= totalTickets %></div>
                    <div class="kpi-sub">Across 4 residential blocks</div>
                </div>

                <div class="kpi-card green">
                    <div class="kpi-header">
                        <span class="kpi-title">Actual Avg Resolution</span>
                        <span class="kpi-dot green"></span>
                    </div>
                    <div class="kpi-value"><%= overallAvgHours %> hrs</div>
                    <div class="kpi-sub positive">Target SLA: &lt; 24.0 hours</div>
                </div>

                <div class="kpi-card amber">
                    <div class="kpi-header">
                        <span class="kpi-title">Pending / In Progress</span>
                        <span class="kpi-dot amber"></span>
                    </div>
                    <div class="kpi-value"><%= (pendingCount + progressCount) %></div>
                    <div class="kpi-sub"><%= pendingCount %> Pending &bull; <%= progressCount %> In Progress</div>
                </div>

                <div class="kpi-card red">
                    <div class="kpi-header">
                        <span class="kpi-title">Flagged Duplicates</span>
                        <span class="kpi-dot red"></span>
                    </div>
                    <div class="kpi-value"><%= duplicateCount %></div>
                    <div class="kpi-sub alert"><a href="${pageContext.request.contextPath}/AdminServlet?action=tickets&filter=DUPLICATE">Review &amp; remove duplicates &rarr;</a></div>
                </div>
            </div>

            <!-- Two Analytical Charts -->
            <div class="two-col-row">
                <div class="panel">
                    <div class="panel-header">
                        <div>
                            <h2>1. Ticket Volume by Residential Block</h2>
                            <p class="panel-sub">Live distribution of submitted maintenance reports</p>
                        </div>
                    </div>
                    <%
                        String[] blocks = {"Kolej Perindu - Blok P1", "Kolej Perindu - Blok P2", "Kolej Mawar - Blok M1", "Kolej Seroja - Blok S1"};
                        for (String b : blocks) {
                            int bCount = 0;
                            if (allTickets != null) {
                                for (Ticket t : allTickets) {
                                    if (b.equalsIgnoreCase(t.getResidentialBlock())) {
                                        bCount++;
                                    }
                                }
                            }
                            int bPct = 0;
                            if (totalTickets > 0) {
                                bPct = bCount * 100 / totalTickets;
                            }
                    %>
                    <div class="bar-row">
                        <div class="bar-label">
                            <span><%= b %></span>
                            <strong><%= bCount %> Tickets (<%= bPct %>%)</strong>
                        </div>
                        <div class="bar-track"><div class="bar-fill green" style="width: <%= bPct %>%;"></div></div>
                    </div>
                    <% } %>
                </div>

                <div class="panel">
                    <div class="panel-header">
                        <div>
                            <h2>2. Volume of Tickets by Damage Category</h2>
                            <p class="panel-sub">Distribution of <%= totalTickets %> reported maintenance issues</p>
                        </div>
                    </div>

                    <div class="bar-row">
                        <div class="bar-label">
                            <span>Electrical <span class="badge prio-high" style="margin-left: 6px;">HIGH</span></span>
                            <strong><%= elecCount %> Tickets (<%= elecPct %>%)</strong>
                        </div>
                        <div class="bar-track"><div class="bar-fill" style="width: <%= elecPct %>%;"></div></div>
                    </div>

                    <div class="bar-row">
                        <div class="bar-label">
                            <span>Plumbing <span class="badge prio-med" style="margin-left: 6px;">MEDIUM</span></span>
                            <strong><%= plumbCount %> Tickets (<%= plumbPct %>%)</strong>
                        </div>
                        <div class="bar-track"><div class="bar-fill green" style="width: <%= plumbPct %>%;"></div></div>
                    </div>

                    <div class="bar-row">
                        <div class="bar-label">
                            <span>Civil &amp; Structure <span class="badge prio-med" style="margin-left: 6px;">MEDIUM</span></span>
                            <strong><%= civilCount %> Tickets (<%= civilPct %>%)</strong>
                        </div>
                        <div class="bar-track"><div class="bar-fill amber" style="width: <%= civilPct %>%;"></div></div>
                    </div>

                    <div class="bar-row" style="margin-bottom: 0;">
                        <div class="bar-label">
                            <span>Furniture &amp; Carpentry <span class="badge prio-low" style="margin-left: 6px;">LOW</span></span>
                            <strong><%= furnCount %> Tickets (<%= furnPct %>%)</strong>
                        </div>
                        <div class="bar-track"><div class="bar-fill slate" style="width: <%= furnPct %>%;"></div></div>
                    </div>
                </div>
            </div>

            <!-- Technician Performance & Staff CRUD Management -->
            <div class="panel">
                <div class="panel-header">
                    <div>
                        <h2>3. Technician Performance &amp; Staff Management</h2>
                        <p class="panel-sub">Real-time individual resolution metrics and technician account registry</p>
                    </div>
                    <span class="period-pill" style="margin-right: 0;"><%= staffCount %> Active Staff</span>
                </div>

                <div class="table-wrap" style="margin-bottom: 18px;">
                    <table>
                        <thead>
                            <tr>
                                <th>Staff ID</th>
                                <th>Technician Name</th>
                                <th>Phone</th>
                                <th>Technical Unit</th>
                                <th class="num-col">Assigned</th>
                                <th class="num-col">Resolved</th>
                                <th class="num-col">Avg Resolution</th>
                                <th class="num-col">Completion</th>
                                <th class="no-print">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (technicians != null) {
                            for (User tech : technicians) {
                                String techUnit = "Unassigned";
                                if (tech.getTechnicalUnit() != null && !tech.getTechnicalUnit().isEmpty()) {
                                    techUnit = tech.getTechnicalUnit();
                                }

                                int assigned = 0;
                                int resolved = 0;
                                if (allTickets != null) {
                                    for (Ticket t : allTickets) {
                                        boolean isMatch = false;
                                        if (t.getAssignedTechId() != null) {
                                            isMatch = tech.getUserId().equalsIgnoreCase(t.getAssignedTechId());
                                        } else {
                                            isMatch = techUnit.equalsIgnoreCase(t.getAssignedUnit());
                                        }

                                        if (!t.isDuplicate() && isMatch) {
                                            assigned++;
                                            if ("Resolved".equalsIgnoreCase(t.getStatus())) {
                                                resolved++;
                                            }
                                        }
                                    }
                                }

                                int rate = 100;
                                if (assigned > 0) {
                                    rate = resolved * 100 / assigned;
                                }

                                double uAvg = 0.0;
                                if (unitAvgMap != null && unitAvgMap.containsKey(techUnit)) {
                                    uAvg = unitAvgMap.get(techUnit);
                                }
                        %>
                            <tr>
                                <td class="nowrap"><span class="staff-id"><%= tech.getUserId() %></span></td>
                                <td class="nowrap"><strong><%= tech.getFullName() %></strong></td>
                                <td class="nowrap"><%= tech.getPhone() %></td>
                                <td class="nowrap"><%= techUnit %></td>
                                <td class="num-col"><%= assigned %></td>
                                <td class="num-col"><%= resolved %></td>
                                <td class="nowrap num-col"><%= uAvg %> hrs</td>
                                <td class="nowrap num-col"><span class="badge stat-resolved"><%= rate %>%</span></td>
                                <td class="nowrap no-print">
                                    <a href="${pageContext.request.contextPath}/AdminServlet?action=deleteTechnician&id=<%= tech.getUserId() %>"
                                       onclick="return confirm('Remove technician account <%= tech.getUserId() %>?');"
                                       class="btn btn-danger btn-sm">Remove</a>
                                </td>
                            </tr>
                        <%  }
                           } %>
                        </tbody>
                    </table>
                </div>

                <!-- Add New Technician Form -->
                <form action="${pageContext.request.contextPath}/AdminServlet" method="post" class="no-print" style="background: #f8fafc; padding: 14px; border-radius: 6px; border: 1px solid #e2e8f0;">
                    <input type="hidden" name="action" value="addTechnician">
                    <div style="font-weight: bold; font-size: 13px; color: #003366; margin-bottom: 10px;">+ Register New Technician Staff</div>
                    <div class="form-row" style="margin-bottom: 0;">
                        <div class="form-group" style="margin-bottom: 0;">
                            <input type="text" name="staffId" placeholder="Staff ID (e.g. STF-055)" required>
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <input type="text" name="staffName" placeholder="Full Name" required>
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <input type="text" name="staffPhone" placeholder="Phone (e.g. 012-3456789)" required>
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <select name="staffUnit">
                                <option value="Electrical Unit">Electrical Unit</option>
                                <option value="Plumbing Unit">Plumbing Unit</option>
                                <option value="Civil & Structure Unit">Civil &amp; Structure Unit</option>
                                <option value="Carpentry Unit">Carpentry Unit</option>
                            </select>
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <input type="password" name="staffPass" placeholder="Password" required>
                        </div>
                        <div>
                            <button type="submit" class="btn btn-primary">Add Staff</button>
                        </div>
                    </div>
                </form>
            </div>

            <!-- Admin Announcement Publisher -->
            <div class="panel no-print" style="margin-bottom: 0;">
                <div class="panel-header">
                    <div>
                        <h2>4. Publish Hostel Maintenance Notice</h2>
                        <p class="panel-sub">Broadcast scheduled utility shutdowns to the targeted residential block</p>
                    </div>
                    <span class="period-pill" style="margin-right: 0;">Block-Targeted Sync</span>
                </div>

                <form action="${pageContext.request.contextPath}/AdminServlet" method="post">
                    <input type="hidden" name="action" value="publishNotice">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="noticeBlock">Target Residential Block</label>
                            <select id="noticeBlock" name="noticeBlock">
                                <option value="Kolej Perindu - Blok P1">Kolej Perindu &mdash; Blok P1</option>
                                <option value="Kolej Perindu - Blok P2">Kolej Perindu &mdash; Blok P2</option>
                                <option value="Kolej Mawar - Blok M1">Kolej Mawar &mdash; Blok M1</option>
                                <option value="Kolej Seroja - Blok S1">Kolej Seroja &mdash; Blok S1</option>
                                <option value="All Residential Blocks" selected>All Residential Blocks</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="noticeTitle">Notice Title &amp; Maintenance Schedule</label>
                            <input type="text" id="noticeTitle" name="noticeTitle" placeholder="e.g. Water tank cleaning on 15 Dec 2026 (10:00 AM - 2:00 PM)" required>
                        </div>
                    </div>

                    <%
                        String noticeDisplay = "None published yet";
                        if (latestNotice != null) {
                            noticeDisplay = latestNotice.getNoticeTitle() + " (" + latestNotice.getTargetBlock() + ")";
                        }
                    %>
                    <div style="display: flex; justify-content: space-between; align-items: center; padding-top: 4px;">
                        <small style="color: #64748b;">
                            Latest Published Notice: <strong><%= noticeDisplay %></strong>
                        </small>
                        <button type="submit" class="btn btn-primary">Publish Notice to Students</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

</body>
</html>