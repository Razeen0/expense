package com.expensetracker.dao;

import com.expensetracker.model.Transaction;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class TransactionDAO {

    // 1. CREATE: Add a new transaction linked to the user
    public void addTransaction(Transaction transaction) throws SQLException {
        String sql = "INSERT INTO transactions (user_id, transaction_date, description, category, amount, type) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, transaction.getUserId()); // Link to logged-in user
            pstmt.setDate(2, transaction.getTransactionDate());
            pstmt.setString(3, transaction.getDescription());
            pstmt.setString(4, transaction.getCategory());
            pstmt.setDouble(5, transaction.getAmount());
            pstmt.setString(6, transaction.getType());
            pstmt.executeUpdate();
        }
    }

    // 2. READ (Paginated): Get a specific page of transactions for the Dashboard
    public List<Transaction> getTransactionsPaginated(int userId, int pageNumber, int pageSize) throws SQLException {
        List<Transaction> transactions = new ArrayList<>();
        int offset = (pageNumber - 1) * pageSize; 
        
        String sql = "SELECT * FROM transactions WHERE user_id = ? ORDER BY transaction_date DESC, id DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            pstmt.setInt(2, pageSize);
            pstmt.setInt(3, offset);   
            
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                transactions.add(mapResultSetToTransaction(rs));
            }
        }
        return transactions;
    }

    // 3. READ (All): Used for CSV Export (No Pagination)
    public List<Transaction> getAllTransactions(int userId) throws SQLException {
        List<Transaction> transactions = new ArrayList<>();
        String sql = "SELECT * FROM transactions WHERE user_id = ? ORDER BY transaction_date DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                transactions.add(mapResultSetToTransaction(rs));
            }
        }
        return transactions;
    }

    // 4. SUMMARY: Get Income/Expense Totals (Current Month Only)
    public Map<String, Double> getSummary(int userId) throws SQLException {
        Map<String, Double> summary = new HashMap<>();
        String sql = "SELECT " +
                     "SUM(CASE WHEN type = 'Income' THEN amount ELSE 0 END) as totalIncome, " +
                     "SUM(CASE WHEN type = 'Expense' THEN amount ELSE 0 END) as totalExpense " +
                     "FROM transactions " +
                     "WHERE user_id = ? " +
                     "AND MONTH(transaction_date) = MONTH(CURRENT_DATE()) " +
                     "AND YEAR(transaction_date) = YEAR(CURRENT_DATE())";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                summary.put("totalIncome", rs.getDouble("totalIncome"));
                summary.put("totalExpense", rs.getDouble("totalExpense"));
            } else {
                summary.put("totalIncome", 0.0);
                summary.put("totalExpense", 0.0);
            }
        }
        return summary;
    }

    // 5. CHART DATA: Get Spending by Category (Current Month Only)
    public Map<String, Double> getExpensesByCategory(int userId) throws SQLException {
        Map<String, Double> categoryTotals = new HashMap<>();
        String sql = "SELECT category, SUM(amount) as total " +
                     "FROM transactions " +
                     "WHERE user_id = ? " +
                     "AND type = 'Expense' " +
                     "AND category IS NOT NULL AND category != '' " +
                     "AND MONTH(transaction_date) = MONTH(CURRENT_DATE()) " +
                     "AND YEAR(transaction_date) = YEAR(CURRENT_DATE()) " +
                     "GROUP BY category " +
                     "ORDER BY total DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
             
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                categoryTotals.put(rs.getString("category"), rs.getDouble("total"));
            }
        }
        return categoryTotals;
    }

    // 6. COUNT: Used to calculate total pages for pagination
    public int getTotalTransactionCount(int userId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM transactions WHERE user_id = ?";
        int count = 0;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) count = rs.getInt(1);
        }
        return count;
    }

    // 7. DELETE: Remove a transaction (Secure check for user_id)
    public void deleteTransaction(int id, int userId) throws SQLException {
        String sql = "DELETE FROM transactions WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, id);
            pstmt.setInt(2, userId);
            pstmt.executeUpdate();
        }
    }
    
    // 8. READ ONE: Get specific transaction for Editing
    public Transaction getTransactionById(int id, int userId) throws SQLException {
        String sql = "SELECT * FROM transactions WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, id);
            pstmt.setInt(2, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) return mapResultSetToTransaction(rs);
        }
        return null;
    }

    // 9. UPDATE: Save changes to a transaction
    public void updateTransaction(Transaction t) throws SQLException {
        String sql = "UPDATE transactions SET transaction_date=?, description=?, category=?, amount=?, type=? WHERE id=? AND user_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, t.getTransactionDate());
            ps.setString(2, t.getDescription());
            ps.setString(3, t.getCategory());
            ps.setDouble(4, t.getAmount());
            ps.setString(5, t.getType());
            ps.setInt(6, t.getId());
            ps.setInt(7, t.getUserId());
            ps.executeUpdate();
        }
    }

    // Helper method to keep code clean
    private Transaction mapResultSetToTransaction(ResultSet rs) throws SQLException {
        Transaction t = new Transaction();
        t.setId(rs.getInt("id"));
        t.setUserId(rs.getInt("user_id"));
        t.setTransactionDate(rs.getDate("transaction_date"));
        t.setDescription(rs.getString("description"));
        t.setCategory(rs.getString("category"));
        t.setAmount(rs.getDouble("amount"));
        t.setType(rs.getString("type"));
        return t;
    }
}