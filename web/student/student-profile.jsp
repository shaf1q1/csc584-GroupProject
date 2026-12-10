<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.residencevoice.model.User"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"STUDENT".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect("../index.jsp");
        return;
    }
    int totalTickets = (request.getAttribute("totalTickets") != null) ? (Integer) request.getAttribute("totalTickets") : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Room &amp; Profile | Residence Voice</title>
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
                <li><a href="${pageContext.request.contextPath}/StudentServlet?action=dashboard">My Maintenance Tickets</a></li>
                <li><a href="${pageContext.request.contextPath}/StudentServlet?action=createForm">Submit New Complaint</a></li>
                <li><a href="${pageContext.request.contextPath}/StudentServlet?action=profile" class="active">My Room &amp; Profile</a></li>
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
                <div class="breadcrumb">Student Portal / My Room &amp; Profile</div>
                <h1>Resident Profile &amp; Hostel Placement</h1>
            </div>
            <a href="${pageContext.request.contextPath}/StudentServlet?action=dashboard" class="btn btn-secondary">&larr; Back to My Tickets</a>
        </div>

        <div class="content-body">
            <% if ("updated".equals(request.getParameter("msg"))) { %>
                <div style="background:#dcfce7; color:#166534; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    Profile and hostel room placement updated successfully!
                </div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div style="background:#fee2e2; color:#991b1b; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13.5px;">
                    <%= request.getAttribute("errorMsg") %>
                </div>
            <% } %>

            <div class="two-col-row" style="align-items: flex-start;">

                <!-- Left Card: Resident Identity & Quick Summary -->
                <div class="panel" style="width: 32%; margin-bottom: 0;">
                    <div style="text-align: center; padding: 10px 0 18px 0; border-bottom: 1px solid #e2e8f0;">
                        <div style="width: 68px; height: 68px; border-radius: 50%; background-color: #003366; color: #ffffff; font-size: 22px; font-weight: bold; line-height: 68px; margin: 0 auto 12px auto;">
                            <%= currentUser.getInitials() %>
                        </div>
                        <h3 style="font-size: 16px; color: #0f172a; margin-bottom: 3px;"><%= currentUser.getFullName() %></h3>
                        <p style="font-size: 12.5px; color: #64748b; margin-bottom: 10px;">Matric ID: <%= currentUser.getUserId() %></p>
                        <span class="badge stat-resolved">Active Resident</span>
                    </div>

                    <div style="padding: 16px 0; border-bottom: 1px solid #e2e8f0; font-size: 13px;">
                        <div style="display: flex; justify-content: space-between; margin-bottom: 10px;">
                            <span style="color: #64748b;">Academic Session</span>
                            <strong style="color: #0f172a;">2026/2027</strong>
                        </div>
                        <div style="display: flex; justify-content: space-between; margin-bottom: 10px;">
                            <span style="color: #64748b;">Residential Block</span>
                            <strong style="color: #0f172a;"><%= currentUser.getResidentialBlock() %></strong>
                        </div>
                        <div style="display: flex; justify-content: space-between; margin-bottom: 10px;">
                            <span style="color: #64748b;">Room Number</span>
                            <strong style="color: #0f172a;">Room <%= currentUser.getRoomNumber() %></strong>
                        </div>
                        <div style="display: flex; justify-content: space-between;">
                            <span style="color: #64748b;">Submitted Tickets</span>
                            <strong style="color: #003366;"><%= totalTickets %> Tickets</strong>
                        </div>
                    </div>

                    <div style="margin-top: 16px; background-color: #f8fafc; border-left: 3px solid #003366; padding: 10px 12px; border-radius: 4px; font-size: 12px; color: #475569;">
                        <strong>Placement Sync:</strong> Updating your block or room number automatically applies to all new repair complaints.
                    </div>
                </div>

                <!-- Right Card: Editable Profile & Room Settings Form -->
                <div class="panel" style="width: 66%; margin-bottom: 0;">
                    <div class="panel-header">
                        <div>
                            <h2>Account &amp; Room Settings</h2>
                            <p class="panel-sub">Keep your contact number and room placement accurate for faster technician visits</p>
                        </div>
                    </div>

                    <form action="${pageContext.request.contextPath}/StudentServlet" method="post">
                        <input type="hidden" name="action" value="updateProfile">

                        <!-- Section 1: Verified & Contact Details -->
                        <div class="form-section">
                            <div class="form-section-title">1. Resident Information &amp; Contact</div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Full Name <span style="font-weight: normal; color: #64748b;">(Verified)</span></label>
                                    <input type="text" value="<%= currentUser.getFullName() %>" readonly>
                                </div>
                                <div class="form-group">
                                    <label>Matric Number <span style="font-weight: normal; color: #64748b;">(Verified)</span></label>
                                    <input type="text" value="<%= currentUser.getUserId() %>" readonly>
                                </div>
                            </div>
                            <div class="form-row">
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label for="stuPhone">Mobile Phone Number</label>
                                    <input type="text" id="stuPhone" name="stuPhone" value="<%= currentUser.getPhone() %>" required>
                                    <small style="display: block; color: #64748b; font-size: 11.5px; margin-top: 4px;">Used by technicians to contact you before room inspection.</small>
                                </div>
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label>Student Email <span style="font-weight: normal; color: #64748b;">(Auto-Generated)</span></label>
                                    <input type="email" value="<%= currentUser.getUserId() %>@student.uitm.edu.my" readonly>
                                    <small style="display: block; color: #64748b; font-size: 11.5px; margin-top: 4px;">Official university student email.</small>
                                </div>
                            </div>
                        </div>

                        <!-- Section 2: Hostel Room Placement -->
                        <div class="form-section">
                            <div class="form-section-title">2. Current Hostel Room Placement</div>
                            <div class="form-row">
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label for="updateBlock">Residential Block</label>
                                    <select id="updateBlock" name="updateBlock">
                                        <option value="Kolej Perindu - Blok P1" <%= "Kolej Perindu - Blok P1".equals(currentUser.getResidentialBlock()) ? "selected" : "" %>>Kolej Perindu - Blok P1</option>
                                        <option value="Kolej Perindu - Blok P2" <%= "Kolej Perindu - Blok P2".equals(currentUser.getResidentialBlock()) ? "selected" : "" %>>Kolej Perindu - Blok P2</option>
                                        <option value="Kolej Mawar - Blok M1" <%= "Kolej Mawar - Blok M1".equals(currentUser.getResidentialBlock()) ? "selected" : "" %>>Kolej Mawar - Blok M1</option>
                                        <option value="Kolej Seroja - Blok S1" <%= "Kolej Seroja - Blok S1".equals(currentUser.getResidentialBlock()) ? "selected" : "" %>>Kolej Seroja - Blok S1</option>
                                    </select>
                                </div>
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label for="updateRoom">Room Number</label>
                                    <input type="text" id="updateRoom" name="updateRoom" value="<%= currentUser.getRoomNumber() %>" required>
                                </div>
                            </div>
                        </div>

                        <!-- Section 3: Password Update -->
                        <div class="form-section">
                            <div class="form-section-title">3. Security &amp; Password <span style="font-weight: normal; color: #64748b;">(Leave blank to keep current password)</span></div>
                            <div class="form-row">
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label for="newPass">New Password</label>
                                    <input type="password" id="newPass" name="newPass" placeholder="Minimum 6 characters">
                                </div>
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label for="confirmPass">Confirm New Password</label>
                                    <input type="password" id="confirmPass" name="confirmPass" placeholder="Re-enter new password">
                                </div>
                            </div>
                        </div>

                        <!-- Form Footer Bar -->
                        <div style="display: flex; justify-content: flex-end; align-items: center; padding-top: 4px;">
                            <a href="${pageContext.request.contextPath}/StudentServlet?action=dashboard" class="btn btn-secondary" style="margin-right: 8px;">Cancel</a>
                            <button type="submit" class="btn btn-primary">Save Changes</button>
                        </div>
                    </form>
                </div>

            </div>
        </div>
    </div>
</div>

</body>
</html>