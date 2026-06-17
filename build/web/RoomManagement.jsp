<%-- 
    Document   : RoomManagement
    Created on : 28 Apr 2026, 2:57:08 pm
    Author     : radil
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.lab.dao.RoomDAO"%>
<%@page import="com.lab.model.Room"%>
<%@page import="java.util.List"%>

<%
    // Membina objek DAO untuk berinteraksi dengan database
    RoomDAO roomDao = new RoomDAO();

    // 1. PROSES POST: Menerima input jika borang dihantar
    String action = request.getParameter("action");
    if ("add".equals(action)) {
        String roomNo = request.getParameter("roomNumber");
        String priceStr = request.getParameter("roomPrice");
        String roomType = request.getParameter("roomType");
        String housekeeping = request.getParameter("housekeeping") != null ? "Clean" : "Dirty";

        if (roomNo != null && !roomNo.trim().isEmpty() && priceStr != null) {
            try {
                double price = Double.parseDouble(priceStr);
                Room newRoom = new Room(roomNo.trim(), roomType, price, "Available", housekeeping);
                
                // Simpan ke MySQL
                roomDao.addRoom(newRoom);
                
                // Refresh halaman untuk mengelakkan submit berulang
                response.sendRedirect("RoomManagement.jsp?success=added");
                return;
            } catch (Exception e) {
                out.print("<script>alert('Ralat pemprosesan: " + e.getMessage() + "');</script>");
            }
        }
    }

    // 2. PROSES GET: Menerima request padam bilik
    if ("delete".equals(action)) {
        String roomNoToDelete = request.getParameter("roomNo");
        if (roomNoToDelete != null) {
            roomDao.deleteRoom(roomNoToDelete);
            response.sendRedirect("RoomManagement.jsp?success=deleted");
            return;
        }
    }

    // 3. AMBIL DATA TERBARU: Sentiasa baca senarai bilik terkini dari MySQL
    List<Room> allRooms = roomDao.getAllRooms();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin - Room Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
    <style>
        .admin-badge {
            background-color: #e1f5fe;
            color: #0288d1;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: 600;
            display: inline-block;
            margin-bottom: 15px;
        }
        .room-item-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px;
            background: #f8f9fa;
            border-radius: 6px;
            margin-bottom: 10px;
            border-left: 4px solid #0288d1;
        }
        .room-info h5 {
            margin: 0 0 4px 0;
            font-size: 15px;
            color: #333;
        }
        .room-info span {
            font-size: 13px;
            color: #666;
        }
        .btn-delete {
            background-color: #ffdde1;
            color: #c62828;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-weight: 600;
            font-size: 12px;
            transition: 0.2s;
            text-decoration: none;
        }
        .btn-delete:hover {
            background-color: #c62828;
            color: white;
        }
        .empty-message {
            text-align: center;
            color: #999;
            font-style: italic;
            padding: 20px;
        }
        /* Style untuk input jenis bilik tersembunyi */
        .room-card { cursor: pointer; }
        .room-card.selected { border: 2px solid #0288d1; background-color: #e1f5fe; }
    </style>
</head>

<header class="navbar">
        <div class="logo">Raia Hotel</div>
        <ul class="nav-menu">
           <li><a href="index.html" class="nav-item">Home</a></li>
            <li><a href="booking.jsp" class="nav-item">Bookings</a></li>
            <li><a href="ReportManagement.jsp" class="nav-item"  >Reports</a></li>
            <li><a href="RoomReportManagement.jsp" class="nav-item"  >Room Status</a></li>
            <li><a href="RoomManagement.jsp" class="nav-item" style="color: var(--accent-blue, #2563eb);">Room Management</a></li>
        </ul>
        <div style="display: flex; align-items: center; gap: 1rem; font-size: 0.9rem;">
            <a href="login.jsp" class="btn-login" style="color: #ef4444; font-weight:600;">Logout</a>
        </div>
    </header>

<body>

<div class="main-wrapper">
    <form class="booking-container" action="RoomManagement.jsp" method="POST" onsubmit="return validateForm()">
        <input type="hidden" name="action" value="add">
        <input type="hidden" name="roomType" id="selected-room-type" value="Deluxe Room">

        <span class="admin-badge">Admin Panel</span>
        <h2 style="margin-top: 0; margin-bottom: 20px;">Tambah Bilik Baru</h2>
        
        <div class="section-row">
            <div class="input-group">
                <label>Nombor Bilik</label>
                <input type="text" name="roomNumber" id="room-number" placeholder="Contoh: 101, 204" required>
            </div>
            <div class="input-group">
                <label>Harga Per Malam (RM)</label>
                <input type="number" step="0.01" name="roomPrice" id="room-price" placeholder="Contoh: 299" required>
            </div>
        </div>

        <label style="margin-top:20px">Jenis Bilik</label>
        <div class="room-grid">
            <div class="room-card selected" onclick="setRoomType(this, 'Deluxe Room')">
                <h4>Deluxe Room</h4>
            </div>
            <div class="room-card" onclick="setRoomType(this, 'Supreme Room')">
                <h4>Supreme Room</h4>
            </div>
            <div class="room-card" onclick="setRoomType(this, 'Super Supreme Suite')">
                <h4>Super Supreme</h4>
            </div>
        </div>

        <label style="margin-top:20px">Status Housekeeping Awal</label>
        <div class="discount-row">
            <input type="checkbox" name="housekeeping" id="housekeeping" checked value="Clean">
            <label for="housekeeping" style="margin:0">Bilik sedia bersih (Clean)</label>
        </div>
        
        <button type="submit" class="continue-btn" style="background-color: #0288d1; border: none; color: white; width: 100%; padding: 12px; border-radius: 4px; font-weight: bold; margin-top: 20px; cursor: pointer;">
            Simpan Bilik Baru
        </button>
    </form>

    <div class="summary-panel" style="max-height: 80vh; overflow-y: auto;">
        <h3 style="margin-top: 0;">Senarai Bilik Sedia Ada (Database)</h3>
        <div id="room-list-container">
            <%
                if (allRooms == null || allRooms.isEmpty()) {
            %>
                <div class="empty-message">Tiada bilik dalam sistem. Sila tambah bilik baru.</div>
            <%
                } else {
                    for (Room r : allRooms) {
            %>
                <div class="room-item-row">
                    <div class="room-info">
                        <h5>Bilik <%= r.getRoomNo() %> - <%= r.getRoomType() %></h5>
                        <span>RM <%= String.format("%.2f", r.getPricePerNight()) %>/malam | Status: <%= r.getStatus() %> | <%= r.getHousekeeping() %></span>
                    </div>
                    <a href="RoomManagement.jsp?action=delete&roomNo=<%= r.getRoomNo() %>" class="btn-delete" onclick="return confirm('Adakah anda pasti mahu membuang bilik <%= r.getRoomNo() %>?')">
                        Buang
                    </a>
                </div>
            <%
                    }
                }
            %>
        </div>
    </div>
</div>

<script>
    // Fungsi JavaScript untuk menukar jenis bilik aktif pada borang UI
    function setRoomType(el, typeName) {
        document.querySelectorAll('.room-card').forEach(c => c.classList.remove('selected'));
        el.classList.add('selected');
        
        // Kemaskini input tersembunyi supaya nilainya dihantar ke Java
        document.getElementById('selected-room-type').value = typeName;
    }

    // Validasi ringkas sebelum form dihantar ke server
    function validateForm() {
        const roomNo = document.getElementById('room-number').value.trim();
        const price = document.getElementById('room-price').value.trim();
        if(roomNo === "" || price === "") {
            alert("Sila penuhkan semua ruangan borang!");
            return false;
        }
        return true;
    }
</script>

</body>
</html>