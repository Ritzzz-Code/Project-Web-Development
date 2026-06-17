<%@page import="com.lab.model.User"%>
<%@page import="com.lab.util.DBConnection"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.util.List"%>
<%@page import="com.lab.model.RoomReport"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.time.LocalDate"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%  
    // Session guard: Make sure user is logged in
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    boolean isAdminOrStaff = "Admin".equals(currentUser.getRole()) || "Staff".equals(currentUser.getRole());


    com.lab.dao.RoomReportDAO reportDao = new com.lab.dao.RoomReportDAO();
    String action = request.getParameter("action");
    
    if ("delete".equals(action)) {
        String rptIdStr = request.getParameter("id");
        if (rptIdStr != null) {
            String cleanedId = rptIdStr.replace("#RPT-", "");
            String deleteQuery = "DELETE FROM room_reports WHERE reportId = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(deleteQuery)) {
                ps.setInt(1, Integer.parseInt(cleanedId));
                ps.executeUpdate();
                response.sendRedirect("RoomReportManagement.jsp?success=deleted");
                return;
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
    
    if ("updateStatus".equals(action)) {
        String rptIdStr = request.getParameter("id").replace("#RPT-", "");
        String currentStatus = request.getParameter("currentStatus");
        String nextStatus = "Pending";
        
        if ("Pending".equals(currentStatus)) nextStatus = "In Progress";
        else if ("In Progress".equals(currentStatus)) nextStatus = "Resolved";
        else if ("Resolved".equals(currentStatus)) nextStatus = "Pending";
        
        String updateQuery = "UPDATE room_reports SET status = ? WHERE reportId = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(updateQuery)) {
            ps.setString(1, nextStatus);
            ps.setInt(2, Integer.parseInt(rptIdStr));
            ps.executeUpdate();
            response.sendRedirect("RoomReportManagement.jsp?success=updated");
            return;
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // 2. KIRA JUMLAH KAD STATISTIK SECARA LIVE DARI DATABASE
    int totalRooms = 0;
    int outOfOrder = 0;
    int availableRooms = 0;
    int reportedIssues = 0;
    
    try (Connection connStat = DBConnection.getConnection()) {
        // A. Total Rooms (Semua bilik yang didaftarkan oleh Admin)
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM rooms"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalRooms = rs.getInt(1);
        }
        
        // B. Occupied Rooms (Mengira bilik unik yang sedang aktif diduduki hari ini)
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM room_reports WHERE status IN ( 'In Progress')"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) outOfOrder = rs.getInt(1);
        }
        
        // C. Available Rooms (Baki bilik fizikal bersih yang tidak mempunyai booking hari ini)
        // Rumus alternatif live: Total Rooms - Occupied Rooms
        availableRooms = totalRooms - outOfOrder;
        if (availableRooms < 0) {
            availableRooms = 0; // Mengelakkan nilai negatif di UI
        } // Mengelakkan nilai negatif jika berlaku ralat data

        // D. Active Issues (Laporan kerosakan)
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM room_reports WHERE status IN ('Pending', 'In Progress')"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) reportedIssues = rs.getInt(1);
        }
    } catch (Exception ignored) {}
    
    List<RoomReport> reports = reportDao.getAllReports();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hotel Room Status Report</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        /* Shared clean base layout rules */
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8fafc;
            margin: 0;
            padding: 0;
            color: #0f172a;
        }
        .navbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 1rem 2rem;
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
        }
        .navbar .logo { font-size: 1.4rem; font-weight: 700; color: #0f172a; text-decoration: none; font-family: Georgia, serif; }
        .navbar .nav-menu { display: flex; gap: 1.5rem; list-style: none; margin: 0; padding: 0; }
        .navbar .nav-item { text-decoration: none; color: #475569; font-weight: 600; font-size: 0.9rem; }
        .navbar .nav-item:hover { color: #2563eb; }
        
        .report-container { padding: 2rem; max-width: 1200px; margin: 0 auto; }
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 1.25rem; margin: 1.5rem 0; }
        .stat-card { background: white; padding: 1.5rem; border-radius: 12px; border: 1px solid #e2e8f0; border-top: 4px solid #2563eb; }
        .stat-card h3 { margin: 0 0 0.5rem 0; font-size: 0.85rem; color: #64748b; text-transform: uppercase; }
        .stat-card p { margin: 0; font-size: 1.8rem; font-weight: 700; }
        
        table { width: 100%; border-collapse: collapse; background: white; border-radius: 12px; overflow: hidden; border: 1px solid #e2e8f0; }
        th { background: #f8fafc; padding: 1rem; text-align: left; font-size: 0.8rem; color: #64748b; text-transform: uppercase; border-bottom: 2px solid #e2e8f0; }
        td { padding: 1rem; border-bottom: 1px solid #e2e8f0; font-size: 0.9rem; }
        
        .status { display: inline-block; padding: 0.25rem 0.65rem; border-radius: 20px; font-size: 0.8rem; font-weight: 600; }
        .status.pending { background: #fef9c3; color: #713f12; }
        .status.progress { background: #dbeafe; color: #1e40af; }
        .status.resolved { background: #dcfce7; color: #14532d; }
        
        .priority-high { color: #dc2626; font-weight: 600; }
        .priority-medium { color: #d97706; font-weight: 600; }
        .priority-low { color: #16a34a; font-weight: 600; }
        
        .btn-status-toggle { background: #2563eb; color: white; border: none; padding: 6px 12px; border-radius: 6px; cursor: pointer; font-size: 11px; font-weight: 600; text-decoration: none; display: inline-block; }
        .btn-action-delete { background: #fee2e2; color: #dc2626; border: none; padding: 6px 12px; border-radius: 6px; cursor: pointer; font-size: 11px; font-weight: 600; text-decoration: none; display: inline-block; margin-left: 5px; }
        .btn-print { background: white; border: 1px solid #cbd5e1; padding: 6px 14px; border-radius: 6px; cursor: pointer; font-weight: 600; font-size: 0.85rem; }
    </style>
</head>
<body>
    
    

             <%
    User loggedUser = (User) session.getAttribute("currentUser");

    if (loggedUser != null && "Admin".equals(loggedUser.getRole())) { 
%>
    <header class="navbar">
        
        <div class="logo">Raia Hotel <span style="color:#0288d1;">(Admin)</span></div>
        <ul class="nav-menu">
            
            <li><a href="booking.jsp" class="nav-item">Bookings</a></li>
            <li><a href="ReportManagement.jsp" class="nav-item">Reports</a></li>
            <li><a href="RoomReportManagement.jsp" class="nav-item" style="color: #2563eb;">Room Status</a></li>
            <li><a href="RoomManagement.jsp" class="nav-item">Room Management</a></li>
       
        </ul>
        <div style="display: flex; align-items: center; gap: 1rem; font-size: 0.9rem;">
            <span>
                <strong><%= currentUser.getName() %></strong>
                <span style="color:#64748b; font-size:0.8rem;"> · <%= currentUser.getRole() %></span>
            </span>
            <a href="LogoutServlet" style="color: #ef4444; font-weight:600; text-decoration:none;">Logout</a>
        </div>
    </header>
<% 
    } else { 
%>
    <header class="navbar" style="background-color: #ffffff;">
        <div class="logo">Raia Hotel</div>
        <ul class="nav-menu">
            <li><a href="index.html" class="nav-item">Home</a></li>
      <li><a href="booking.jsp"      class="nav-item" >My Bookings</a></li>
      <li><a href="CreateReport.jsp" class="nav-item" style="color: #2563eb;">Report Issue</a></li>
    </ul>
        <div class="nav-right">
            <% if(loggedUser != null) { %>
                Hi, <strong><%= loggedUser.getName() %></strong> | <a href="LogoutServlet" class="logout-link">Logout</a>
            <% } else { %>
                <a href="login.jsp" class="nav-item">Login</a>
            <% } %>
        </div>
    </header>
<% 
    } 
%>
            
    <div class="report-container">
        <h1>Room Status Report</h1>
        <div style="margin-bottom: 15px;">
            <span>Date: <strong><%= LocalDate.now().format(DateTimeFormatter.ofPattern("MMMM dd, yyyy")) %></strong></span>
            <button class="btn-print" onclick="window.print()">Print Report</button>
        </div>

        <div class="stats-grid">
        <div class="stat-card">
            <h3>Total Rooms</h3>
            <p><%= totalRooms %></p>
        </div>
        
        <div class="stat-card">
            <h3>Available</h3>
            <p style="color: var(--available)"><%= availableRooms %></p>
        </div>
        <div class="stat-card">
            <h3>Active Issues</h3>
            <p style="color: #d97706;"><%= reportedIssues %></p>
        </div>
    </div>

        <table>
            <thead>
                <tr>
                    <th>Report ID</th>
                    <th>Room No.</th>
                    <th>Category</th>
                    <th>Priority</th>
                    <th>Date</th>
                    <th>Status</th>
                    
                </tr>
            </thead>
            <tbody>
<%
    if (reports == null || reports.isEmpty()) {
%>
                <tr>
                    <td colspan="7" style="text-align:center; color:#64748b; padding:3rem 0;">
                        No reports submitted yet.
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
                    <td><code>#RPT-<%= report.getReportId() %></code></td>
                    <td><strong><%= report.getRoomNumber() %></strong></td>
                    <td><%= report.getCategory() %></td>
                    <td><span class="<%= priorityClass %>"><%= report.getPriority() %></span></td>
                    <td><%= report.getReportedDate() %></td>
                    <td><span class="status <%= statusClass %>"><%= report.getStatus() %></span></td>
                    
                </tr>
<%
        }
    }
%>
            </tbody>
        </table>
    </div>

</body>
</html>