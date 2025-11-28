package com.expensetracker.servlet;

import com.expensetracker.dao.BudgetDAO;
import com.expensetracker.model.User; // Import User
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/deleteBudget")
public class DeleteBudgetServlet extends HttpServlet {
    private BudgetDAO budgetDAO;

    public void init() {
        budgetDAO = new BudgetDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Get Logged In User
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String idStr = request.getParameter("id");
        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                // 2. Pass userId to ensure ownership
                budgetDAO.deleteBudget(id, user.getId()); 
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect("home");
    }
}