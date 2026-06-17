<%-- 
    Document   : RoomReportManagement
    Created on : 28 Apr 2026, 2:57:28 pm
    Author     : radil
--%>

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
    // Membina objek DAO untuk berinteraksi dengan database
    com.lab.dao.RoomReportDAO reportDao = new com.lab.dao.RoomReportDAO();

    // 1. PROSES AKSI (POST/GET): Kemaskini Status atau Padam Rekod
    String action = request.getParameter("action");
    
    // AKSES PADAM ADUAN
    if ("delete".equals(action)) {
        String rptIdStr = request.getParameter("id"); // Mengambil ID asas (Nombor Int)
        if (rptIdStr != null) {
            // Kita laksanakan query delete terus menggunakan ID int asal pangkalan data
            // Nota: Jika ID dihantar bersama format "#RPT-123", kita buang teks tersebut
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
    
    // AKSES KEMASKINI STATUS ADUAN (Tukar status kitaran: Pending -> In Progress -> Resolved)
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

    // 2. KIRA JUMLAH KAD STATISTIK SECARA DINAMIK
    int totalRooms = 0;
    int availableRooms = 0;
    int reportedIssues = 0;
    
    try (Connection connStat = DBConnection.getConnection()) {
        // Total Rooms
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM rooms"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalRooms = rs.getInt(1);
        }
        // Available Rooms
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM rooms WHERE status = 'Available'"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) availableRooms = rs.getInt(1);
        }
        // Active Issues (Pending / In Progress)
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM room_reports WHERE status IN ('Pending', 'In Progress')"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) reportedIssues = rs.getInt(1);
        }
    } catch (Exception ignored) {}

    // 3. AMBIL DATA TERBARU LAPORAN
    List<RoomReport> reports = reportDao.getAllReports();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hotel Room Report</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css"/>
    <style>
        /* CSS Sentuhan Tambahan untuk Butang Tindakan */
        .btn-status-toggle {
            background-color: #2563eb; color: white; border: none;
            padding: 5px 10px; border-radius: 4px; cursor: pointer;
            font-size: 11px; font-weight: 600; text-decoration: none; display: inline-block;
        }
        .btn-status-toggle:hover { background-color: #1d4ed8; }
        .btn-action-delete {
            background-color: #fee2e2; color: #dc2626; border: none;
            padding: 5px 10px; border-radius: 4px; cursor: pointer;
            font-size: 11px; font-weight: 600; text-decoration: none; display: inline-block; margin-left: 5px;
        }
        .btn-action-delete:hover { background-color: #dc2626; color: white; }
    </style>
</head>
<body>
    
<div class="report-container">
    <header class="navbar">
        <div class="logo">Raia Hotel</div>
        <ul class="nav-menu">
            <li><a href="index.jsp" class="nav-item">Home</a></li>
            <li><a href="booking.jsp" class="nav-item">Bookings</a></li>
            <li><a href="ReportManagement.jsp" class="nav-item">Reports</a></li>
            <li><a href="RoomReportManagement.jsp" class="nav-item" style="color: var(--accent-blue, #2563eb);">Room Status</a></li>
            <li><a href="RoomManagement.jsp" class="nav-item">Room Management</a></li>
        </ul>
        <div style="display: flex; align-items: center; gap: 1rem; font-size: 0.9rem;">
            <a href="login.jsp" class="btn-login" style="color: #ef4444; font-weight:600;">Logout</a>
        </div>
    </header>

    <h1 style="margin-top: 20px;">Room Status Report</h1>
    <div>
        <span>Date: <strong><%= LocalDate.now().format(DateTimeFormatter.ofPattern("MMMM dd, yyyy")) %></strong></span>
        <button class="btn-print" onclick="window.print()" style="margin-left: 15px;">Print Report</button>
    </div>
    <br>

    <div class="stats-grid">
        <div class="stat-card">
            <h3>Total Rooms</h3>
            <p><%= totalRooms %></p>
        </div>
        <div class="stat-card">
            <h3>Occupied</h3>
            <p style="color: var(--occupied)">32</p>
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

    <div class="table-wrapper">
        <table>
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
                        No reports submitted yet. <a href="CreateReport.jsp" style="color:#2563eb;">Add a report</a>.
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
                        <a href="RoomReportManagement.jsp?action=updateStatus&id=..." ...>Tukar Status</a>
<a href="RoomReportManagement.jsp?action=delete&id=..." ...>Padam</a>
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