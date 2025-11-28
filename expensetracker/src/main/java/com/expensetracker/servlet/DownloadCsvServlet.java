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
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/downloadCsv")
public class DownloadCsvServlet extends HttpServlet {
    private TransactionDAO transactionDAO;

    public void init() {
        transactionDAO = new TransactionDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) { response.sendRedirect("login.jsp"); return; }

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=\"expenses.csv\"");

        try (PrintWriter writer = response.getWriter()) {
            writer.println("Date,Description,Category,Type,Amount");

            // Fix: Pass user.getId()
            List<Transaction> transactions = transactionDAO.getAllTransactions(user.getId());

            for (Transaction t : transactions) {
                writer.println(t.getTransactionDate() + "," +
                               escape(t.getDescription()) + "," +
                               escape(t.getCategory()) + "," +
                               t.getType() + "," +
                               t.getAmount());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private String escape(String data) {
        if (data == null) return "";
        return "\"" + data.replace("\"", "\"\"") + "\"";
    }
}