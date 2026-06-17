package com.lab.model;

import java.text.SimpleDateFormat;
import java.util.Date;

public class RoomReport {

    private String reportId;
    private String roomNumber;
    private String category;
    private String priority;
    private String description;
    private String status;
    private String reportedDate;

    public RoomReport(String roomNumber, String category, String priority, String description) {
        this.reportId = "#RPT-" + (int) (Math.random() * 9000 + 1000);
        this.reportedDate = new SimpleDateFormat("dd/MM/yyyy").format(new Date());
        this.roomNumber = roomNumber;
        this.category = category;
        this.priority = priority;
        this.description = description;
        this.status = "Pending";
    }

    public String getReportId() { return reportId; }
    public String getRoomNumber() { return roomNumber; }
    public String getCategory() { return category; }
    public String getPriority() { return priority; }
    public String getDescription() { return description; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getReportedDate() { return reportedDate; }
    
    public void setReportId(String reportId) { this.reportId = reportId; }
public void setReportedDate(String reportedDate) { this.reportedDate = reportedDate; }
}
