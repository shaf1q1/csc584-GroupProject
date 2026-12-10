<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Registration | Residence Voice</title>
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
            <a href="index.jsp">Sign In</a>
            <a href="register.jsp" class="active">Student Registration</a>
        </div>

        <div class="auth-body">
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div style="background:#fee2e2; color:#991b1b; padding:10px; border-radius:6px; font-size:13px; margin-bottom:14px;">
                    <%= request.getAttribute("errorMsg") %>
                </div>
            <% } %>

            <form action="AuthServlet" method="post">
                <input type="hidden" name="action" value="register">

                <div class="form-group">
                    <label for="regName">Full Name (as per Student ID)</label>
                    <input type="text" id="regName" name="regName" placeholder="e.g. Muhammad Shafiq bin Tajol Muluk" required>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="regMatric">Matric Number</label>
                        <input type="text" id="regMatric" name="regMatric" placeholder="e.g. 2026123456" required>
                    </div>
                    <div class="form-group">
                        <label for="regPhone">Phone Number</label>
                        <input type="text" id="regPhone" name="regPhone" placeholder="e.g. 012-3456789" required>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="regBlock">Residential Block</label>
                        <select id="regBlock" name="regBlock">
                            <option value="Kolej Perindu - Blok P1">Kolej Perindu - Blok P1</option>
                            <option value="Kolej Perindu - Blok P2" selected>Kolej Perindu - Blok P2</option>
                            <option value="Kolej Mawar - Blok M1">Kolej Mawar - Blok M1</option>
                            <option value="Kolej Seroja - Blok S1">Kolej Seroja - Blok S1</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="regRoom">Room Number</label>
                        <input type="text" id="regRoom" name="regRoom" placeholder="e.g. 304" required>
                    </div>
                </div>

                <div class="form-group">
                    <label for="regPass">Create Password</label>
                    <input type="password" id="regPass" name="regPass" placeholder="Minimum 8 characters" minlength="6" required>
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 6px;">Create Student Account</button>
            </form>
        </div>

        <div class="demo-strip">
            Already registered? <a href="index.jsp">Sign in here</a>
        </div>
    </div>
</div>

</body>
</html>