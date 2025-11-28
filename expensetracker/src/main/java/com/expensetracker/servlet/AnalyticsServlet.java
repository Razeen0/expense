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
import java.util.*;

@WebServlet("/analytics")
public class AnalyticsServlet extends HttpServlet {
    private TransactionDAO transactionDAO;

    public void init() {
        transactionDAO = new TransactionDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Check Login
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) { response.sendRedirect("login.jsp"); return; }

        try {
            int userId = user.getId();

            // 2. Fetch Data using User ID
            Map<String, Double> expensesByCategory = transactionDAO.getExpensesByCategory(userId);
            List<Transaction> transactions = transactionDAO.getTransactionsPaginated(userId, 1, 100); 

            // ... (Rest of your Chart JSON logic remains exactly the same) ...
            
            // Just copying the JSON logic here for completeness:
            StringBuilder labels = new StringBuilder("[");
            StringBuilder data = new StringBuilder("[");
            boolean first = true;
            if (expensesByCategory != null) {
                for (Map.Entry<String, Double> entry : expensesByCategory.entrySet()) {
                    if (!first) { labels.append(","); data.append(","); }
                    labels.append("\"").append(entry.getKey()).append("\"");
                    data.append(entry.getValue());
                    first = false;
                }
            }
            labels.append("]"); data.append("]");

            Set<Integer> activeDays = new HashSet<>();
            Calendar cal = Calendar.getInstance();
            for (Transaction t : transactions) {
                if (t.getDate() != null) {
                    cal.setTime(t.getDate());
                    activeDays.add(cal.get(Calendar.DAY_OF_MONTH));
                }
            }
            StringBuilder daysJson = new StringBuilder("[");
            int count = 0;
            for (Integer day : activeDays) {
                daysJson.append(day);
                if (count < activeDays.size() - 1) daysJson.append(",");
                count++;
            }
            daysJson.append("]");

            request.setAttribute("categoryLabelsJson", labels.toString());
            request.setAttribute("categoryAmountsJson", data.toString());
            request.setAttribute("spendingDaysJson", daysJson.toString());

            request.getRequestDispatcher("charts.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}