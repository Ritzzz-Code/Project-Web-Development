package com.lab.controller;

import com.lab.dao.UserDAO;
import com.lab.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect GET requests to the login page
        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        UserDAO userDao = new UserDAO();
        User loggedInUser = userDao.loginUser(email, password);

        if (loggedInUser != null) {
            HttpSession session = request.getSession();
            session.setAttribute("currentUser", loggedInUser);

            // FIX: Route to pages that actually exist in the web/ folder
            if ("Admin".equals(loggedInUser.getRole()) || "Staff".equals(loggedInUser.getRole())) {
                response.sendRedirect("ReportManagement.jsp");
            } else {
                response.sendRedirect("booking.jsp");
            }
        } else {
            response.sendRedirect("login.jsp?error=invalid");
        }
    }

    @Override
    public String getServletInfo() {
        return "Login Servlet";
    }
}
