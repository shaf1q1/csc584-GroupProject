<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.residencevoice.model.User"%>
<%@page import="com.residencevoice.model.Ticket"%>
<%@page import="com.residencevoice.model.TicketLog"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    Ticket ticket = (Ticket) request.getAttribute("ticket");
    List<TicketLog> logs = (List<TicketLog>) request.getAttribute("logs");

    if (ticket == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    String backUrl = request.getContextPath() + "/StudentServlet?action=dashboard";
    if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) {
        backUrl = request.getContextPath() + "/AdminServlet?action=tickets";
    } else if ("TECHNICIAN".equalsIgnoreCase(currentUser.getRole())) {
        backUrl = request.getContextPath() + "/TechnicianServlet?action=dashboard";
    }

    String prioClass = "prio-med";
    if ("HIGH".equalsIgnoreCase(ticket.getPriority())) {
        prioClass = "prio-high";
    } else if ("LOW".equalsIgnoreCase(ticket.getPriority())) {
        prioClass = "prio-low";
    }

    String statClass = "stat-pending";
    if ("In Progress".equalsIgnoreCase(ticket.getStatus())) {
        statClass = "stat-progress";
    } else if ("Resolved".equalsIgnoreCase(ticket.getStatus())) {
        statClass = "stat-resolved";
    }

    SimpleDateFormat dateFmt = new SimpleDateFormat("dd MMM yyyy");
    SimpleDateFormat logFmt = new SimpleDateFormat("dd MMM, hh:mm a");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ticket Details #RV-<%= ticket.getTicketId() %> | Residence Voice</title>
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
                <span class="user-role-tag"><%= currentUser.getRole() %></span>
                <div class="user-profile-name"><%= currentUser.getFullName() %></div>
                <div class="user-profile-meta"><%= currentUser.getUserId() %></div>
            </div>

            <div class="sidebar-section-label">Navigation</div>
            <ul class="sidebar-menu">
                <li><a href="<%= backUrl %>" class="active">&larr; Return to Portal</a></li>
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
                <div class="breadcrumb">Portal / Maintenance Tickets / Ticket #RV-<%= ticket.getTicketId() %></div>
                <h1>Maintenance Ticket #RV-<%= ticket.getTicketId() %></h1>
            </div>
            <div class="topbar-actions">
                <span class="period-pill">Submitted: <%= dateFmt.format(ticket.getCreatedAt()) %></span>
                <a href="<%= backUrl %>" class="btn btn-secondary">&larr; Back to Tickets</a>
            </div>
        </div>

        <div class="content-body">
            <% if ("rated".equals(request.getParameter("msg"))) { %>
                <div style="background:#dcfce7; color:#166534; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Thank you! Your feedback has been recorded in the repair log.
                </div>
            <% } %>

            <div class="two-col-row">
                <!-- Left Panel: Complaint Info & Photo Evidence -->
                <div class="panel" style="margin-bottom: 0;">
                    <div class="panel-header">
                        <div>
                            <h2>Complaint Information &amp; Evidence</h2>
                            <p class="panel-sub">Auto-routed based on damage category rules</p>
                        </div>
                        <span class="badge <%= statClass %>"><%= ticket.getStatus() %></span>
                    </div>

                    <div class="table-wrap" style="margin-bottom: 16px;">
                        <table>
                            <tbody>
                                <tr>
                                    <th style="width: 38%;">Ticket ID</th>
                                    <td><strong>#RV-<%= ticket.getTicketId() %></strong></td>
                                </tr>
                                <tr>
                                    <th>Submitted By</th>
                                    <td><%= ticket.getStudentName() %> (<%= ticket.getStudentId() %>)</td>
                                </tr>
                                <tr>
                                    <th>Location</th>
                                    <td><%= ticket.getResidentialBlock() %> &mdash; Room <%= ticket.getRoomNumber() %></td>
                                </tr>
                                <tr>
                                    <th>Category &amp; Priority</th>
                                    <td><%= ticket.getCategory() %> &nbsp;<span class="badge <%= prioClass %>"><%= ticket.getPriority() %></span></td>
                                </tr>
                                <tr>
                                    <th>Assigned Unit &amp; Staff</th>
                                    <td>
                                        <strong><%= ticket.getAssignedUnit() %></strong>
                                        <% if (ticket.getAssignedTechName() != null && !ticket.getAssignedTechName().isEmpty()) { %>
                                            &mdash; <%= ticket.getAssignedTechName() %> (<%= ticket.getAssignedTechId() %>)
                                        <% } else { %>
                                            &mdash; <em>Pending Staff Assignment</em>
                                        <% } %>
                                    </td>
                                </tr>
                                <tr>
                                    <th>Issue Description</th>
                                    <td><%= ticket.getDescription() %></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>

                    <div class="form-section" style="margin-bottom: 0; text-align: center;">
                        <div class="form-section-title" style="text-align: left;">Attached Photo Evidence</div>
                        <% if (ticket.getPhotoName() != null && !ticket.getPhotoName().isEmpty()) { %>
                            <div style="padding: 12px; border: 1px solid #cbd5e1; border-radius: 6px; background-color: #ffffff;">
                                <img src="${pageContext.request.contextPath}/ImageServlet?name=<%= ticket.getPhotoName() %>"
                                     alt="Damage Evidence"
                                     onclick="openZoomModal(this.src)"
                                     title="Click to enlarge photo"
                                     style="max-width: 100%; max-height: 240px; border-radius: 4px; cursor: zoom-in;">
                                <small style="display: block; color: #64748b; margin-top: 6px;">Click photo to zoom in full screen</small>
                            </div>
                        <% } else { %>
                            <div style="padding: 24px 16px; border: 1px dashed #cbd5e1; border-radius: 6px; background-color: #ffffff; color: #64748b;">
                                <small>No photo evidence was attached to this ticket.</small>
                            </div>
                        <% } %>
                    </div>
                </div>

                <!-- Right Panel: Audit Timeline & Student Rating -->
                <div class="panel" style="margin-bottom: 0;">
                    <div class="panel-header">
                        <div>
                            <h2>Repair Progress Timeline</h2>
                            <p class="panel-sub">Status updates logged by system &amp; maintenance staff</p>
                        </div>
                    </div>

                    <div class="table-wrap" style="margin-bottom: 20px;">
                        <table>
                            <thead>
                                <tr>
                                    <th>Timestamp</th>
                                    <th>Status</th>
                                    <th>Action Note</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% if (logs != null) {
                                for (TicketLog log : logs) {
                                    String lClass = "stat-pending";
                                    if ("In Progress".equalsIgnoreCase(log.getStatus())) {
                                        lClass = "stat-progress";
                                    } else if ("Resolved".equalsIgnoreCase(log.getStatus())) {
                                        lClass = "stat-resolved";
                                    }
                            %>
                                <tr>
                                    <td class="nowrap"><%= logFmt.format(log.getLoggedAt()) %></td>
                                    <td class="nowrap"><span class="badge <%= lClass %>"><%= log.getStatus() %></span></td>
                                    <td><%= log.getActionNote() %></td>
                                </tr>
                            <%  }
                               } %>
                            </tbody>
                        </table>
                    </div>

                    <% if ("STUDENT".equalsIgnoreCase(currentUser.getRole()) && "Resolved".equalsIgnoreCase(ticket.getStatus())) {
                        String existingComment = "";
                        if (ticket.getStudentComment() != null) {
                            existingComment = ticket.getStudentComment();
                        }
                    %>
                    <div class="form-section" style="margin-bottom: 0;">
                        <div class="form-section-title">Resident Verification &amp; Service Rating</div>
                        <form action="${pageContext.request.contextPath}/StudentServlet" method="post">
                            <input type="hidden" name="action" value="submitFeedback">
                            <input type="hidden" name="ticketId" value="<%= ticket.getTicketId() %>">

                            <div class="form-group">
                                <label for="serviceRating">Rate Repair Quality</label>
                                <select id="serviceRating" name="serviceRating">
                                    <option value="5" <%= ticket.getRating() == 5 ? "selected" : "" %>>5 Stars - Excellent &amp; Fast Response</option>
                                    <option value="4" <%= ticket.getRating() == 4 ? "selected" : "" %>>4 Stars - Good Service</option>
                                    <option value="3" <%= ticket.getRating() == 3 ? "selected" : "" %>>3 Stars - Average</option>
                                    <option value="0">Reopen Ticket - Issue Still Not Fixed</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label for="studentComment">Resident Remarks (Optional)</label>
                                <textarea id="studentComment" name="studentComment" rows="2" placeholder="Leave feedback on the repair work..."><%= existingComment %></textarea>
                            </div>
                            <button type="submit" class="btn btn-green">Submit Feedback</button>
                        </form>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Full-Screen Image Zoom Modal -->
<div id="zoomModal" onclick="this.style.display='none'" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(15,23,42,0.85); z-index:9999; text-align:center; padding-top:40px; cursor:zoom-out;">
    <img id="zoomedImg" src="#" alt="Enlarged Evidence" style="max-width:90%; max-height:85vh; border-radius:8px; box-shadow:0 10px 25px rgba(0,0,0,0.5);">
    <div style="color:#ffffff; margin-top:12px; font-size:13px;">Click anywhere to close preview</div>
</div>

<script>
    function openZoomModal(src) {
        document.getElementById("zoomedImg").src = src;
        document.getElementById("zoomModal").style.display = "block";
    }
</script>

</body>
</html>