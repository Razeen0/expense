package com.expensetracker.model;

import java.sql.Date;

public class Transaction {
    private int id;
    private int userId; // Added userId (good practice for linking to users)
    private Date date;  // Renamed from 'transactionDate' to 'date' for simplicity
    private String description;
    private String category;
    private double amount;
    private String type;

    // --- Constructors (Optional but helpful) ---
    public Transaction() {}

    public Transaction(int id, int userId, Date date, String description, String category, double amount, String type) {
        this.id = id;
        this.userId = userId;
        this.date = date;
        this.description = description;
        this.category = category;
        this.amount = amount;
        this.type = type;
    }

    // --- Getters and Setters ---
    
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    
    // This is the method HomeServlet was looking for
    public Date getDate() { return date; }
    public void setDate(Date date) { this.date = date; }
    
    // kept for backward compatibility if other code uses getTransactionDate
    public Date getTransactionDate() { return date; }
    public void setTransactionDate(Date date) { this.date = date; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    
    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }
    
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
}