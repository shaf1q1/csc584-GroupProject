<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.residencevoice.model.User"%>
<%@page import="com.residencevoice.model.Ticket"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"STUDENT".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    Ticket activeRoomTicket = (Ticket) request.getAttribute("activeRoomTicket");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Submit Complaint | Residence Voice</title>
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
                <li><a href="${pageContext.request.contextPath}/StudentServlet?action=createForm" class="active">Submit New Complaint</a></li>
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
                <div class="breadcrumb">Student Portal / My Maintenance Tickets / Submit New Complaint</div>
                <h1>Submit New Maintenance Complaint</h1>
            </div>
            <a href="${pageContext.request.contextPath}/StudentServlet?action=dashboard" class="btn btn-secondary">&larr; Back to My Tickets</a>
        </div>

        <div class="content-body">
            <div class="two-col-row" style="align-items: flex-start;">

                <!-- Left Card: 3-Step Complaint Form -->
                <div class="panel" style="width: 66%; margin-bottom: 0;">
                    <div class="panel-header">
                        <div>
                            <h2>Maintenance Request Form</h2>
                            <p class="panel-sub">Complete the 3 steps below to route your complaint to the right technical unit</p>
                        </div>
                    </div>

                    <form action="${pageContext.request.contextPath}/StudentServlet" method="post" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="submitTicket">

                        <!-- Step 1: Location -->
                        <div class="form-section">
                            <div class="form-section-title">Step 1: Verify Location Details</div>
                            <div class="form-row">
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label for="ticketBlock">Residential Block <span style="font-weight: normal; color: #64748b;">(Auto-filled)</span></label>
                                    <input type="text" id="ticketBlock" name="ticketBlock" value="<%= currentUser.getResidentialBlock() %>" readonly>
                                </div>
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label for="ticketRoom">Room Number</label>
                                    <input type="text" id="ticketRoom" name="ticketRoom" value="<%= currentUser.getRoomNumber() %>" required>
                                </div>
                            </div>
                        </div>

                        <!-- Proactive Duplicate Warning -->
                        <% if (activeRoomTicket != null) { %>
                        <div style="background-color: #fffbeb; border: 1px solid #fde68a; border-left: 4px solid #f59e0b; border-radius: 6px; padding: 11px 14px; font-size: 12.5px; color: #92400e; margin-bottom: 18px;">
                            <strong>Active Ticket Detected for <%= currentUser.getResidentialBlock() %>, Room <%= currentUser.getRoomNumber() %>:</strong>
                            Ticket <a href="${pageContext.request.contextPath}/StudentServlet?action=details&id=<%= activeRoomTicket.getTicketId() %>" style="color: #b45309; font-weight: bold;">#RV-<%= activeRoomTicket.getTicketId() %> (<%= activeRoomTicket.getCategory() %>)</a>
                            is currently <em><%= activeRoomTicket.getStatus() %></em>. Please submit only if you are reporting a different issue.
                        </div>
                        <% } %>

                        <!-- Step 2: Category & Description -->
                        <div class="form-section">
                            <div class="form-section-title">Step 2: Damage Category &amp; Issue Details</div>
                            <div class="form-group">
                                <label for="ticketCategory">Infrastructure Damage Category</label>
                                <select id="ticketCategory" name="ticketCategory">
                                    <option value="Electrical">Electrical (Lights, Ceiling Fan, Power Socket)</option>
                                    <option value="Plumbing">Plumbing (Leaking Pipe, Tap, Clogged Drain)</option>
                                    <option value="Civil & Structure">Civil &amp; Structure (Door Lock, Window, Ceiling)</option>
                                    <option value="Furniture">Furniture (Study Desk, Wardrobe, Bed Frame)</option>
                                </select>
                            </div>
                            <div class="form-group" style="margin-bottom: 0;">
                                <label for="ticketDesc">Detailed Description of Damage</label>
                                <textarea id="ticketDesc" name="ticketDesc" rows="3" placeholder="Describe the exact problem and location inside the room..." required></textarea>
                            </div>
                        </div>

                        <!-- Step 3: Photo Evidence with Instant Preview -->
                        <div class="form-section">
                            <div class="form-section-title">Step 3: Supporting Photo Evidence</div>
                            <div class="form-group" style="margin-bottom: 0;">
                                <label for="ticketPhoto">Upload Photo <span style="font-weight: normal; color: #64748b;">(Optional &bull; JPG/PNG max 5MB)</span></label>
                                <input type="file" id="ticketPhoto" name="ticketPhoto" accept="image/*" onchange="previewImage(event)">
                                <div id="previewContainer" style="display: none; margin-top: 10px; padding: 10px; border: 1px dashed #cbd5e1; border-radius: 6px; text-align: center; background: #fff;">
                                    <img id="photoPreview" src="#" alt="Selected Photo Preview" style="max-width: 100%; max-height: 200px; border-radius: 4px;">
                                </div>
                                <small style="display: block; color: #64748b; font-size: 11.5px; margin-top: 5px;">
                                    Clear photos help technicians bring the exact replacement parts on their first visit.
                                </small>
                            </div>
                        </div>

                        <!-- Action Footer -->
                        <div style="display: flex; justify-content: space-between; align-items: center; padding-top: 4px;">
                            <small style="color: #64748b;">Contact synced: <strong><%= currentUser.getPhone() %></strong></small>
                            <div>
                                <a href="${pageContext.request.contextPath}/StudentServlet?action=dashboard" class="btn btn-secondary" style="margin-right: 8px;">Cancel</a>
                                <button type="submit" class="btn btn-primary">Submit Maintenance Ticket</button>
                            </div>
                        </div>
                    </form>
                </div>

                <!-- Right Card: Auto-Routing Matrix & Guidelines -->
                <div class="panel" style="width: 32%; margin-bottom: 0;">
                    <div class="panel-header">
                        <div>
                            <h2>Auto-Routing &amp; SLA Matrix</h2>
                            <p class="panel-sub">How the system prioritizes your ticket</p>
                        </div>
                    </div>

                    <div class="table-wrap" style="margin-bottom: 16px;">
                        <table class="logic-table" style="margin-top: 0;">
                            <thead>
                                <tr>
                                    <th>Category</th>
                                    <th>Priority</th>
                                    <th>Assigned Unit &amp; SLA</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><strong>Electrical</strong></td>
                                    <td><span class="badge prio-high">HIGH</span></td>
                                    <td>Electrical Unit<br><small style="color: #64748b;">Target: &lt; 12 hrs</small></td>
                                </tr>
                                <tr>
                                    <td><strong>Plumbing</strong></td>
                                    <td><span class="badge prio-med">MEDIUM</span></td>
                                    <td>Plumbing Unit<br><small style="color: #64748b;">Target: &lt; 24 hrs</small></td>
                                </tr>
                                <tr>
                                    <td><strong>Civil</strong></td>
                                    <td><span class="badge prio-med">MEDIUM</span></td>
                                    <td>Civil &amp; Structure<br><small style="color: #64748b;">Target: &lt; 24 hrs</small></td>
                                </tr>
                                <tr>
                                    <td><strong>Furniture</strong></td>
                                    <td><span class="badge prio-low">LOW</span></td>
                                    <td>Carpentry Unit<br><small style="color: #64748b;">Target: &lt; 48 hrs</small></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>

                    <div style="background-color: #f8fafc; border-left: 3px solid #003366; padding: 12px 14px; border-radius: 4px; font-size: 12.5px; color: #334155;">
                        <strong style="color: #003366; display: block; margin-bottom: 6px;">Before Submitting:</strong>
                        <ul style="padding-left: 16px; color: #475569; line-height: 1.6;">
                            <li>Check if your roommate has already reported the same room issue.</li>
                            <li>Submit separate tickets if reporting both electrical and plumbing issues.</li>
                            <li>Ensure your phone number in <a href="${pageContext.request.contextPath}/StudentServlet?action=profile" style="color: #003366; font-weight: bold;">My Room &amp; Profile</a> is reachable.</li>
                        </ul>
                    </div>
                </div>

            </div>
        </div>
    </div>
</div>

<script>
    // Displays an instant preview of the uploaded damage photo
    function previewImage(event) {
        var file = event.target.files[0];
        var container = document.getElementById("previewContainer");
        var img = document.getElementById("photoPreview");
        if (file) {
            img.src = URL.createObjectURL(file);
            container.style.display = "block";
        } else {
            container.style.display = "none";
        }
    }
</script>

</body>
</html>