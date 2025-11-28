package com.expensetracker.servlet;

import com.expensetracker.dao.TransactionDAO;
import com.expensetracker.model.Transaction;
import com.expensetracker.model.User; // Import User
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;

@WebServlet("/addTransaction")
public class AddTransactionServlet extends HttpServlet {
    private TransactionDAO transactionDAO;

    public void init() {
        transactionDAO = new TransactionDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Get Logged In User
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            Date date = Date.valueOf(request.getParameter("date"));
            String description = request.getParameter("description");
            String category = request.getParameter("category");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String type = request.getParameter("type");

            Transaction transaction = new Transaction();
            transaction.setUserId(user.getId()); // <--- CRITICAL: Set the User ID
            transaction.setTransactionDate(date);
            transaction.setDescription(description);
            transaction.setCategory(category);
            transaction.setAmount(amount);
            transaction.setType(type);

            transactionDAO.addTransaction(transaction);
            response.sendRedirect("home?success=true");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("add-transaction.jsp?error=true");
        }
    }
}