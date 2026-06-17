package com.lab.controller;

import com.lab.model.RoomReport;  // FIX: was wrongly importing com.model.RoomReport
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;  
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "SubmitReportServlet", urlPatterns = {"/SubmitReportServlet"})
public class SubmitReportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("CreateReport.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String roomNumber = request.getParameter("roomNumber");
        String category = request.getParameter("issueCategory");
        String priority = request.getParameter("priority");
        String description = request.getParameter("description");

        RoomReport newReport = new RoomReport(roomNumber, category, priority, description);

        HttpSession session = request.getSession();
        @SuppressWarnings("unchecked")
        List<RoomReport> reportList = (List<RoomReport>) session.getAttribute("reportList");

        if (reportList == null) {
            reportList = new ArrayList<>();
        }

        reportList.add(newReport);
        session.setAttribute("reportList", reportList);

        response.sendRedirect("ReportManagement.jsp");
    }

    @Override
    public String getServletInfo() {
        return "Submit Report Servlet";
    }
}
