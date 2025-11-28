<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
    <title>Edit Transaction</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --bg-body: #050505; --bg-card: #141414; --border-color: #2a2a2a;
            --text-main: #ffffff; --text-muted: #888888; --input-bg: #0a0a0a;
            --accent-blue: #3498db; --nav-height: 60px; --shadow: 0 4px 30px rgba(0,0,0,0.5);
            --toggle-bg: #141414;
        }
        body.light-mode {
            --bg-body: #f4f6f8; --bg-card: #ffffff; --border-color: #e0e0e0;
            --text-main: #2d3748; --text-muted: #718096; --input-bg: #f9f9f9;
            --accent-blue: #3182ce; --shadow: 0 10px 25px rgba(0,0,0,0.1);
            --toggle-bg: #ffffff;
        }

        * { box-sizing: border-box; outline: none; }
        body {
            font-family: 'Poppins', sans-serif; margin: 0; min-height: 100vh;
            display: flex; justify-content: center; align-items: center;
            background-color: var(--bg-body); color: var(--text-main);
            transition: all 0.3s ease;
        }

        /* --- Desktop & General Styles --- */
        .form-container {
            background-color: var(--bg-card); border: 1px solid var(--border-color);
            border-radius: 20px; padding: 40px 50px; width: 100%; max-width: 500px;
            box-shadow: var(--shadow); position: relative;
        }

        h1.desktop-title { text-align: center; margin: 0 0 30px 0; font-weight: 600; font-size: 1.6rem; color: var(--text-main); }

        .form-group { margin-bottom: 25px; }
        .form-group label { display: block; margin-bottom: 8px; color: var(--text-muted); font-size: 0.85rem; font-weight: 500; }
        .form-group input, .form-group select {
            width: 100%; padding: 14px 16px; background-color: var(--input-bg);
            border: 1px solid var(--border-color); border-radius: 10px;
            color: var(--text-main); font-family: 'Poppins', sans-serif; font-size: 1rem;
            transition: border-color 0.2s;
        }
        
        /* Date picker icon color fix */
        body.light-mode .form-group input[type="date"] { color-scheme: light; }
        body:not(.light-mode) .form-group input[type="date"] { color-scheme: dark; }

        .form-group input:focus, .form-group select:focus { border-color: var(--accent-blue); }

        .btn-group { margin-top: 40px; display: flex; flex-direction: column; gap: 15px; }
        .submit-btn {
            width: 100%; padding: 15px; border: none; border-radius: 10px;
            background-color: var(--accent-blue); color: white; font-weight: 500;
            font-size: 1rem; cursor: pointer; transition: opacity 0.2s;
        }
        .submit-btn:hover { opacity: 0.9; }
        .cancel-btn {
            width: 100%; padding: 15px; text-align: center; text-decoration: none;
            color: var(--text-muted); font-size: 0.9rem;
        }

        /* --- Mobile Specific Styles --- */
        .mobile-header { display: none; } /* Hidden on desktop */

        .theme-toggle {
            position: fixed; top: 30px; right: 30px;
            background: var(--toggle-bg); border: 1px solid var(--border-color);
            color: var(--text-main); width: 45px; height: 45px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer; box-shadow: var(--shadow); z-index: 1100;
        }

        @media (max-width: 768px) {
            body { 
                align-items: flex-start; /* Align to top */
                padding-top: var(--nav-height); /* Space for header */
            }

            /* Fixed Header */
            .mobile-header {
                display: flex; position: fixed; top: 0; left: 0; right: 0;
                height: var(--nav-height); background-color: var(--bg-body);
                border-bottom: 1px solid var(--border-color); align-items: center;
                padding: 0 20px; z-index: 1000; justify-content: space-between;
            }
            .header-left { display: flex; align-items: center; gap: 15px; }
            .mobile-back { font-size: 1.5rem; color: var(--text-main); text-decoration: none; }
            .mobile-title { font-weight: 600; font-size: 1.1rem; }
            
            /* Move Theme Toggle into header area visually */
            .theme-toggle { top: 10px; right: 10px; width: 40px; height: 40px; border: none; background: transparent; box-shadow: none; }

            /* Full Screen Form */
            .desktop-title { display: none; }
            .form-container {
                border: none; box-shadow: none; background: transparent;
                padding: 20px; width: 100%; max-width: 100%; border-radius: 0;
            }

            /* Sticky Bottom Button */
            .btn-group {
                position: fixed; bottom: 0; left: 0; right: 0;
                background-color: var(--bg-body); padding: 20px; margin: 0;
                border-top: 1px solid var(--border-color); z-index: 900;
                /* Add safe area for newer iPhones */
                padding-bottom: calc(20px + env(safe-area-inset-bottom));
            }
            .cancel-btn { display: none; } /* Hide cancel, user uses Back arrow */
            
            /* Add padding to form so content isn't hidden behind button */
            form { padding-bottom: 100px; }
        }
    </style>
</head>
<body>
    
    <!-- Mobile Header -->
    <div class="mobile-header">
        <div class="header-left">
            <a href="${pageContext.request.contextPath}/home" class="mobile-back">&#8592;</a>
            <span class="mobile-title">Edit Transaction</span>
        </div>
        <!-- Theme toggle sits here visually on mobile -->
    </div>

    <button class="theme-toggle" onclick="toggleTheme()" id="themeBtn">&#9789;</button>

    <div class="form-container">
        <h1 class="desktop-title">Edit Transaction</h1>
        
        <form action="${pageContext.request.contextPath}/updateTransaction" method="POST">
            <!-- Important: Hidden ID Field -->
            <input type="hidden" name="id" value="${transaction.id}" />

            <div style="display: flex; gap: 20px;">
                <div class="form-group" style="flex: 1;">
                    <label>Type</label>
                    <select name="type" required>
                        <option value="Expense" <c:if test="${transaction.type == 'Expense'}">selected</c:if>>Expense</option>
                        <option value="Income" <c:if test="${transaction.type == 'Income'}">selected</c:if>>Income</option>
                    </select>
                </div>
                <div class="form-group" style="flex: 1;">
                    <label>Date</label>
                    <input type="date" name="date" value="${transaction.transactionDate}" required>
                </div>
            </div>

            <div class="form-group">
                <label>Amount</label>
                <input type="number" name="amount" step="0.01" value="${transaction.amount}" required>
            </div>

            <div class="form-group">
                <label>Category</label>
                <input type="text" name="category" value="${transaction.category}" required>
            </div>

            <div class="form-group">
                <label>Description</label>
                <input type="text" name="description" value="${transaction.description}" required>
            </div>
            
            <div class="btn-group">
                <button type="submit" class="submit-btn">Update Transaction</button>
                <a href="${pageContext.request.contextPath}/home" class="cancel-btn">Cancel</a>
            </div>
        </form>
    </div>

    <script>
        function toggleTheme() {
            document.body.classList.toggle('light-mode');
            const isLight = document.body.classList.contains('light-mode');
            localStorage.setItem('theme', isLight ? 'light' : 'dark');
            document.getElementById('themeBtn').innerHTML = isLight ? '&#9728;' : '&#9789;';
        }
        // Init theme
        if (localStorage.getItem('theme') === 'light') {
            document.body.classList.add('light-mode');
            document.getElementById('themeBtn').innerHTML = '&#9728;';
        }
    </script>
</body>
</html>