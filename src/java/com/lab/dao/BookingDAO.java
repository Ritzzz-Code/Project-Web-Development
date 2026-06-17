package com.lab.dao;

import com.lab.model.Booking;
import com.lab.model.GuestDetails;
import com.lab.util.DBConnection;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    // ── Menambah Rekod Tempahan Baru ─────────────────────────────────────────
    public boolean createBooking(Booking booking) {
        String query = "INSERT INTO bookings (booking_id, user_email, hotel_name, room_type, " +
                       "check_in, check_out, total_cost, meal_plan, room_no) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NULL)";
        Connection conn = DBConnection.getConnection();
        if (conn == null) return false;
        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, booking.getBookingId());
            ps.setString(2, booking.getUserEmail());
            ps.setString(3, booking.getHotelName());
            ps.setString(4, booking.getRoomType());
            ps.setDate(5,   Date.valueOf(booking.getCheckInDate()));
            ps.setDate(6,   Date.valueOf(booking.getCheckOutDate()));
            ps.setDouble(7, booking.getTotalCost());
            ps.setString(8, booking.getMealPlan() != null ? booking.getMealPlan() : "Room Only");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            try { conn.close(); } catch (Exception ignored) {}
        }
    }

    // ── Menyimpan Maklumat Hubungan Tetamu ───────────────────────────────────
    public boolean saveGuestDetails(GuestDetails gd) {
        String query = "INSERT INTO guest_details (booking_id, num_adults, num_children, " +
                       "special_requests, meal_plan, first_name, last_name, contact_email, phone) " +
                       "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = DBConnection.getConnection();
        if (conn == null) return false;
        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, gd.getBookingId());
            ps.setInt(2,    gd.getNumAdults());
            ps.setInt(3,    gd.getNumChildren());
            ps.setString(4, gd.getSpecialRequests());
            ps.setString(5, gd.getMealPlan());
            ps.setString(6, gd.getFirstName());
            ps.setString(7, gd.getLastName());
            ps.setString(8, gd.getContactEmail());
            ps.setString(9, gd.getPhone());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            try { conn.close(); } catch (Exception ignored) {}
        }
    }

    // ── Mendapatkan Rekod Tempahan Spesifik Pengguna (Customer View) ──────────
    public List<Booking> getBookingsByUser(String email) {
        List<Booking> list = new ArrayList<>();
        String query = "SELECT * FROM bookings WHERE user_email = ? ORDER BY check_in DESC";
        Connection conn = DBConnection.getConnection();
        if (conn == null) return list;
        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Booking b = new Booking(
                    rs.getString("booking_id"),
                    rs.getString("user_email"),
                    rs.getString("hotel_name"),
                    rs.getString("room_type"),
                    rs.getDate("check_in").toLocalDate(),
                    rs.getDate("check_out").toLocalDate(),
                    rs.getDouble("total_cost")
                );
                b.setMealPlan(rs.getString("meal_plan"));
                b.setRoomNo(rs.getString("room_no")); // Baca nilai room_no dari DB
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { conn.close(); } catch (Exception ignored) {}
        }
        return list;
    }

    // ── Mendapatkan Semua Rekod Tempahan (Admin View) ────────────────────────
    public List<Booking> getAllBookings() {
        List<Booking> list = new ArrayList<>();
        String query = "SELECT * FROM bookings ORDER BY check_in DESC";
        Connection conn = DBConnection.getConnection();
        if (conn == null) return list;
        try (PreparedStatement ps = conn.prepareStatement(query); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Booking b = new Booking(
                    rs.getString("booking_id"),
                    rs.getString("user_email"),
                    rs.getString("hotel_name"),
                    rs.getString("room_type"),
                    rs.getDate("check_in").toLocalDate(),
                    rs.getDate("check_out").toLocalDate(),
                    rs.getDouble("total_cost")
                );
                b.setMealPlan(rs.getString("meal_plan"));
                b.setRoomNo(rs.getString("room_no"));
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { conn.close(); } catch (Exception ignored) {}
        }
        return list;
    }

    // ── Mencari Bilik Fizikal yang Bersih & Sedia (Filter Kategori) ───────────
    public List<String> getAvailableRoomsByType(String roomType) {
        List<String> roomNumbers = new ArrayList<>();
        String query = "SELECT room_no FROM rooms WHERE room_type = ? AND status = 'Available' AND housekeeping = 'Clean'";
        Connection conn = DBConnection.getConnection();
        if (conn == null) return roomNumbers;
        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, roomType);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    roomNumbers.add(rs.getString("room_no"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { conn.close(); } catch (Exception ignored) {}
        }
        return roomNumbers;
    }

    // ── Kemaskini Pemberian Bilik oleh Admin/Staff ───────────────────────────
    public boolean assignRoomToBooking(String bookingId, String roomNo) {
        String query = "UPDATE bookings SET room_no = ? WHERE booking_id = ?";
        Connection conn = DBConnection.getConnection();
        if (conn == null) return false;
        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, roomNo);
            ps.setString(2, bookingId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            try { conn.close(); } catch (Exception ignored) {}
        }
    }

    // ── Semakan Kapasiti Bilik Maksimum Sebelum Tempahan Dibuat ──────────────
    public boolean isRoomAvailable(String roomType, LocalDate checkIn, LocalDate checkOut) {
        String countTotalRoomsQuery = "SELECT COUNT(*) FROM rooms WHERE room_type = ?";
        String countBookedRoomsQuery = "SELECT COUNT(*) FROM bookings WHERE room_type = ? AND check_in < ? AND check_out > ?";
        Connection conn = DBConnection.getConnection();
        if (conn == null) return true;
        try {
            int totalRooms = 0, bookedRooms = 0;
            try (PreparedStatement ps1 = conn.prepareStatement(countTotalRoomsQuery)) {
                ps1.setString(1, roomType);
                try (ResultSet rs1 = ps1.executeQuery()) { if (rs1.next()) totalRooms = rs1.getInt(1); }
            }
            try (PreparedStatement ps2 = conn.prepareStatement(countBookedRoomsQuery)) {
                ps2.setString(1, roomType);
                ps2.setDate(2, Date.valueOf(checkOut));
                ps2.setDate(3, Date.valueOf(checkIn));
                try (ResultSet rs2 = ps2.executeQuery()) { if (rs2.next()) bookedRooms = rs2.getInt(1); }
            }
            return bookedRooms < totalRooms;
        } catch (SQLException e) {
            return true;
        } finally {
            try { conn.close(); } catch (Exception ignored) {}
        }
    }
}