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
<%@page import="com.lab.dao.RoomReportDAO"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.time.LocalDate"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    // Membina objek DAO untuk berinteraksi dengan database
    RoomReportDAO reportDao = new RoomReportDAO();

    // 1. PROSES AKSI AMBIL DARI LINK URL (GET REQUEST)
    String action = request.getParameter("action");
    
    // PROSES PADAM DATA MELALUI DAO
    if ("delete".equals(action)) {
        String rptIdStr = request.getParameter("id");
        if (rptIdStr != null) {
            // Bersihkan format "#RPT-123" kepada angka "123" sahaja
            String cleanedId = rptIdStr.replace("#RPT-", "");
            int id = Integer.parseInt(cleanedId);
            
            // Memanggil fungsi padam dari DAO
            boolean isDeleted = reportDao.deleteReport(id);
            if(isDeleted) {
                response.sendRedirect("RoomReportManagement.jsp?success=deleted");
                return;
            }
        }
    }
    
    // PROSES TUKAR STATUS DATA MELALUI DAO
    if ("updateStatus".equals(action)) {
        String rptIdStr = request.getParameter("id");
        String currentStatus = request.getParameter("currentStatus");
        
        if (rptIdStr != null && currentStatus != null) {
            String cleanedId = rptIdStr.replace("#RPT-", "");
            int id = Integer.parseInt(cleanedId);
            
            // Tentukan fasa status seterusnya
            String nextStatus = "Pending";
            if ("Pending".equals(currentStatus)) nextStatus = "In Progress";
            else if ("In Progress".equals(currentStatus)) nextStatus = "Resolved";
            else if ("Resolved".equals(currentStatus)) nextStatus = "Pending";
            
            // Memanggil fungsi kemaskini dari DAO
            boolean isUpdated = reportDao.updateReportStatus(id, nextStatus);
            if(isUpdated) {
                response.sendRedirect("RoomReportManagement.jsp?success=updated");
                return;
            }
        }
    }

    // 2. KIRA JUMLAH KAD STATISTIK SECARA LIVE DARI DATABASE
    int totalRooms = 0;
    int availableRooms = 0;
    int reportedIssues = 0;
    
    try (Connection connStat = DBConnection.getConnection()) {
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM rooms"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) totalRooms = rs.getInt(1);
        }
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM rooms WHERE status = 'Available'"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) availableRooms = rs.getInt(1);
        }
        try (PreparedStatement ps = connStat.prepareStatement("SELECT COUNT(*) FROM room_reports WHERE status IN ('Pending', 'In Progress')"); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) reportedIssues = rs.getInt(1);
        }
    } catch (Exception ignored) {}

    // 3. AMBIL DATA TERBARU LAPORAN UNTUK JADUAL DI BAWAH
    List<RoomReport> reports = reportDao.getAllReports();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Room Report Management - Raia Hotel</title>
    <link rel="stylesheet" href="styles.css">
    <style>
        /* ── Stats Grid ── */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 1.25rem;
            margin-bottom: 2rem;
        }
        .stat-card {
            background: #fff; border-radius: 16px; padding: 1.5rem;
            border: 1px solid var(--border-color, #e2e8f0);
            border-top: 4px solid var(--accent-blue, #2563eb);
            box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        }
        .stat-card h3 { font-size: 0.8rem; font-weight: 600; color: #64748b; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 0.5rem; }
        .stat-card .number { font-size: 2rem; font-weight: 700; color: #0f172a; }

        /* ── Report Table ── */
        .report-table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }
        .report-table th {
            background: #f8fafc; padding: 0.85rem 1rem;
            font-weight: 600; font-size: 0.8rem; color: #64748b;
            text-transform: uppercase; letter-spacing: 0.04em;
            border-bottom: 2px solid #e2e8f0; text-align: left;
        }
        .report-table td { padding: 0.9rem 1rem; border-bottom: 1px solid #e2e8f0; }
        .report-table tr:last-child td { border-bottom: none; }
        .report-table tr:hover td { background: #fafafa; }

        /* ── Status Badges ── */
        .status {
            display: inline-block; padding: 0.25rem 0.65rem;
            border-radius: 20px; font-size: 0.8rem; font-weight: 600;
        }
        .status.pending  { background: #fef9c3; color: #713f12; }
        .status.progress { background: #dbeafe; color: #1e40af; }
        .status.resolved { background: #dcfce7; color: #14532d; }

        /* ── Priority Tags ── */
        .priority-high   { color: #dc2626; font-weight: 600; }
        .priority-medium { color: #d97706; font-weight: 600; }
        .priority-low    { color: #16a34a; font-weight: 600; }

        .btn-update {
            background: #2563eb; color: white; border: none;
            padding: 0.4rem 0.9rem; border-radius: 8px;
            font-size: 0.82rem; font-weight: 600; cursor: pointer;
            transition: background 0.2s;
        }
        .btn-update:hover { background: #1d4ed8; }

        @media (max-width: 768px) { .stats-grid { grid-template-columns: repeat(2, 1fr); } }
    </style>
</head>
<body>

    <header class="navbar">
        <div class="logo">Raia Hotel</div>
        <ul class="nav-menu">
            <li><a href="index.html" class="nav-item">Home</a></li>
            <li><a href="booking.jsp" class="nav-item">Bookings</a></li>
            <li><a href="ReportManagement.jsp" class="nav-item" style="color: var(--accent-blue, #2563eb);" >Reports</a></li>
            <li><a href="RoomReportManagement.jsp" class="nav-item"  >Room Status</a></li>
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
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
<%
    @SuppressWarnings("unchecked")
    List<RoomReport> reports = (List<RoomReport>) session.getAttribute("reportList");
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
            if ("Resolved".equals(report.getStatus())) statusClass = "resolved";

            String priorityClass = "priority-medium";
            if ("High".equals(report.getPriority())) priorityClass = "priority-high";
            if ("Low".equals(report.getPriority())) priorityClass = "priority-low";
%>
                    <tr>
                        <td><code><%= report.getReportId() %></code></td>
                        <td><strong><%= report.getRoomNumber() %></strong></td>
                        <td><%= report.getCategory() %></td>
                        <td><span class="<%= priorityClass %>"><%= report.getPriority() %></span></td>
                        <td><%= report.getReportedDate() %></td>
                        <td><span class="status <%= statusClass %>"><%= report.getStatus() %></span></td>
                        <td><button class="btn-update">Update</button></td>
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