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

@WebServlet("/editTransaction")
public class EditTransactionServlet extends HttpServlet {
    private TransactionDAO transactionDAO;

    public void init() {
        transactionDAO = new TransactionDAO();
    }

    // Show Edit Form
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) { response.sendRedirect("login.jsp"); return; }

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            // Pass userId to ensure they own it
            Transaction t = transactionDAO.getTransactionById(id, user.getId()); 
            
            if (t != null) {
                request.setAttribute("transaction", t);
                request.getRequestDispatcher("add-transaction.jsp").forward(request, response);
            } else {
                response.sendRedirect("home");
            }
        } catch (Exception e) {
            response.sendRedirect("home");
        }
    }

    // Handle Update Logic
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) { response.sendRedirect("login.jsp"); return; }

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Date date = Date.valueOf(request.getParameter("date"));
            String description = request.getParameter("description");
            String category = request.getParameter("category");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String type = request.getParameter("type");

            Transaction t = new Transaction();
            t.setId(id);
            t.setUserId(user.getId()); // Critical: Keep the User ID
            t.setTransactionDate(date);
            t.setDescription(description);
            t.setCategory(category);
            t.setAmount(amount);
            t.setType(type);

            transactionDAO.updateTransaction(t);
            response.sendRedirect("home?success=updated");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("home?error=update_failed");
        }
    }
}