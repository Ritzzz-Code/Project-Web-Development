package com.lab.dao;

import com.lab.model.RoomReport;
import com.lab.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class RoomReportDAO {

    // 1. SIMPAN ADUAN BARU KE DATABASE (Sudah ada sebelum ini)
    public boolean createReport(RoomReport report) {
        String query = "INSERT INTO room_reports (roomNumber, category, priority, description, status) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, report.getRoomNumber());
            ps.setString(2, report.getCategory());
            ps.setString(3, report.getPriority());
            ps.setString(4, report.getDescription());
            ps.setString(5, report.getStatus());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 2. AMBIL SEMUA REKOD ADUAN DARI DATABASE (Sudah ada sebelum ini)
   public List<RoomReport> getAllReports() {
        List<RoomReport> list = new ArrayList<>();
        String query = "SELECT * FROM room_reports ORDER BY reportedDate DESC";
      
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                RoomReport r = new RoomReport(
                  rs.getString("roomNumber"),
                    rs.getString("category"),
                    rs.getString("priority"),
                    rs.getString("description")
                );
                r.setReportId("#RPT-" + rs.getInt("reportId"));
                r.setStatus(rs.getString("status"));
                if (rs.getTimestamp("reportedDate") != null) {
                    r.setReportedDate(new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(rs.getTimestamp("reportedDate")));
                }
               list.add(r);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
       
    
   }
    // ─── TAMBAH DUA FUNGSI BARU DI BAWAH INI ───

    // 3. KEMASKINI STATUS ADUAN DALAM DATABASE
    public boolean updateReportStatus(int reportId, String newStatus) {
        String query = "UPDATE room_reports SET status = ? WHERE reportId = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, newStatus);
            ps.setInt(2, reportId);
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 4. PADAM ADUAN DARI DATABASE
    public boolean deleteReport(int reportId) {
        String query = "DELETE FROM room_reports WHERE reportId = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, reportId);
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}