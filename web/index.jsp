<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In | Residence Voice</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

<div class="auth-topbar">
    <div class="brand">Residence<span>Voice</span> &mdash; E-Aduan Kolej</div>
    <small>Residential College Maintenance Portal</small>
</div>

<div class="auth-wrapper">
    <div class="auth-box">
        <div class="auth-nav-tabs">
            <a href="index.jsp" class="active">Sign In</a>
            <a href="register.jsp">Student Registration</a>
        </div>

        <div class="auth-body">
            <% if ("true".equals(request.getParameter("registered"))) { %>
                <div style="background:#dcfce7; color:#166534; padding:10px; border-radius:6px; font-size:13px; margin-bottom:14px;">
                    Registration successful! Please sign in using your Matric Number.
                </div>
            <% } %>
            <% if ("true".equals(request.getParameter("logout"))) { %>
                <div style="background:#f1f5f9; color:#334155; padding:10px; border-radius:6px; font-size:13px; margin-bottom:14px;">
                    You have been signed out safely.
                </div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div style="background:#fee2e2; color:#991b1b; padding:10px; border-radius:6px; font-size:13px; margin-bottom:14px;">
                    <%= request.getAttribute("errorMsg") %>
                </div>
            <% } %>

            <form action="AuthServlet" method="post">
                <input type="hidden" name="action" value="login">

                <div class="form-group">
                    <label for="loginId">Matric Number / Staff ID</label>
                    <input type="text" id="loginId" name="loginId" placeholder="e.g. 2026123456 or STF-042" required>
                </div>

                <div class="form-group">
                    <label for="loginPass">Password</label>
                    <input type="password" id="loginPass" name="loginPass" placeholder="Enter your password" required>
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 6px;">Sign In to Portal</button>
            </form>
        </div>

        <div class="demo-strip">
            New student resident? <a href="register.jsp">Register your room account here</a>
        </div>
    </div>
</div>

</body>
</html>