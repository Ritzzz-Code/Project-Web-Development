<%-- 
    Document   : RoomReportManagement
    Created on : 28 Apr 2026, 2:57:28 pm
    Author     : radil
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hotel Room Report</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css"/>
    
</head>
<body>
    
<div class="report-container">
    <header>
        <h1>Daily Room Status Report</h1>
        <div>
            <span>Date: <strong>April 22, 2026</strong></span>
            <button class="btn-print" onclick="window.print()">Print Report</button>
        </div>
    </header>

    <div class="stats-grid">
        <div class="stat-card">
            <h3>Total Rooms</h3>
            <p>50</p>
        </div>
        <div class="stat-card">
            <h3>Occupied</h3>
            <p style="color: var(--occupied)">32</p>
        </div>
        <div class="stat-card">
            <h3>Available</h3>
            <p style="color: var(--available)">15</p>
        </div>
        <div class="stat-card">
            <h3>Daily Revenue</h3>
            <p>RM 12,450</p>
        </div>
    </div>

    <div class="table-wrapper">
        <table>
            <thead>
                <tr>
                    <th>Room No.</th>
                    <th>Room Type</th>
                    <th>Guest Name</th>
                    <th>Check-out</th>
                    <th>Status</th>
                    <th>Housekeeping</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>101</td>
                    <td>Deluxe Room</td>
                    <td>John Doe</td>
                    <td>24 Apr 2026</td>
                    <td><span class="badge status-occupied">Occupied</span></td>
                    <td>Clean</td>
                </tr>
                <tr>
                    <td>102</td>
                    <td>Deluxe Room</td>
                    <td>--</td>
                    <td>--</td>
                    <td><span class="badge status-available">Available</span></td>
                    <td>Clean</td>
                </tr>
                <tr>
                    <td>201</td>
                    <td>Supreme Room</td>
                    <td>Sarah Connor</td>
                    <td>23 Apr 2026</td>
                    <td><span class="badge status-occupied">Occupied</span></td>
                    <td>Pending</td>
                </tr>
                <tr>
                    <td>205</td>
                    <td>Super Supreme Suite</td>
                    <td>--</td>
                    <td>--</td>
                    <td><span class="badge status-cleaning">Maintenance</span></td>
                    <td>In Progress</td>
                </tr>
                <tr>
                    <td>301</td>
                    <td>Deluxe Room</td>
                    <td>Michael Scott</td>
                    <td>25 Apr 2026</td>
                    <td><span class="badge status-occupied">Occupied</span></td>
                    <td>Clean</td>
                </tr>
            </tbody>
        </table>
    </div>
</div>

</body>
</html>
