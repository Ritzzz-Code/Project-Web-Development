/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.lab.model;

/**
 *
 * @author radil
 */
public class Room {
    private String roomNo;
    private String roomType;
    private double pricePerNight;
    private String status;
    private String housekeeping;

    // Constructor Empty
    public Room() {}

    // Constructor Full
    public Room(String roomNo, String roomType, double pricePerNight, String status, String housekeeping) {
        this.roomNo = roomNo;
        this.roomType = roomType;
        this.pricePerNight = pricePerNight;
        this.status = status;
        this.housekeeping = housekeeping;
    }

    // Getter dan Setter
    public String getRoomNo() { return roomNo; }
    public void setRoomNo(String roomNo) { this.roomNo = roomNo; }

    public String getRoomType() { return roomType; }
    public void setRoomType(String roomType) { this.roomType = roomType; }

    public double getPricePerNight() { return pricePerNight; }
    public void setPricePerNight(double pricePerNight) { this.pricePerNight = pricePerNight; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getHousekeeping() { return housekeeping; }
    public void setHousekeeping(String housekeeping) { this.housekeeping = housekeeping; }
}
