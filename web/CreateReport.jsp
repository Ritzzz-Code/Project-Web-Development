<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.lab.model.User" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Create Report - Raia Hotel</title>
        <link rel="stylesheet" href="styles.css">
    </head>
    <body>

        <header class="navbar">
            <div class="logo">Raia Hotel</div>
            <ul class="nav-menu">
                <li><a href="booking.jsp" class="nav-item">My Bookings</a></li>
                <li><a href="CreateReport.jsp" class="nav-item">Report Issue</a></li>
            </ul>
            <div style="display: flex; align-items: center; gap: 0.5rem;">
                Welcome, <strong><%= currentUser.getName() %></strong>
                &nbsp;|&nbsp;
                <a href="login.jsp" class="btn-login">Logout</a>
            </div>
        </header>

        <div class="main-content">
            <h2 class="page-title">Make a Room Report</h2>

            <% if ("true".equals(request.getParameter("success"))) { %>
                <div style="background:#ecfdf5; color:#166534; padding:12px 16px; border-radius:8px; margin-bottom:1rem;">
                    Report submitted successfully!
                </div>
            <% } %>

            <div class="card">
                <form action="SubmitReportServlet" method="POST">

                    <div class="form-row">
                        <div class="form-group">
                            <label for="roomNumber">Room Number</label>
                            <input type="text" id="roomNumber" name="roomNumber" class="form-control" placeholder="e.g., 104" required>
                        </div>

                        <div class="form-group">
                            <label for="issueCategory">Issue Category</label>
                            <select id="issueCategory" name="issueCategory" class="form-control" required>
                                <option value="" disabled selected>Select category...</option>
                                <option value="Housekeeping">Housekeeping / Cleaning</option>
                                <option value="Plumbing">Plumbing / Water</option>
                                <option value="Electrical">Electrical / Lighting</option>
                                <option value="Furniture">Furniture / Fixtures</option>
                                <option value="HVAC">Air Conditioning (HVAC)</option>
                                <option value="Other">Other</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="priority">Priority Level</label>
                        <select id="priority" name="priority" class="form-control" required>
                            <option value="Low">Low (Can wait for next cleaning cycle)</option>
                            <option value="Medium" selected>Medium (Needs attention today)</option>
                            <option value="High">High (Immediate action required)</option>
                        </select>
                    </div>

                    <div class="form-group">
                        <label for="description">Problem Description</label>
                        <textarea id="description" name="description" class="form-control" placeholder="Describe the issue in detail..." required></textarea>
                    </div>

                    <div class="form-actions">
                        <a href="ReportManagement.jsp" class="btn btn-cancel">Cancel</a>
                        <button type="submit" class="btn btn-submit">Submit Report</button>
                    </div>

                </form>
            </div>
        </div>
    </body>
</html>
