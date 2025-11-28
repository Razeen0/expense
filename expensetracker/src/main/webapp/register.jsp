<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign Up - Expense Tracker</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #050505; color: #fff;
            display: flex; justify-content: center; align-items: center;
            height: 100vh; margin: 0;
        }
        .login-card {
            background: #141414; border: 1px solid #2a2a2a;
            padding: 40px; border-radius: 16px; width: 100%; max-width: 400px;
            text-align: center; box-shadow: 0 4px 30px rgba(0,0,0,0.5);
        }
        h2 { margin-bottom: 10px; }
        input {
            width: 100%; padding: 14px; margin-bottom: 15px;
            background: #09090b; border: 1px solid #2a2a2a;
            color: #fff; border-radius: 8px; box-sizing: border-box;
        }
        button {
            width: 100%; padding: 14px; background: #2ecc71;
            color: #fff; border: none; border-radius: 8px;
            font-weight: 600; cursor: pointer; margin-top: 10px;
        }
        .link { margin-top: 20px; font-size: 0.85rem; color: #888; }
        .link a { color: #2ecc71; text-decoration: none; }
    </style>
</head>
<body>
    <div class="login-card">
        <h2>Create Account</h2>
        <p style="color:#888; margin-bottom:30px;">Start tracking your spending today</p>

        <form action="register" method="post">
            <input type="text" name="username" placeholder="Full Name" required>
            <input type="email" name="email" placeholder="Email Address" required>
            <input type="password" name="password" placeholder="Password" required>
            <button type="submit">Sign Up</button>
        </form>
        
        <div class="link">
            Already have an account? <a href="login.jsp">Log In</a>
        </div>
    </div>
</body>
</html>