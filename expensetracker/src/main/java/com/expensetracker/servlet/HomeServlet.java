package com.expensetracker.servlet;

import com.expensetracker.dao.BudgetDAO;
import com.expensetracker.dao.TransactionDAO;
import com.expensetracker.model.Budget;
import com.expensetracker.model.Transaction;
import com.expensetracker.model.User;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Calendar;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@WebServlet(urlPatterns = {"/", "/home"})
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private TransactionDAO transactionDAO;
    private BudgetDAO budgetDAO;

    public void init() {
        transactionDAO = new TransactionDAO();
        budgetDAO = new BudgetDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // --- 1. DISABLE BROWSER CACHE (NEW FIX) ---
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
        response.setHeader("Pragma", "no-cache"); // HTTP 1.0
        response.setDateHeader("Expires", 0); // Proxies

        // --- 2. SECURITY CHECK ---
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            // If not logged in, kick to login page
            response.sendRedirect("login.jsp");
            return;
        }
        
        int userId = user.getId();

        try {
            // --- 3. EXISTING LOGIC ---
            int currentPage = 1;
            int pageSize = 5;
            if (request.getParameter("page") != null) {
                try { currentPage = Integer.parseInt(request.getParameter("page")); } catch (Exception e) {}
            }

            int totalTransactions = transactionDAO.getTotalTransactionCount(userId);
            List<Transaction> list = transactionDAO.getTransactionsPaginated(userId, currentPage, pageSize);
            Map<String, Double> summary = transactionDAO.getSummary(userId);
            
            List<Budget> budgets = budgetDAO.getBudgets(userId); 
            Map<String, Double> expenses = transactionDAO.getExpensesByCategory(userId);

            if (budgets != null && expenses != null) {
                for (Budget b : budgets) {
                    double spent = 0;
                    for (Map.Entry<String, Double> entry : expenses.entrySet()) {
                        if (entry.getKey().equalsIgnoreCase(b.getCategory())) {
                            spent += entry.getValue();
                        }
                    }
                    b.setSpentAmount(spent);
                }
            }

            request.setAttribute("transactionsList", list);
            request.setAttribute("totalIncome", summary.getOrDefault("totalIncome", 0.0));
            request.setAttribute("totalExpense", summary.getOrDefault("totalExpense", 0.0));
            request.setAttribute("totalBalance", summary.getOrDefault("totalIncome", 0.0) - summary.getOrDefault("totalExpense", 0.0));
            request.setAttribute("budgetList", budgets);
            
            int totalPages = (int) Math.ceil((double) totalTransactions / pageSize);
            request.setAttribute("currentPage", currentPage);
            request.setAttribute("totalPages", totalPages > 0 ? totalPages : 1);

            request.getRequestDispatcher("index.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}