package com.lab.model;

import java.time.LocalDate;

public class Booking {

    private String    bookingId;
    private String    userEmail;
    private String    hotelName;
    private String    roomType;
    private String    roomNo;     // Ditambah untuk menyokong penetapan bilik fizikal
    private LocalDate checkInDate;
    private LocalDate checkOutDate;
    private double    totalCost;
    private String    mealPlan;   

    public Booking() {}

    public Booking(String bookingId, String userEmail, String hotelName,
                   String roomType, LocalDate checkInDate, LocalDate checkOutDate,
                   double totalCost) {
        this.bookingId    = bookingId;
        this.userEmail    = userEmail;
        this.hotelName    = hotelName;
        this.roomType     = roomType;
        this.checkInDate  = checkInDate;
        this.checkOutDate = checkOutDate;
        this.totalCost    = totalCost;
        this.mealPlan     = "Room Only";
        this.roomNo       = null;
    }

    // ── Getters & Setters ──
    public String    getBookingId()    { return bookingId; }
    public String    getUserEmail()    { return userEmail; }
    public String    getHotelName()    { return hotelName; }
    public String    getRoomType()     { return roomType; }
    public String    getRoomNo()       { return roomNo; }
    public void      setRoomNo(String roomNo) { this.roomNo = roomNo; }
    public LocalDate getCheckInDate()  { return checkInDate; }
    public LocalDate getCheckOutDate() { return checkOutDate; }
    public double    getTotalCost()    { return totalCost; }
    public String    getMealPlan()     { return mealPlan; }

    public void setBookingId(String bookingId)       { this.bookingId    = bookingId; }
    public void setUserEmail(String userEmail)       { this.userEmail    = userEmail; }
    public void setHotelName(String hotelName)       { this.hotelName    = hotelName; }
    public void setRoomType(String roomType)         { this.roomType     = roomType; }
    public void setCheckInDate(LocalDate checkInDate){ this.checkInDate  = checkInDate; }
    public void setCheckOutDate(LocalDate d)         { this.checkOutDate = d; }
    public void setTotalCost(double totalCost)       { this.totalCost    = totalCost; }
    public void setMealPlan(String mealPlan)         { this.mealPlan     = mealPlan; }
}