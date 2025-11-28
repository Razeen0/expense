package com.expensetracker.servlet;

import com.expensetracker.dao.BudgetDAO;
import com.expensetracker.model.Budget;
import com.expensetracker.model.User; // Import User
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/saveBudget")
public class SaveBudgetServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private BudgetDAO budgetDAO;

    public void init() {
        budgetDAO = new BudgetDAO();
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

        String category = request.getParameter("category");
        String limitStr = request.getParameter("limitAmount");

        if (limitStr == null || limitStr.trim().isEmpty()) {
            response.sendRedirect("home?error=missing_amount");
            return;
        }

        double limitAmount = 0;
        try {
            limitAmount = Double.parseDouble(limitStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("home?error=invalid_number");
            return;
        }

        // 2. Use Real User ID
        Budget newBudget = new Budget(user.getId(), category, limitAmount);

        boolean isAdded = budgetDAO.addBudget(newBudget);

        if (isAdded) {
            response.sendRedirect("home?success=budget_added");
        } else {
            response.sendRedirect("home?error=budget_exists");
        }
    }
}