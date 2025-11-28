package com.expensetracker.dao;

import com.expensetracker.model.Budget;
//import com.expensetracker.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class BudgetDAO {

    // --- 1. Add OR Update Budget (Smart Method) ---
    public boolean addBudget(Budget budget) {
        // Check if this specific user already has a budget for this category
        if (checkDuplicateBudget(budget.getUserId(), budget.getCategory())) {
            // IF EXISTS: Update the old one
            return updateBudgetLimit(budget);
        } else {
            // IF NEW: Insert a new one
            return insertNewBudget(budget);
        }
    }

    // Helper: Insert new (Saves User ID)
    private boolean insertNewBudget(Budget budget) {
        String sql = "INSERT INTO budgets (user_id, category, amount_limit) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, budget.getUserId());
            ps.setString(2, budget.getCategory());
            ps.setDouble(3, budget.getLimitAmount());
            
            int rows = ps.executeUpdate();
            return rows > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Helper: Update existing (Checks User ID to ensure they own it)
    private boolean updateBudgetLimit(Budget budget) {
        String sql = "UPDATE budgets SET amount_limit = ? WHERE user_id = ? AND category = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setDouble(1, budget.getLimitAmount()); // New Limit
            ps.setInt(2, budget.getUserId());         // Secure Check
            ps.setString(3, budget.getCategory());
            
            int rows = ps.executeUpdate();
            return rows > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // --- 2. Get All Budgets (Filtered by User ID) ---
    public List<Budget> getBudgets(int userId) {
        List<Budget> budgets = new ArrayList<>();
        String sql = "SELECT * FROM budgets WHERE user_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Budget budget = new Budget();
                    budget.setId(rs.getInt("id"));
                    budget.setUserId(rs.getInt("user_id"));
                    budget.setCategory(rs.getString("category"));
                    budget.setLimitAmount(rs.getDouble("amount_limit"));
                    budget.setSpentAmount(0.0); // Spent amount is calculated in HomeServlet
                    
                    budgets.add(budget);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return budgets;
    }

    // --- 3. Delete a Budget (Secure: Checks User ID) ---
    public boolean deleteBudget(int budgetId, int userId) {
        String sql = "DELETE FROM budgets WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, budgetId);
            ps.setInt(2, userId); // Prevents deleting someone else's budget
            
            return ps.executeUpdate() > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // --- 4. Helper: Check Duplicate (Per User) ---
    private boolean checkDuplicateBudget(int userId, String category) {
        String sql = "SELECT id FROM budgets WHERE user_id = ? AND category = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ps.setString(2, category);
            
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next(); // Returns true if found
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // --- 5. Optional: Get Total Spent (Filtered by User & Current Month) ---
    public double getTotalSpentByCategory(int userId, String category) {
        double total = 0;
        String sql = "SELECT SUM(amount) FROM transactions " +
                     "WHERE user_id = ? AND category = ? " +
                     "AND MONTH(transaction_date) = MONTH(CURRENT_DATE()) " +
                     "AND YEAR(transaction_date) = YEAR(CURRENT_DATE())";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ps.setString(2, category);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    total = rs.getDouble(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return total;
    }
}