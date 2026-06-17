package com.lab.model;

public class GuestDetails {

    private int    id;
    private String bookingId;
    private int    numAdults;
    private int    numChildren;
    private String specialRequests;
    private String mealPlan;
    // New contact fields
    private String firstName;
    private String lastName;
    private String contactEmail;
    private String phone;

    public GuestDetails() {}

    public GuestDetails(String bookingId, int numAdults, int numChildren,
                        String specialRequests, String mealPlan) {
        this.bookingId       = bookingId;
        this.numAdults       = numAdults;
        this.numChildren     = numChildren;
        this.specialRequests = specialRequests;
        this.mealPlan        = mealPlan;
    }

    // ── Getters ──
    public int    getId()              { return id; }
    public String getBookingId()       { return bookingId; }
    public int    getNumAdults()       { return numAdults; }
    public int    getNumChildren()     { return numChildren; }
    public String getSpecialRequests() { return specialRequests; }
    public String getMealPlan()        { return mealPlan; }
    public String getFirstName()       { return firstName; }
    public String getLastName()        { return lastName; }
    public String getContactEmail()    { return contactEmail; }
    public String getPhone()           { return phone; }

    // ── Setters ──
    public void setId(int id)                   { this.id = id; }
    public void setBookingId(String bookingId)   { this.bookingId = bookingId; }
    public void setNumAdults(int numAdults)      { this.numAdults = numAdults; }
    public void setNumChildren(int n)            { this.numChildren = n; }
    public void setSpecialRequests(String sr)    { this.specialRequests = sr; }
    public void setMealPlan(String mealPlan)     { this.mealPlan = mealPlan; }
    public void setFirstName(String firstName)   { this.firstName = firstName; }
    public void setLastName(String lastName)     { this.lastName = lastName; }
    public void setContactEmail(String email)    { this.contactEmail = email; }
    public void setPhone(String phone)           { this.phone = phone; }
}
