<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.lab.model.User" %>
<%
    // Capture ToyyibPay callback parameters
    String statusId      = request.getParameter("status_id");
    String billCode      = request.getParameter("billcode");
    String orderId       = request.getParameter("order_id");
    String transactionId = request.getParameter("transaction_id");

    // ToyyibPay statuses: 1 = Success, 2 = Pending, 3 = Fail
    boolean isSuccess = "1".equals(statusId);
    boolean isPending = "2".equals(statusId);
    boolean isFailed  = (!isSuccess && !isPending);

    String icon    = isSuccess ? "✅" : (isPending ? "⏳" : "❌");
    String title   = isSuccess ? "Payment Successful!" : (isPending ? "Payment Pending" : "Payment Failed");
    String message = isSuccess
        ? "Thank you! Your booking is confirmed. A confirmation will be sent to your email."
        : (isPending
            ? "Your payment is being processed. We will notify you once confirmed."
            : "Your payment could not be completed. Please try again or contact the front desk.");

    String bgAccent  = isSuccess ? "#f0fdf4" : (isPending ? "#fffbeb" : "#fef2f2");
    String textAccent= isSuccess ? "#166534" : (isPending ? "#92400e" : "#991b1b");
    String bdrAccent = isSuccess ? "#bbf7d0" : (isPending ? "#fde68a" : "#fecaca");

    // Read booking details from session
    User currentUser    = (User) session.getAttribute("currentUser");
    String bookingId    = (String) session.getAttribute("lastBookingId");
    String roomType     = (String) session.getAttribute("lastBookingRoom");
    Double bookingTotal = (Double) session.getAttribute("lastBookingTotal");
    String checkIn      = (String) session.getAttribute("lastCheckIn");
    String checkOut     = (String) session.getAttribute("lastCheckOut");

    String guestName = (currentUser != null) ? currentUser.getName() : "Guest";
    if (bookingId   == null) bookingId   = (orderId != null ? orderId : "N/A");
    if (roomType    == null) roomType    = "N/A";
    if (bookingTotal == null) bookingTotal = 0.0;

    // Clear booking session data after displaying receipt
    if (isSuccess) {
        session.removeAttribute("lastBookingId");
        session.removeAttribute("lastBookingTotal");
        session.removeAttribute("lastBookingRoom");
        session.removeAttribute("lastCheckIn");
        session.removeAttribute("lastCheckOut");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment Receipt - Raia Hotel</title>
    <style>
        :root {
            --bg-color:     #fdfbf7;
            --surface:      #ffffff;
            --text-main:    #0f172a;
            --text-muted:   #64748b;
            --border-color: #e2e8f0;
            --accent-blue:  #2563eb;
            --primary:      #bfa393;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background-color: var(--bg-color); color: var(--text-main);
            min-height: 100vh; display: flex; flex-direction: column;
            justify-content: center; align-items: center; padding: 2rem 1rem;
        }
        .brand-link {
            font-family: "Georgia", serif; font-size: 1.6rem; font-weight: 500;
            color: var(--text-main); text-decoration: none; margin-bottom: 1.5rem;
        }
        .receipt-card {
            background: var(--surface); width: 100%; max-width: 460px;
            border-radius: 24px; padding: 2.5rem 2rem;
            box-shadow: 0 10px 40px rgba(15,23,42,0.05);
            border: 1px solid var(--border-color); text-align: center;
        }
        .status-icon { font-size: 3rem; margin-bottom: 0.75rem; }
        .status-title { font-family: "Georgia", serif; font-size: 1.6rem; font-weight: 500; margin-bottom: 0.5rem; }
        .status-msg { color: var(--text-muted); font-size: 0.9rem; line-height: 1.5; margin-bottom: 1.75rem; }

        .details-box {
            background: <%= bgAccent %>; color: <%= textAccent %>;
            border: 1px solid <%= bdrAccent %>;
            border-radius: 12px; padding: 1.25rem; text-align: left; margin-bottom: 1.75rem;
        }
        .detail-row {
            display: flex; justify-content: space-between;
            align-items: center; font-size: 0.88rem; padding: 0.4rem 0;
        }
        .detail-row + .detail-row { border-top: 1px solid <%= bdrAccent %>; }
        .detail-label { font-weight: 600; opacity: 0.85; }
        .detail-value { font-family: monospace; font-size: 0.9rem; font-weight: 700; }

        .btn-home {
            display: block; width: 100%; background: var(--primary);
            color: white; text-decoration: none; padding: 1rem;
            border-radius: 12px; font-size: 1rem; font-weight: 600;
            transition: background 0.2s; margin-bottom: 1rem;
        }
        .btn-home:hover { background: #aa8f80; }
        .btn-print {
            background: none; border: 1.5px solid var(--border-color);
            color: var(--text-muted); width: 100%; padding: 0.85rem;
            border-radius: 12px; font-size: 0.9rem; cursor: pointer;
            transition: all 0.2s;
        }
        .btn-print:hover { border-color: var(--text-muted); color: var(--text-main); }

        @media print {
            body { background: white; }
            .receipt-card { box-shadow: none; }
            .btn-home, .btn-print { display: none; }
        }
    </style>
</head>
<body>

<a href="index.html" class="brand-link">Raia Hotel</a>

<div class="receipt-card">
    <div class="status-icon"><%= icon %></div>
    <h2 class="status-title"><%= title %></h2>
    <p class="status-msg"><%= message %></p>

    <div class="details-box">
        <div class="detail-row">
            <span class="detail-label">Guest Name</span>
            <span class="detail-value"><%= guestName %></span>
        </div>
        <div class="detail-row">
            <span class="detail-label">Booking ID</span>
            <span class="detail-value"><%= bookingId %></span>
        </div>
        <% if (!"N/A".equals(roomType)) { %>
        <div class="detail-row">
            <span class="detail-label">Room Type</span>
            <span class="detail-value"><%= roomType %></span>
        </div>
        <% } %>
        <% if (checkIn != null) { %>
        <div class="detail-row">
            <span class="detail-label">Check-In</span>
            <span class="detail-value"><%= checkIn %></span>
        </div>
        <div class="detail-row">
            <span class="detail-label">Check-Out</span>
            <span class="detail-value"><%= checkOut %></span>
        </div>
        <% } %>
        <div class="detail-row">
            <span class="detail-label">Total Paid</span>
            <span class="detail-value">RM <%= String.format("%.2f", bookingTotal) %></span>
        </div>
        <% if (transactionId != null) { %>
        <div class="detail-row">
            <span class="detail-label">Transaction ID</span>
            <span class="detail-value"><%= transactionId %></span>
        </div>
        <% } %>
    </div>

    <%-- BUG FIX: was linking to index.jsp which does not exist --%>
    <a href="index.html" class="btn-home">Return to Home</a>
    <button class="btn-print" onclick="window.print()">🖨 Print Receipt</button>
</div>

</body>
</html>
