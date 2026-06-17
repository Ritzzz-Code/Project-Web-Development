<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.lab.model.User"%>
<%@page import="com.lab.dao.RoomDAO"%>
<%@page import="com.lab.model.Room"%>
<%@page import="java.util.List"%>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (!"Admin".equals(currentUser.getRole()) && !"Staff".equals(currentUser.getRole())) {
        response.sendRedirect("booking.jsp");
        return;
    }

    RoomDAO roomDao = new RoomDAO();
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
                
                roomDao.addRoom(newRoom);
                response.sendRedirect("RoomManagement.jsp?success=added");
                return;
            } catch (Exception e) {
                out.print("<script>alert('Ralat pemprosesan: " + e.getMessage() + "');</script>");
            }
        }
    }

    if ("delete".equals(action)) {
        String roomNoToDelete = request.getParameter("roomNo");
        if (roomNoToDelete != null) {
            roomDao.deleteRoom(roomNoToDelete);
            response.sendRedirect("RoomManagement.jsp?success=deleted");
            return;
        }
    }

    List<Room> allRooms = roomDao.getAllRooms();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin - Room Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8fafc;
            margin: 0;
            padding: 0;
            color: #333;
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

        .main-wrapper { display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; padding: 2rem; max-width: 1200px; margin: 0 auto; }
        .booking-container { background: white; padding: 2rem; border-radius: 12px; border: 1px solid #e2e8f0; }
        .summary-panel { background: white; padding: 2rem; border-radius: 12px; border: 1px solid #e2e8f0; max-height: 75vh; overflow-y: auto; }
        
        .input-group { margin-bottom: 1.2rem; display: flex; flex-direction: column; gap: 0.4rem; }
        .input-group label { font-size: 0.85rem; font-weight: 600; color: #475569; }
        .input-group input { padding: 0.75rem; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 0.95rem; }
        
        .room-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 0.75rem; margin-bottom: 1.5rem; }
        .room-card { padding: 1rem; border: 1px solid #cbd5e1; border-radius: 8px; text-align: center; cursor: pointer; background: #f8fafc; }
        .room-card h4 { margin: 0; font-size: 0.9rem; }
        .room-card.selected { border: 2px solid #0288d1; background-color: #e1f5fe; color: #0288d1; }
        
        .room-item-row { display: flex; justify-content: space-between; align-items: center; padding: 1rem; background: #f8fafc; border-radius: 8px; margin-bottom: 0.75rem; border-left: 4px solid #0288d1; }
        .room-info h5 { margin: 0 0 0.25rem 0; font-size: 0.95rem; }
        .room-info span { font-size: 0.8rem; color: #64748b; }
        
        .admin-badge { background-color: #e1f5fe; color: #0288d1; padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: 700; display: inline-block; margin-bottom: 1rem; text-transform: uppercase; }
        .btn-delete { background-color: #ffdde1; color: #c62828; border: none; padding: 6px 12px; border-radius: 4px; cursor: pointer; font-weight: 600; font-size: 12px; text-decoration: none; }
        .btn-delete:hover { background-color: #c62828; color: white; }
        .section-row { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; }
    </style>
</head>
<body>

    <header class="navbar">
        
        <div class="logo">Raia Hotel <span style="color:#0288d1;">(Admin)</span></div>
        <ul class="nav-menu">
       
            <li><a href="booking.jsp" class="nav-item">Bookings</a></li>
            <li><a href="ReportManagement.jsp" class="nav-item">Reports</a></li>
            <li><a href="RoomReportManagement.jsp" class="nav-item" >Room Status</a></li>
            <li><a href="RoomManagement.jsp" class="nav-item" style="color: #2563eb;">Room Management</a></li>
        </ul>
        <div style="display: flex; align-items: center; gap: 1rem; font-size: 0.9rem;">
            <span>
                <strong><%= currentUser.getName() %></strong>
                <span style="color:#64748b; font-size:0.8rem;"> · <%= currentUser.getRole() %></span>
            </span>
            <a href="LogoutServlet" style="color: #ef4444; font-weight:600; text-decoration:none;">Logout</a>
        </div>
    </header>

    <div class="main-wrapper">
        <form class="booking-container" action="RoomManagement.jsp" method="POST" onsubmit="return validateForm()">
            <input type="hidden" name="action" value="add">
            <input type="hidden" name="roomType" id="selected-room-type" value="Deluxe Room">

            <span class="admin-badge">Admin Panel</span>
            <h2 style="margin: 0 0 1.5rem 0;">ADD NEW ROOM</h2>
            
            <div class="section-row">
                <div class="input-group">
                    <label>Room Number</label>
                    <input type="text" name="roomNumber" id="room-number" placeholder="Example: 101, 204" required>
                </div>
                <div class="input-group">
                    <label>Price By Night (RM)</label>
                    <input type="number" step="0.01" name="roomPrice" id="room-price" placeholder="Example: 299" required>
                </div>
            </div>

            <label style="display:block; margin: 1rem 0 0.5rem 0; font-size: 0.85rem; font-weight: 600; color: #475569;">Room Type</label>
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

            <div style="display:flex; align-items:center; gap:0.5rem; margin-top:1rem;">
                <input type="checkbox" name="housekeeping" id="housekeeping" checked value="Clean">
                <label for="housekeeping" style="font-size:0.9rem; margin:0; cursor:pointer;">Room Ready (Clean)</label>
            </div>
            
            <button type="submit" style="background-color: #0288d1; border: none; color: white; width: 100%; padding: 12px; border-radius: 6px; font-weight: bold; margin-top: 1.5rem; cursor: pointer; font-size:1rem;">
                Create New Room
            </button>
        </form>

        <div class="summary-panel">
            <h3 style="margin-top: 0; margin-bottom:1.5rem;">Room List</h3>
            <div id="room-list-container">
                <%
                    if (allRooms == null || allRooms.isEmpty()) {
                %>
                    <div class="empty-message">No Room, Please Insert New Room.</div>
                <%
                    } else {
                        for (Room r : allRooms) {
                %>
                    <div class="room-item-row">
                        <div class="room-info">
                            <h5>Room <%= r.getRoomNo() %> - <%= r.getRoomType() %></h5>
                            <span>RM <%= String.format("%.2f", r.getPricePerNight()) %>/night | Status: <%= r.getStatus() %> | <%= r.getHousekeeping() %></span>
                        </div>
                        <a href="RoomManagement.jsp?action=delete&roomNo=<%= r.getRoomNo() %>" class="btn-delete" onclick="return confirm('Confirm To Delete This Room? <%= r.getRoomNo() %>?')">
                            Delete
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
        function setRoomType(el, typeName) {
            document.querySelectorAll('.room-card').forEach(c => c.classList.remove('selected'));
            el.classList.add('selected');
            document.getElementById('selected-room-type').value = typeName;
        }

        function validateForm() {
            const roomNo = document.getElementById('room-number').value.trim();
            const price = document.getElementById('room-price').value.trim();
            if(roomNo === "" || price === "") {
                alert("Please Insert All Detail!!!");
                return false;
            }
            return true;
        }
    </script>

</body>
</html>