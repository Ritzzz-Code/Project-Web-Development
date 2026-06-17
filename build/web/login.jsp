<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Raia Hotel - Sign In</title>
    <style>
        :root {
            --bg-color: #f8fafc;
            --surface: #ffffff;
            --text-main: #0f172a;
            --text-muted: #64748b;
            --border-color: #e2e8f0;
            --accent-blue: #2563eb;
            --gradient-start: #8ba2be;
            --gradient-end: #d6b3a1;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background-color: var(--bg-color);
            color: var(--text-main);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            padding: 2rem 1rem;
        }
        .brand-header { text-align: center; margin-bottom: 2rem; }
        .brand-title {
            font-family: "Georgia", serif;
            font-size: 2.75rem;
            font-weight: 500;
            color: var(--text-main);
            text-decoration: none;
            display: block;
            margin-bottom: 0.25rem;
        }
        .brand-subtitle { font-size: 0.95rem; color: var(--text-muted); }

        /* ── Flash Messages ── */
        .alert {
            width: 100%;
            max-width: 480px;
            padding: 0.85rem 1.25rem;
            border-radius: 12px;
            font-size: 0.9rem;
            font-weight: 500;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.6rem;
        }
        .alert-error   { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }
        .alert-success { background: #f0fdf4; color: #166534; border: 1px solid #bbf7d0; }

        .auth-card {
            background-color: var(--surface);
            width: 100%;
            max-width: 480px;
            border-radius: 28px;
            padding: 3rem 2.5rem;
            box-shadow: 0 10px 40px rgba(15, 23, 42, 0.03);
            border: 1px solid #f1f5f9;
        }
        .card-title {
            text-align: center;
            font-family: "Georgia", serif;
            font-size: 2rem;
            font-weight: 500;
            margin-bottom: 2rem;
        }
        .form-group { margin-bottom: 1.5rem; }
        .form-label { display: block; font-size: 0.9rem; font-weight: 600; margin-bottom: 0.6rem; }
        .input-wrapper { position: relative; display: flex; align-items: center; }
        .input-icon {
            position: absolute;
            left: 1rem;
            width: 20px; height: 20px;
            color: var(--text-muted);
            pointer-events: none;
        }
        .input-control {
            width: 100%;
            padding: 1rem 1rem 1rem 3rem;
            border: 1px solid var(--border-color);
            border-radius: 14px;
            background-color: #f8fafc;
            font-size: 0.95rem;
            outline: none;
            transition: all 0.2s;
        }
        .input-control.password-field { padding-right: 3rem; }
        .input-control:focus { border-color: #94a3b8; background-color: var(--surface); }
        .password-toggle {
            position: absolute; right: 1rem; cursor: pointer;
            width: 20px; height: 20px; color: var(--text-muted);
        }
        .form-options {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            font-size: 0.9rem;
        }
        .remember-me { display: flex; align-items: center; gap: 0.5rem; cursor: pointer; font-weight: 500; }
        .remember-me input { width: 16px; height: 16px; cursor: pointer; }
        .forgot-link { color: #3b82f6; text-decoration: none; font-weight: 500; }
        .btn-submit {
            width: 100%; padding: 1.1rem; border: none; border-radius: 16px;
            font-size: 1rem; font-weight: 600; color: white; cursor: pointer;
            background: linear-gradient(135deg, var(--gradient-start) 0%, var(--gradient-end) 100%);
            box-shadow: 0 4px 15px rgba(139, 162, 190, 0.2);
            transition: opacity 0.2s;
            margin-bottom: 1.5rem;
        }
        .btn-submit:hover { opacity: 0.92; }
        .switch-auth { text-align: center; font-size: 0.9rem; color: var(--text-muted); }
        .switch-auth a { color: #3b82f6; text-decoration: none; font-weight: 500; }
        .back-home {
            margin-top: 2rem; text-decoration: none; color: var(--text-muted);
            font-size: 0.9rem; font-weight: 500; transition: color 0.2s;
        }
        .back-home:hover { color: var(--text-main); }
    </style>
</head>
<body>

    <div class="brand-header">
        <a href="index.html" class="brand-title">Raia Hotel</a>
        <div class="brand-subtitle">Welcome back</div>
    </div>

    <%-- BUG FIX: Show flash messages based on URL parameters --%>
    <% String error = request.getParameter("error"); %>
    <% String status = request.getParameter("status"); %>

    <% if ("invalid".equals(error)) { %>
        <div class="alert alert-error">
            <svg width="16" height="16" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
            Invalid email or password. Please try again.
        </div>
    <% } %>

    <% if ("registered".equals(status)) { %>
        <div class="alert alert-success">
            <svg width="16" height="16" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
            Account created successfully! Please sign in.
        </div>
    <% } %>

    <div class="auth-card">
        <h2 class="card-title">Sign In</h2>

        <form action="LoginServlet" method="POST">
            <div class="form-group">
                <label class="form-label">Email Address</label>
                <div class="input-wrapper">
                    <svg class="input-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"/></svg>
                    <input type="email" name="email" class="input-control" placeholder="your.email@example.com" required>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label">Password</label>
                <div class="input-wrapper">
                    <svg class="input-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/></svg>
                    <input type="password" id="passwordField" name="password" class="input-control password-field" placeholder="Enter your password" required>
                    <svg class="password-toggle" id="passwordToggle" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/></svg>
                </div>
            </div>

            <div class="form-options">
                <label class="remember-me">
                    <input type="checkbox" name="rememberMe"> Remember me
                </label>
                <a href="#" class="forgot-link">Forgot password?</a>
            </div>

            <button type="submit" class="btn-submit">Sign In</button>

            <div class="switch-auth">
                Don't have an account? <a href="register.jsp">Create Account</a>
            </div>
        </form>
    </div>

    <a href="index.html" class="back-home">← Back to Home</a>

    <script>
        const toggleBtn = document.getElementById('passwordToggle');
        const passField = document.getElementById('passwordField');
        toggleBtn.addEventListener('click', function () {
            const type = passField.getAttribute('type') === 'password' ? 'text' : 'password';
            passField.setAttribute('type', type);
        });
    </script>
</body>
</html>
