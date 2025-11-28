package com.expensetracker.servlet;

import com.expensetracker.dao.TransactionDAO;
import com.expensetracker.model.Transaction;
import com.expensetracker.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.Map;

@WebServlet("/adjustBalance")
public class AdjustBalanceServlet extends HttpServlet {
    private TransactionDAO transactionDAO;

    public void init() {
        transactionDAO = new TransactionDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) { response.sendRedirect("login.jsp"); return; }

        try {
            double targetBalance = Double.parseDouble(request.getParameter("newBalance"));
            
            // 1. Get Current Stats to calculate difference
            Map<String, Double> summary = transactionDAO.getSummary(user.getId());
            double currentIncome = summary.getOrDefault("totalIncome", 0.0);
            double currentExpense = summary.getOrDefault("totalExpense", 0.0);
            double currentBalance = currentIncome - currentExpense;

            // 2. Calculate Difference
            double difference = targetBalance - currentBalance;

            if (difference == 0) {
                response.sendRedirect("home");
                return;
            }

            // 3. Create the Adjustment Transaction
            Transaction t = new Transaction();
            t.setUserId(user.getId());
            t.setTransactionDate(new Date(System.currentTimeMillis())); // Today
            t.setDescription("Manual Balance Adjustment");
            t.setCategory("Other");

            if (difference > 0) {
                // We have less than we should. Add Income.
                t.setType("Income");
                t.setAmount(difference);
            } else {
                // We have more than we should. Add Expense.
                t.setType("Expense");
                t.setAmount(Math.abs(difference));
            }

            transactionDAO.addTransaction(t);
            response.sendRedirect("home?success=balance_adjusted");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("home?error=failed");
        }
    }
}