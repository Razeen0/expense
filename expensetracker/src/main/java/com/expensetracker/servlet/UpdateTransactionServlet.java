package com.expensetracker.servlet;

import com.expensetracker.dao.TransactionDAO;
import com.expensetracker.model.Transaction;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;

@WebServlet("/updateTransaction")
public class UpdateTransactionServlet extends HttpServlet {
    private static final long serialVersionUID = 4042778027306609406L;
	private TransactionDAO transactionDAO;

    public void init() {
        transactionDAO = new TransactionDAO();
    }

    // This handles the POST from the edit form
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        try {
            // 1. Get all form data, including the hidden ID
            int id = Integer.parseInt(request.getParameter("id"));
            String dateStr = request.getParameter("date");
            String description = request.getParameter("description");
            String category = request.getParameter("category");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String type = request.getParameter("type");

            // 2. Create a Transaction object with the updated data
            Transaction transaction = new Transaction();
            transaction.setId(id);
            transaction.setTransactionDate(Date.valueOf(dateStr));
            transaction.setDescription(description);
            transaction.setCategory(category);
            transaction.setAmount(amount);
            transaction.setType(type);

            // 3. Send the object to the DAO to update the database
            transactionDAO.updateTransaction(transaction);

            // 4. Redirect back to the home page
            response.sendRedirect(request.getContextPath() + "/home");

        } catch (SQLException | NumberFormatException e) {
            throw new ServletException(e);
        }
    }
}