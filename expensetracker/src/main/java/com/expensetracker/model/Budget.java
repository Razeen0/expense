package com.expensetracker.model;

public class Budget {
    private int id;           // Added field
    private int userId;       // Added field
    private String category;
    private double limitAmount;
    private double spentAmount;

    // --- 1. Empty Constructor (Required by DAO) ---
    public Budget() {
    }

    // --- 2. Constructor for creating new budgets ---
    public Budget(int userId, String category, double limitAmount) {
        this.userId = userId;
        this.category = category;
        this.limitAmount = limitAmount;
        this.spentAmount = 0.0; // Default to 0
    }

    // --- 3. Full Constructor (Optional, useful for testing) ---
    public Budget(int id, int userId, String category, double limitAmount, double spentAmount) {
        this.id = id;
        this.userId = userId;
        this.category = category;
        this.limitAmount = limitAmount;
        this.spentAmount = spentAmount;
    }

    // --- Getters and Setters ---
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public double getLimitAmount() { return limitAmount; }
    public void setLimitAmount(double limitAmount) { this.limitAmount = limitAmount; }

    public double getSpentAmount() { return spentAmount; }
    public void setSpentAmount(double spentAmount) { this.spentAmount = spentAmount; }

    // --- Helper Methods for UI ---
    
    // Calculate percentage for the progress bar
    public int getPercentage() {
        if (limitAmount == 0) return 100;
        int pct = (int) ((spentAmount / limitAmount) * 100);
        return Math.min(pct, 100); // Cap at 100% for the bar visual
    }
    
    // Calculate how much is left
    public double getRemainingAmount() {
        return limitAmount - spentAmount;
    }

    // Check if user exceeded budget
    public boolean isOverBudget() {
        return spentAmount > limitAmount;
    }
}