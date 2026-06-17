<%-- 
    Document   : ReportManagement
    Created on : 28 Apr 2026, 2:57:28 pm
    Author     : radil
--%>

<%@page import="com.lab.model.User"%>
<%@page import="com.lab.util.DBConnection"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.util.List"%>
<%@page import="com.lab.model.RoomReport"%>
<%@page import="com.lab.dao.RoomReportDAO"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.time.LocalDate"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    // Session security guard
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (!"Admin".equals(currentUser.getRole()) && !"Staff".equals(currentUser.getRole())) {
        response.sendRedirect("booking.jsp");
        return;
    }

    // Initialize DAO
    RoomReportDAO reportDao = new RoomReportDAO();
    
    // 1. PROCESS ACTIONS (GET REQUESTS)
    String action = request.getParameter("action");
    
    // PROCESS DELETE REPORT ACTION
    if ("delete".equals(action)) {
        String rptIdStr = request.getParameter("id");
        if (rptIdStr != null && !rptIdStr.trim().isEmpty()) {
            try {
                // Defensive check: strip prefix if it somehow still exists, then trim
                String cleanedId = rptIdStr.replace("#RPT-", "").trim();
                if (!cleanedId.isEmpty()) {
                    int id = Integer.parseInt(cleanedId);
                    boolean isDeleted = reportDao.deleteReport(id);
                    if (isDeleted) {
                        response.sendRedirect("ReportManagement.jsp?success=deleted");
                        return;
                    }
                }
            } catch (NumberFormatException e) {
                System.err.println("Delete action skipped: Invalid ID number format: " + rptIdStr);
            }
        }
    }
    
    // PROCESS CYCLE STATUS ACTION
    if ("updateStatus".equals(action)) {
        String rptIdStr = request.getParameter("id");
        String currentStatus = request.getParameter("currentStatus");
        
        if (rptIdStr != null && currentStatus != null && !rptIdStr.trim().isEmpty()) {
            try {
                String cleanedId = rptIdStr.replace("#RPT-", "").trim();
                if (!cleanedId.isEmpty()) {
                    int id = Integer.parseInt(cleanedId);
                    
                    // Logic to cycle status phases automatically
                    String nextStatus = "Pending";
                    if ("Pending".equals(currentStatus)) nextStatus = "In Progress";
                    else if ("In Progress".equals(currentStatus)) nextStatus = "Resolved";
                    else if ("Resolved".equals(currentStatus)) nextStatus = "Pending";
                    
                    boolean isUpdated = reportDao.updateReportStatus(id, nextStatus);
                    if (isUpdated) {
                        response.sendRedirect("ReportManagement.jsp?success=updated");
                        return;
                    }
                }
            } catch (NumberFormatException e) {
                System.err.println("Update status skipped: Invalid ID number format: " + rptIdStr);
            }
        }
    }

    // 2. LIVE DASHBOARD STATISTICS CALCULATIONS
    int totalRooms = 0;
    int availableRooms = 0;
    int reportedIssues = 0;
    int outOfOrder = 0;
    
    try (Connection connStat = DBConnection.getConnection()) {
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM rooms"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalRooms = rs.getInt(1);
        }
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM room_reports WHERE status IN ('Pending', 'In Progress')"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) reportedIssues = rs.getInt(1);
        }
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM room_reports WHERE status IN ( 'In Progress')"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) outOfOrder = rs.getInt(1);
        }
        
        availableRooms = totalRooms - outOfOrder;
        if (availableRooms < 0) {
            availableRooms = 0; // Mengelakkan nilai negatif di UI
        }
        
    } catch (Exception ignored) {}

    // 3. FETCH REFRESHED DATA FOR THE MANAGEMENT TABLE
    List<RoomReport> reports = reportDao.getAllReports();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Room Report Management - Raia Hotel</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; background-color: #f8fafc; margin: 0; padding: 0; color: #0f172a; }
        .navbar { display: flex; justify-content: space-between; align-items: center; padding: 1rem 2rem; background: #ffffff; border-bottom: 1px solid #e2e8f0; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .navbar .logo { font-size: 1.4rem; font-weight: 700; color: #0f172a; text-decoration: none; font-family: Georgia, serif; }
        .navbar .nav-menu { display: flex; gap: 1.5rem; list-style: none; margin: 0; padding: 0; }
        .navbar .nav-item { text-decoration: none; color: #475569; font-weight: 600; font-size: 0.9rem; transition: color 0.2s; }
        .navbar .nav-item:hover { color: #2563eb; }
        .main-content { padding: 2rem; max-width: 1200px; margin: 0 auto; }
        .page-title { font-size: 1.75rem; font-weight: 700; margin-bottom: 1.5rem; }
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 1.25rem; margin-bottom: 2rem; }
        .stat-card { background: #fff; border-radius: 12px; padding: 1.5rem; border: 1px solid #e2e8f0; border-top: 4px solid #2563eb; box-shadow: 0 2px 4px rgba(0,0,0,0.01); }
        .stat-card h3 { font-size: 0.8rem; font-weight: 600; color: #64748b; text-transform: uppercase; letter-spacing: 0.05em; margin: 0 0 0.5rem 0; }
        .stat-card .number { font-size: 2rem; font-weight: 700; color: #0f172a; }
        .card { background: white; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; }
        .report-table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }
        .report-table th { background: #f8fafc; padding: 1rem; font-weight: 600; font-size: 0.8rem; color: #64748b; text-transform: uppercase; letter-spacing: 0.04em; border-bottom: 2px solid #e2e8f0; text-align: left; }
        .report-table td { padding: 1rem; border-bottom: 1px solid #e2e8f0; vertical-align: middle; }
        .report-table tr:last-child td { border-bottom: none; }
        .report-table tr:hover td { background: #f8fafc; }
        .status { display: inline-block; padding: 0.25rem 0.65rem; border-radius: 20px; font-size: 0.8rem; font-weight: 600; text-transform: capitalize; }
        .status.pending  { background: #fef9c3; color: #713f12; }
        .status.progress { background: #dbeafe; color: #1e40af; }
        .status.resolved { background: #dcfce7; color: #14532d; }
        .priority-high   { color: #dc2626; font-weight: 600; }
        .priority-medium { color: #d97706; font-weight: 600; }
        .priority-low    { color: #16a34a; font-weight: 600; }
        .btn-status-toggle { background-color: #2563eb; color: white; border: none; padding: 6px 12px; border-radius: 6px; cursor: pointer; font-size: 0.8rem; font-weight: 600; text-decoration: none; display: inline-block; transition: background 0.2s; }
        .btn-status-toggle:hover { background-color: #1d4ed8; }
        .btn-action-delete { background-color: #fee2e2; color: #dc2626; border: none; padding: 6px 12px; border-radius: 6px; cursor: pointer; font-size: 0.8rem; font-weight: 600; text-decoration: none; display: inline-block; margin-left: 5px; transition: all 0.2s; }
        .btn-action-delete:hover { background-color: #dc2626; color: white; }
        .alert-box { padding: 0.8rem 1rem; border-radius: 8px; margin-bottom: 1.5rem; font-size: 0.9rem; font-weight: 500; }
    </style>
</head>
<body>

    <header class="navbar">
        
        <div class="logo">Raia Hotel <span style="color:#0288d1;">(Admin)</span></div>
        <ul class="nav-menu">
            
            <li><a href="booking.jsp" class="nav-item">Bookings</a></li>
            <li><a href="ReportManagement.jsp" class="nav-item" style="color: #2563eb;">Reports</a></li>
            <li><a href="RoomReportManagement.jsp" class="nav-item" >Room Status</a></li>
            <li><a href="RoomManagement.jsp" class="nav-item">Room Management</a></li>
       </ul>
        <div style="display: flex; align-items: center; gap: 1rem; font-size: 0.9rem;">
            <span>
                <strong><%= currentUser.getName() %></strong>
                <span style="color:#64748b; font-size:0.8rem;"> · <%= currentUser.getRole() %></span>
            </span>
            <a href="LogoutServlet" class="btn-login" style="color: #ef4444; font-weight:600; text-decoration:none;">Logout</a>
        </div>
    </header>

    <div class="main-content">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.5rem;">
            <h2 class="page-title" style="margin-bottom:0;">Room Reports</h2>
            <a href="CreateReport.jsp" style="background:#2563eb; color:white; padding:0.6rem 1.25rem; border-radius:10px; text-decoration:none; font-size:0.9rem; font-weight:600;">
                + New Report
            </a>
        </div>

        <% if ("deleted".equals(request.getParameter("success"))) { %>
            <div class="alert-box" style="background: #fef2f2; color: #991b1b; border: 1px solid #fecaca;">
                Report entry has been permanently deleted from the database.
            </div>
        <% } else if ("updated".equals(request.getParameter("success"))) { %>
            <div class="alert-box" style="background: #f0fdf4; color: #166534; border: 1px solid #bbf7d0;">
                Report status updated and saved successfully.
            </div>
        <% } %>

        <div class="stats-grid">
            <div class="stat-card">
                <h3>Total Rooms</h3>
                <div class="number"><%= totalRooms %></div>
            </div>
            <div class="stat-card" style="border-top-color: #10b981;">
                <h3>Available</h3>
                <div class="number"><%= availableRooms %></div>
            </div>
            <div class="stat-card" style="border-top-color: #f59e0b;">
                <h3>Active Issues</h3>
                <div class="number"><%= reportedIssues %></div>
            </div>
            <div class="stat-card" style="border-top-color: #ef4444;">
                <h3>Out of Order</h3>
                <div class="number"><%= outOfOrder %></div>
            </div>
        </div>

        <div class="card">
            <table class="report-table">
                <thead>
                    <tr>
                        <th>Report ID</th>
                        <th>Room No.</th>
                        <th>Category</th>
                        <th>Priority</th>
                        <th>Date</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
<%
    if (reports == null || reports.isEmpty()) {
%>
                    <tr>
                        <td colspan="7" style="text-align:center; color:#64748b; padding:3rem 0;">
                            No maintenance reports found in the system.
                        </td>
                    </tr>
<%
    } else {
        for (RoomReport report : reports) {
            String statusClass = "pending";
            if ("In Progress".equals(report.getStatus())) statusClass = "progress";
            else if ("Resolved".equals(report.getStatus())) statusClass = "resolved";

            String priorityClass = "priority-medium";
            if ("High".equals(report.getPriority())) priorityClass = "priority-high";
            else if ("Low".equals(report.getPriority())) priorityClass = "priority-low";
%>
                    <tr>
                        <td><code><%= report.getReportId() %></code></td>
                        <td><strong><%= report.getRoomNumber() %></strong></td>
                        <td><%= report.getCategory() %></td>
                        <td><span class="<%= priorityClass %>"><%= report.getPriority() %></span></td>
                        <td><%= report.getReportedDate() %></td>
                        <td><span class="status <%= statusClass %>"><%= report.getStatus() %></span></td>
                        <td>
                            <a href="ReportManagement.jsp?action=updateStatus&id=<%= report.getReportId().replace("#RPT-", "") %>&currentStatus=<%= report.getStatus() %>" class="btn-status-toggle">Cycle Status</a>
                            
                            <a href="ReportManagement.jsp?action=delete&id=<%= report.getReportId().replace("#RPT-", "") %>" class="btn-action-delete" onclick="return confirm('Are you sure you want to delete this issue report?');">Delete</a>
                        </td>
                    </tr>
<%
        }
    }
%>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>