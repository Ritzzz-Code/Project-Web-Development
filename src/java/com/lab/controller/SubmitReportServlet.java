package com.lab.controller;

import com.lab.model.RoomReport;
import com.lab.dao.RoomReportDAO; // IMPORT DAO BARU
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;  
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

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

        // Membina objek entiti laporan
        RoomReport newReport = new RoomReport(roomNumber, category, priority, description);

        // Panggil DAO untuk simpan terus ke jadual `room_reports` MySQL
        RoomReportDAO reportDao = new RoomReportDAO();
        boolean isSaved = reportDao.createReport(newReport);

        if (isSaved) {
            // Berjaya simpan, hantar ke halaman status pengurusan aduan
            response.sendRedirect("RoomReportManagement.jsp");
        } else {
            // Jika gagal, kembali ke borang bersama parameter ralat
            response.sendRedirect("CreateReport.jsp?error=dbsavefailed");
        }
    }
}