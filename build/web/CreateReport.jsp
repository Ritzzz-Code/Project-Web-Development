<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.lab.model.User"%>
<%
    // Session guard: Make sure user is logged in
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    boolean isAdminOrStaff = "Admin".equals(currentUser.getRole()) || "Staff".equals(currentUser.getRole());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Report Issue - Raia Hotel</title>
    <style>
        :root {
            --bg:#f8fafc;
            --surface:#ffffff;
            --primary:#2563eb;
            --primary-hover:#1d4ed8;
            --text:#0f172a;
            --muted:#64748b;
            --border:#e2e8f0;
            --green:#166534;
            --green-light:#f0fdf4;
            --red:#991b1b;
            --red-light:#fef2f2;
            --max:1260px;
        }
        
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background: var(--bg);
            color: var(--text);
            min-height: 100vh;
        }

        /* ── Common Navbar ── */
        header {
            border-bottom: 1px solid var(--border);
            background: white;
        }
        .navbar {
            max-width: var(--max);
            margin: 0 auto;
            padding: 1.25rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .logo {
            font-family: Georgia, serif;
            font-size: 1.65rem;
            font-weight: 500;
            text-decoration: none;
            color: var(--text);
        }
        .nav-menu {
            display: flex;
            gap: 2rem;
            list-style: none;
        }
        .nav-item {
            text-decoration: none;
            color: var(--text);
            font-weight: 500;
            font-size: .93rem;
        }
        .nav-item:hover {
            color: var(--primary);
        }
        .nav-right {
            display: flex;
            align-items: center;
            gap: 1.2rem;
            font-size: .88rem;
        }
        .logout-link {
            color: #ef4444;
            font-weight: 600;
            text-decoration: none;
        }
        .logout-link:hover {
            text-decoration: underline;
        }

        /* ── Main Layout ── */
        .container {
            max-width: 680px;
            margin: 3rem auto;
            padding: 0 1.5rem;
        }
        
        .page-header {
            margin-bottom: 2rem;
            text-align: center;
        }
        
        .page-title {
            font-family: Georgia, serif;
            font-size: 2rem;
            font-weight: 500;
            margin-bottom: 0.5rem;
        }
        
        .page-sub {
            color: var(--muted);
            font-size: 0.95rem;
        }

        /* ── Report Card Form ── */
        .form-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 20px;
            padding: 2.5rem;
            box-shadow: 0 10px 30px rgba(15, 23, 42, 0.02);
        }
        
        .form-group {
            margin-bottom: 1.5rem;
        }
        
        .form-label {
            display: block;
            font-size: 0.85rem;
            font-weight: 700;
            color: var(--muted);
            text-transform: uppercase;
            letter-spacing: .05em;
            margin-bottom: 0.5rem;
        }
        
        .input-ctrl {
            width: 100%;
            padding: 0.85rem 1rem;
            border: 1.5px solid var(--border);
            border-radius: 12px;
            background: #f8fafc;
            font-size: 0.95rem;
            color: var(--text);
            outline: none;
            transition: all .2s;
        }
        
        .input-ctrl:focus {
            border-color: var(--primary);
            background: white;
            box-shadow: 0 0 0 4px rgba(37, 99, 235, 0.1);
        }
        
        select.input-ctrl {
            cursor: pointer;
        }
        
        textarea.input-ctrl {
            resize: vertical;
            min-height: 120px;
        }

        /* ── Buttons ── */
        .btn-group {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
        }
        
        .btn-submit {
            flex: 2;
            padding: 1rem;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 0.95rem;
            font-weight: 700;
            cursor: pointer;
            transition: background 0.2s;
            text-align: center;
        }
        
        .btn-submit:hover {
            background: var(--primary-hover);
        }
        
        .btn-cancel {
            flex: 1;
            padding: 1rem;
            background: white;
            color: var(--text);
            border: 1.5px solid var(--border);
            border-radius: 12px;
            font-size: 0.93rem;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: all 0.2s;
        }
        
        .btn-cancel:hover {
            border-color: #cbd5e1;
            background: #f8fafc;
        }

        /* ── Status Alerts ── */
        .alert {
            padding: 1rem 1.25rem;
            border-radius: 12px;
            margin-bottom: 1.5rem;
            font-size: 0.9rem;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .alert-success {
            background: var(--green-light);
            color: var(--green);
            border: 1px solid #bbf7d0;
        }
        .alert-error {
            background: var(--red-light);
            color: var(--red);
            border: 1px solid #fecaca;
        }
    </style>
</head>
<body>

    <header>
        <nav class="navbar">
            <a href="index.html" class="logo">Raia Hotel</a>
            <ul class="nav-menu">
                <% if (isAdminOrStaff) { %>
                    <li><a href="index.html" class="nav-item">Home</a></li>
                    <li><a href="booking.jsp" class="nav-item">Bookings</a></li>
                    <li><a href="ReportManagement.jsp" class="nav-item" style="color: var(--primary);">Reports</a></li>
                    <li><a href="RoomReportManagement.jsp" class="nav-item">Room Status</a></li>
                <% } else { %>
                    <li><a href="booking.jsp" class="nav-item">My Bookings</a></li>
                    <li><a href="CreateReport.jsp" class="nav-item" style="color: var(--primary);">Report Issue</a></li>
                <% } %>
            </ul>
            <div class="nav-right">
                Welcome, <strong><%= currentUser.getName() %></strong>
                <span style="color: var(--muted); font-size: 0.8rem;">(<%= currentUser.getRole() %>)</span>
                <a href="LogoutServlet" class="logout-link">Logout</a>
            </div>
        </nav>
    </header>

    <div class="container">
        <div class="page-header">
            <h1 class="page-title">Report a Room Issue</h1>
            <p class="page-sub">Please specify details regarding any maintenance, cleanup, or room problems.</p>
        </div>

        <% if ("success".equals(request.getParameter("status"))) { %>
            <div class="alert alert-success">
                <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M5 13l4 4L19 7"/></svg>
                Your issue report has been recorded successfully.
            </div>
        <% } else if ("error".equals(request.getParameter("status"))) { %>
            <div class="alert alert-error">
                <svg width="18" height="18" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
                Failed to save your report. Please fill all fields accurately.
            </div>
        <% } %>

        <div class="form-card">
            <form action="SubmitReportServlet" method="POST">
                
                <div class="form-group">
                    <label class="form-label" for="roomNumber">Room Number *</label>
                    <input type="text" name="roomNumber" id="roomNumber" class="input-ctrl" 
                           placeholder="e.g., 101, 204" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="category">Category *</label>
                    <select name="category" id="category" class="input-ctrl" required>
                        <option value="" disabled selected>-- Select Issue Category --</option>
                        <option value="Plumbing">Plumbing (Leakage, Taps, Toilet)</option>
                        <option value="Electrical">Electrical (Lights, Power Socket, Switches)</option>
                        <option value="Air Conditioning">Air Conditioning (Not cooling, Noise)</option>
                        <option value="Housekeeping">Housekeeping (Cleaning, Linens, Trash)</option>
                        <option value="Furniture">Furniture &amp; Fixtures (Bed, Door, Window Lock)</option>
                        <option value="Other">Other Issues</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label" for="priority">Priority Tier *</label>
                    <select name="priority" id="priority" class="input-ctrl" required>
                        <option value="Low">Low (General fix, non-urgent)</option>
                        <option value="Medium" selected>Medium (Standard request)</option>
                        <option value="High">High (Urgent intervention required)</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label" for="description">Detailed Description *</label>
                    <textarea name="description" id="description" class="input-ctrl" 
                              placeholder="Please describe the problem clearly so our staff can assist immediately..." required></textarea>
                </div>

                <div class="btn-group">
                    <button type="submit" class="btn-submit">Submit Issue Report</button>
                    
                    <% if (isAdminOrStaff) { %>
                        <a href="ReportManagement.jsp" class="btn-cancel">Cancel</a>
                    <% } else { %>
                        <a href="booking.jsp" class="btn-cancel">Cancel</a>
                    <% } %>
                </div>
                
            </form>
        </div>
    </div>

</body>
</html>