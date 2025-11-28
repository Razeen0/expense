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

@WebServlet("/updateProfile")
public class UpdateProfileServlet extends HttpServlet {
    private UserDAO userDAO;

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String newName = request.getParameter("username");
        String newEmail = request.getParameter("email");

        // Update the object
        user.setUsername(newName);
        user.setEmail(newEmail);

        if (userDAO.updateUser(user)) {
            // CRITICAL: Update the session so the UI changes immediately
            session.setAttribute("user", user);
            response.sendRedirect("profile.jsp?success=profile_updated");
        } else {
            response.sendRedirect("profile.jsp?error=update_failed");
        }
    }
}