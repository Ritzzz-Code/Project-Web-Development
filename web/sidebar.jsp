<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.lab.model.User"%>
<%
    // Session guard — redirect to login if not logged in
    User sidebarUser = (User) session.getAttribute("currentUser");
    if (sidebarUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<style>
    .sidebar {
        position: fixed;
        left: 0;
        top: 0;
        width: 220px;
        height: 100%;
        background-color: #899BBB;
        padding-top: 20px;
    }
    .sidebar a {
        display: block;
        color: white;
        padding: 12px;
        text-decoration: none;
    }
    .sidebar a:hover {
        background-color: rgba(0,0,0,0.15);
    }
    .main-content {
        margin-left: 220px;
        padding: 20px;
    }
    .sidebar h2 {
        color: darkblue;
        font-family: cursive;
        text-align: center;
    }
    .sidebar .user-info {
        color: white;
        text-align: center;
        font-size: 0.85rem;
        padding: 0 12px 12px;
        border-bottom: 1px solid rgba(255,255,255,0.3);
        margin-bottom: 8px;
    }
    .sidebar .logout-btn {
        color: #ffcccc;
        border-top: 1px solid rgba(255,255,255,0.3);
        margin-top: 8px;
    }
    .sidebar .logout-btn:hover {
        background-color: rgba(255,0,0,0.2);
    }
</style>

<div class="sidebar">
    <h2>Raia Hotel</h2>
    <div class="user-info">
        Welcome, <strong><%= sidebarUser.getName() %></strong>
    </div>
    <a href="home.jsp">Home</a>
    <a href="booking.jsp">Room Booking</a>
    <a href="CreateReport.jsp">Report Issue</a>
    <a href="settings.jsp">Settings</a>
    <%-- Logout: invalidates the session so user must log in again --%>
    <a href="LogoutServlet" class="logout-btn">Logout</a>
</div>
