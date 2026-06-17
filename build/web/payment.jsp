<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.lab.model.User"%>
<%
    // Session guard
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Pull booking details stored by booking.jsp
    String bookingId = (String) session.getAttribute("lastBookingId");
    String roomType = (String) session.getAttribute("lastBookingRoom");
    String checkIn = (String) session.getAttribute("lastCheckIn");
    String checkOut = (String) session.getAttribute("lastCheckOut");
    Object totalObj = session.getAttribute("lastBookingTotal");
    Object nightsObj = session.getAttribute("lastNights");

    double totalCost = (totalObj instanceof Double) ? (Double) totalObj : 0.0;
    long nights = (nightsObj instanceof Long) ? (Long) nightsObj : 0L;

    // Fallback if someone lands here directly without booking
    if (bookingId == null) {
        bookingId = "N/A";
    }
    if (roomType == null) {
        roomType = "N/A";
    }
    if (checkIn == null) {
        checkIn = "N/A";
    }
    if (checkOut == null) {
        checkOut = "N/A";
    }

    // Build totalSen (amount in sen for ToyyibPay — multiply RM by 100)
    long totalSen = Math.round(totalCost * 100);
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Payment - Raia Hotel</title>
        <style>
            :root {
                --primary-color: #bfa393;
                --primary-hover: #aa8f80;
                --text-main:  #0f172a;
                --text-muted: #64748b;
                --bg-color:   #fdfbf7;
                --card-bg:    #ffffff;
                --border-color: #e2e8f0;
                --accent-blue:  #2563eb;
                --green: #166534;
                --max-width: 820px;
            }
            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
            }
            body {
                font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
                background-color: var(--bg-color);
                color: var(--text-main);
                min-height: 100vh;
            }

            /* ── Navbar ── */
            .navbar {
                width: 100%;
                max-width: 1200px;
                margin: 0 auto;
                padding: 1.5rem 2rem;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .logo {
                font-family: "Georgia", serif;
                font-size: 1.75rem;
                font-weight: 500;
                text-decoration: none;
                color: var(--text-main);
            }
            .nav-menu {
                display: flex;
                align-items: center;
                gap: 2rem;
                list-style: none;
            }
            .nav-item {
                text-decoration: none;
                color: var(--text-main);
                font-weight: 500;
                font-size: 0.95rem;
                transition: color 0.2s;
            }
            .nav-item:hover {
                color: var(--accent-blue);
            }
            .nav-right {
                display: flex;
                align-items: center;
                gap: 1.25rem;
                font-size: 0.9rem;
            }
            .logout-link {
                text-decoration: none;
                color: #ef4444;
                font-weight: 500;
            }
            .logout-link:hover {
                text-decoration: underline;
            }

            /* ── Layout ── */
            .page-wrap {
                max-width: var(--max-width);
                margin: 0 auto;
                padding: 2rem 1.5rem 5rem;
            }
            .page-title    {
                font-family: "Georgia", serif;
                font-size: 2rem;
                font-weight: 500;
                margin-bottom: 0.35rem;
            }
            .page-subtitle {
                color: var(--text-muted);
                font-size: 0.95rem;
                margin-bottom: 2rem;
            }

            /* ── Booking Summary Card ── */
            .summary-card {
                background: var(--card-bg);
                border: 1px solid var(--border-color);
                border-radius: 20px;
                padding: 2rem;
                margin-bottom: 1.5rem;
                box-shadow: 0 4px 20px rgba(15,23,42,0.03);
            }
            .summary-header {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                margin-bottom: 1.5rem;
                padding-bottom: 1rem;
                border-bottom: 1px solid var(--border-color);
            }
            .summary-header h2 {
                font-size: 1.1rem;
                font-weight: 600;
            }
            .booking-ref-badge {
                background: #e0f2fe;
                color: #0369a1;
                font-family: monospace;
                font-size: 0.85rem;
                font-weight: 700;
                padding: 0.3rem 0.75rem;
                border-radius: 8px;
            }

            .detail-grid {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 1.25rem;
            }
            .detail-item {
            }
            .detail-label {
                font-size: 0.78rem;
                font-weight: 600;
                color: var(--text-muted);
                text-transform: uppercase;
                letter-spacing: 0.05em;
                margin-bottom: 0.3rem;
            }
            .detail-value {
                font-size: 1rem;
                font-weight: 600;
                color: var(--text-main);
            }
            .detail-value.room {
                color: var(--accent-blue);
            }

            /* ── Divider ── */
            .divider {
                border: none;
                border-top: 1px solid var(--border-color);
                margin: 1.5rem 0;
            }

            /* ── Total Row ── */
            .total-row {
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .total-label {
                font-size: 1rem;
                font-weight: 600;
            }
            .total-amount {
                font-size: 1.75rem;
                font-weight: 800;
                color: var(--green);
            }

            /* ── Guest Info ── */
            .guest-card {
                background: #f8fafc;
                border: 1px solid var(--border-color);
                border-radius: 16px;
                padding: 1.25rem 1.5rem;
                margin-bottom: 1.5rem;
                display: flex;
                align-items: center;
                gap: 1rem;
            }
            .guest-avatar {
                width: 44px;
                height: 44px;
                border-radius: 50%;
                background: var(--primary-color);
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.1rem;
                font-weight: 700;
                color: white;
                flex-shrink: 0;
            }
            .guest-name  {
                font-weight: 600;
                font-size: 0.95rem;
            }
            .guest-email {
                font-size: 0.82rem;
                color: var(--text-muted);
                margin-top: 0.15rem;
            }

            /* ── Pay Button ── */
            .btn-pay {
                width: 100%;
                padding: 1.1rem;
                background: var(--green);
                color: white;
                border: none;
                border-radius: 14px;
                font-size: 1.05rem;
                font-weight: 700;
                cursor: pointer;
                transition: background 0.2s;
                box-shadow: 0 4px 16px rgba(22,101,52,0.25);
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.5rem;
            }
            .btn-pay:hover {
                background: #14532d;
            }
            .btn-pay:disabled {
                opacity: 0.6;
                cursor: not-allowed;
            }

            .back-link {
                display: block;
                text-align: center;
                margin-top: 1rem;
                color: var(--text-muted);
                font-size: 0.88rem;
                text-decoration: none;
            }
            .back-link:hover {
                color: var(--text-main);
                text-decoration: underline;
            }

            /* ── Loading spinner ── */
            .spinner {
                width: 18px;
                height: 18px;
                border: 2.5px solid rgba(255,255,255,0.4);
                border-top-color: white;
                border-radius: 50%;
                animation: spin 0.7s linear infinite;
                display: none;
            }
            @keyframes spin {
                to {
                    transform: rotate(360deg);
                }
            }

            /* ── Security note ── */
            .secure-note {
                text-align: center;
                font-size: 0.78rem;
                color: var(--text-muted);
                margin-top: 1rem;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.4rem;
            }

            @media (max-width: 600px) {
                .detail-grid {
                    grid-template-columns: 1fr;
                }
                .summary-header {
                    flex-direction: column;
                    gap: 0.75rem;
                }
            }
        </style>
    </head>
    <body>

        <header style="border-bottom: 1px solid var(--border-color); background: white;">
            <nav class="navbar">
                <a href="index.html" class="logo">Raia Hotel</a>
                <ul class="nav-menu">
                    <li><a href="index.html"   class="nav-item">Home</a></li>
                    <li><a href="booking.jsp"  class="nav-item">My Bookings</a></li>
                    <li><a href="CreateReport.jsp" class="nav-item">Report Issue</a></li>
                </ul>
                <div class="nav-right">
                    Welcome, <strong><%= currentUser.getName()%></strong>
                    <a href="LogoutServlet" class="logout-link">Logout</a>
                </div>
            </nav>
        </header>

        <div class="page-wrap">
            <h1 class="page-title">Complete Payment</h1>
            <p class="page-subtitle">Review your booking details before proceeding</p>

            <%-- ── Guest Card ── --%>
            <div class="guest-card">
                <%
                    // Sediakan huruf default sekiranya nama kosong
                    String firstLetter = "U";
                    String fullName = "User";

                    if (currentUser != null && currentUser.getName() != null && !currentUser.getName().trim().isEmpty()) {
                        fullName = currentUser.getName();
                        firstLetter = fullName.trim().substring(0, 1).toUpperCase();
                    }
                %>

                <div class="guest-avatar"><%= firstLetter%></div>
                <div>
                    <div class="guest-name"><%= fullName%></div>
                    <div class="guest-email"><%= currentUser != null ? currentUser.getEmail() : ""%></div>
                </div>
            </div>

            <%-- ── Booking Summary Card ── --%>
            <div class="summary-card">
                <div class="summary-header">
                    <h2>Booking Summary</h2>
                    <span class="booking-ref-badge"><%= bookingId%></span>
                </div>

                <div class="detail-grid">
                    <div class="detail-item">
                        <div class="detail-label">Room Type</div>
                        <div class="detail-value room"><%= roomType%></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Hotel</div>
                        <div class="detail-value">Raia Hotel</div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Check-In</div>
                        <div class="detail-value"><%= checkIn%></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Check-Out</div>
                        <div class="detail-value"><%= checkOut%></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Duration</div>
                        <div class="detail-value"><%= nights%> night<%= nights != 1 ? "s" : ""%></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Guest Name</div>
                        <div class="detail-value"><%= currentUser.getName()%></div>
                    </div>
                </div>

                <hr class="divider">

                <div class="total-row">
                    <span class="total-label">Total Amount</span>
                    <span class="total-amount">RM <%= String.format("%.2f", totalCost)%></span>
                </div>
            </div>

            <%-- ── Pay Button ── --%>
            <button class="btn-pay" id="payBtn" onclick="initiatePayment()">
                <span id="payText">Pay RM <%= String.format("%.2f", totalCost)%> via ToyyibPay</span>
                <div class="spinner" id="paySpinner"></div>
            </button>

            <a href="booking.jsp" class="back-link">← Go back to My Bookings</a>

            <div class="secure-note">
                🔒 Payments are securely processed via ToyyibPay
            </div>
        </div>

        <script>
            function initiatePayment() {
                var btn = document.getElementById('payBtn');
                var txt = document.getElementById('payText');
                var spinner = document.getElementById('paySpinner');

                btn.disabled = true;
                txt.textContent = 'Processing…';
                spinner.style.display = 'block';

                // Post orderId and totalSen as plain form params (no JSON)
                var params = new URLSearchParams();
                params.append('orderId', '<%= bookingId%>');
                params.append('totalSen', '<%= totalSen%>');

                fetch('api/create-payment', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                    body: params.toString()
                })
                        .then(function (res) {
                            return res.json();
                        })
                        .then(function (data) {
                            if (data.paymentUrl) {
                                window.location.href = data.paymentUrl;
                            } else {
                                alert('Payment error: ' + (data.error || 'Unknown error'));
                                btn.disabled = false;
                                txt.textContent = 'Pay RM <%= String.format("%.2f", totalCost)%> via ToyyibPay';
                                spinner.style.display = 'none';
                            }
                        })
                        .catch(function (err) {
                            alert('Could not connect to payment server. Please try again.');
                            btn.disabled = false;
                            txt.textContent = 'Pay RM <%= String.format("%.2f", totalCost)%> via ToyyibPay';
                            spinner.style.display = 'none';
                        });
            }
        </script>

    </body>
</html>
