package com.expensetracker.servlet;

import com.expensetracker.dao.UserDAO;
import com.expensetracker.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        User user = userDAO.checkLogin(email, password);

        if (user != null) {
            // 1. Create a Session
            HttpSession session = request.getSession();
            
            // 2. Save the User Object AND the User ID
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId()); // Crucial for filtering data!

            // 3. Go to Dashboard
            response.sendRedirect("home");
        } else {
            // Login Failed
            response.sendRedirect("login.jsp?error=invalid");
        }
    }
}