<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Page Error | Residence Voice</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<div class="auth-topbar">
    <div class="brand">Residence<span>Voice</span> &mdash; E-Aduan Kolej</div>
    <small>Residential College Maintenance Portal</small>
</div>

<div class="auth-wrapper">
    <div class="auth-box" style="text-align: center; padding: 32px 24px;">
        <div style="font-size: 42px; font-weight: bold; color: #003366; margin-bottom: 8px;">
            Oops!
        </div>
        <h2 style="font-size: 18px; color: #0f172a; margin-bottom: 10px;">
            Requested Page Unavailable or System Error
        </h2>
        <p style="font-size: 13.5px; color: #64748b; line-height: 1.6; margin-bottom: 22px;">
            The link you followed may be broken, your session may have expired, or an unexpected server error occurred.
        </p>
        <a href="${pageContext.request.contextPath}/index.jsp" class="btn btn-primary" style="width: 100%;">
            Return to Sign In Portal
        </a>
    </div>
</div>

</body>
</html>