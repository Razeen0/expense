<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
    <title>Profile</title>
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    
    <style>
        :root {
            /* Theme Variables */
            --bg-body: #050505; 
            --bg-card: #141414; 
            --bg-hover: #1f1f1f;
            --border-color: #2a2a2a; 
            --text-main: #ffffff; 
            --text-muted: #888888;
            --accent-blue: #3498db; 
            --accent-red: #ff4757;
            --accent-green: #2ecc71;
            --nav-height: 60px; 
            --bottom-nav-height: 70px;
            --shadow: 0 4px 20px rgba(0,0,0,0.5);
        }
        
        body.light-mode {
            --bg-body: #f4f6f8; 
            --bg-card: #ffffff; 
            --bg-hover: #f0f0f0;
            --border-color: #e0e0e0; 
            --text-main: #2d3748; 
            --text-muted: #718096;
            --accent-blue: #3182ce; 
            --accent-red: #e53e3e;
            --shadow: 0 4px 15px rgba(0,0,0,0.05);
        }

        * { box-sizing: border-box; margin: 0; padding: 0; -webkit-tap-highlight-color: transparent; }
        
        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--bg-body); 
            color: var(--text-main);
            min-height: 100vh;
            transition: background-color 0.3s ease, color 0.3s ease;
            padding-top: calc(var(--nav-height) + 20px);
            padding-bottom: calc(var(--bottom-nav-height) + 20px);
            padding-left: 20px; padding-right: 20px;
        }

        /* --- Header --- */
        .app-header {
            position: fixed; top: 0; left: 0; right: 0;
            height: var(--nav-height); 
            background-color: var(--bg-body);
            border-bottom: 1px solid var(--border-color);
            display: flex; align-items: center; justify-content: center;
            z-index: 1000; padding: 0 20px;
        }
        .header-title { font-weight: 600; font-size: 1.1rem; }

        /* --- Layout --- */
        .container { max-width: 600px; margin: 0 auto; display: flex; flex-direction: column; gap: 25px; }

        /* --- Profile Card --- */
        .profile-card {
            background-color: var(--bg-card); 
            border: 1px solid var(--border-color);
            border-radius: 16px; 
            padding: 30px; 
            box-shadow: var(--shadow);
            display: flex; flex-direction: column; align-items: center; text-align: center;
        }
        .avatar {
            width: 90px; height: 90px; 
            background: linear-gradient(135deg, #3498db 0%, #8e44ad 100%);
            border-radius: 50%; 
            display: flex; align-items: center; justify-content: center;
            font-size: 2.5rem; color: #fff;
            margin-bottom: 15px; 
            border: 4px solid var(--bg-card);
            box-shadow: 0 0 0 2px var(--border-color);
        }
        .user-name { font-size: 1.2rem; font-weight: 600; margin-bottom: 5px; }
        .user-email { color: var(--text-muted); font-size: 0.9rem; }

        /* --- Menu List --- */
        .menu-group {
            background-color: var(--bg-card); 
            border: 1px solid var(--border-color);
            border-radius: 16px; 
            overflow: hidden;
        }
        .menu-item {
            display: flex; align-items: center; justify-content: space-between;
            padding: 18px 20px; 
            border-bottom: 1px solid var(--border-color);
            text-decoration: none; 
            color: var(--text-main); 
            font-size: 0.95rem;
            transition: background 0.2s; 
            cursor: pointer;
        }
        .menu-item:last-child { border-bottom: none; }
        .menu-item:hover { background-color: var(--bg-hover); }
        
        .menu-left { display: flex; align-items: center; gap: 15px; }
        .menu-icon { font-size: 1.1rem; width: 25px; text-align: center; color: var(--text-muted); }
        .arrow { color: var(--text-muted); font-size: 1rem; }
        
        .logout { color: var(--accent-red); font-weight: 500; }
        .logout .menu-icon { color: var(--accent-red); }

        /* --- Theme Switch --- */
        .switch { position: relative; display: inline-block; width: 44px; height: 24px; }
        .switch input { opacity: 0; width: 0; height: 0; }
        .slider {
            position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0;
            background-color: var(--border-color); transition: .4s; border-radius: 34px;
        }
        .slider:before {
            position: absolute; content: ""; height: 18px; width: 18px;
            left: 3px; bottom: 3px; background-color: white;
            transition: .4s; border-radius: 50%;
        }
        input:checked + .slider { background-color: var(--accent-blue); }
        input:checked + .slider:before { transform: translateX(20px); }

        /* --- FAB (Add Button) --- */
        .fab {
            position: fixed; bottom: 85px; right: 20px;
            width: 55px; height: 55px; background: #fff; color: #000;
            border-radius: 50%; display: flex; align-items: center; justify-content: center;
            font-size: 26px; text-decoration: none; box-shadow: 0 4px 15px rgba(0,0,0,0.5);
            z-index: 100;
        }
        .fab:active { transform: scale(0.95); }

        /* --- Bottom Nav --- */
        .bottom-nav {
            position: fixed; bottom: 0; left: 0; right: 0;
            height: var(--bottom-nav-height); 
            background-color: var(--bg-card);
            border-top: 1px solid var(--border-color);
            display: flex; justify-content: space-around; align-items: center;
            z-index: 1000; padding-bottom: env(safe-area-inset-bottom);
        }
        .nav-item {
            text-decoration: none; color: var(--text-muted);
            display: flex; flex-direction: column; align-items: center;
            font-size: 0.75rem; transition: color 0.3s;
        }
        .nav-item.active { color: var(--accent-green); }
        .nav-item i { font-size: 1.3rem; margin-bottom: 4px; }

        /* --- CENTERED MODAL STYLES --- */
        .modal-overlay {
            position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0,0,0,0.85); z-index: 2000;
            display: none; align-items: center; justify-content: center;
            backdrop-filter: blur(4px);
        }
        .modal-overlay.active { display: flex; }
        
        .modal-content {
            background: var(--bg-card); width: 90%; max-width: 400px;
            border-radius: 24px; padding: 30px; border: 1px solid var(--border-color);
            box-shadow: 0 20px 50px rgba(0,0,0,0.5); animation: zoomIn 0.2s ease-out;
        }
        @keyframes zoomIn { from { opacity: 0; transform: scale(0.95); } to { opacity: 1; transform: scale(1); } }
        
        .form-group { margin-bottom: 15px; }
        .form-label { display: block; font-size: 0.9rem; color: var(--text-muted); margin-bottom: 8px; }
        .form-input { 
            width: 100%; background: var(--bg-body); border: 1px solid var(--border-color); 
            color: var(--text-main); padding: 14px; border-radius: 12px; font-family: inherit; font-size: 1rem;
        }
        .form-input:focus { border-color: var(--accent-blue); outline: none; }

        .btn-primary { 
            width: 100%; background: var(--text-main); color: var(--bg-body); 
            padding: 14px; border: none; border-radius: 12px; font-weight: 600; font-size: 1rem;
            margin-top: 15px; cursor: pointer; transition: transform 0.1s;
        }
        .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; }

        /* --- Alerts --- */
        .alert { padding: 10px 15px; border-radius: 8px; margin-bottom: 15px; font-size: 0.9rem; text-align: center; }
        .alert-success { background: rgba(46, 204, 113, 0.2); color: #2ecc71; border: 1px solid #2ecc71; }
        .alert-error { background: rgba(231, 76, 60, 0.2); color: #e74c3c; border: 1px solid #e74c3c; }

    </style>
</head>
<body>

    <header class="app-header">
        <span class="header-title">My Profile</span>
    </header>

    <div class="container">
        
        <c:if test="${param.success == 'profile_updated'}">
            <div class="alert alert-success">Profile updated successfully!</div>
        </c:if>
        <c:if test="${param.success == 'password_changed'}">
            <div class="alert alert-success">Password changed successfully!</div>
        </c:if>
        <c:if test="${param.error == 'wrong_password'}">
            <div class="alert alert-error">Incorrect current password.</div>
        </c:if>
        <c:if test="${param.error == 'update_failed'}">
            <div class="alert alert-error">Failed to update profile.</div>
        </c:if>

        <div class="profile-card">
            <div class="avatar"><i class="fa-solid fa-user"></i></div>
            <div class="user-name">
                <c:out value="${sessionScope.user.username}" default="Guest User"/>
            </div>
            <div class="user-email">
                <c:out value="${sessionScope.user.email}" default="guest@example.com"/>
            </div>
        </div>

        <div class="menu-group">
            <div class="menu-item" onclick="openModal('editProfileModal')">
                <div class="menu-left">
                    <i class="fa-solid fa-pen-to-square menu-icon"></i>
                    <span>Edit Profile</span>
                </div>
                <i class="fa-solid fa-chevron-right arrow"></i>
            </div>

            <div class="menu-item" onclick="openModal('changePasswordModal')">
                <div class="menu-left">
                    <i class="fa-solid fa-lock menu-icon"></i>
                    <span>Change Password</span>
                </div>
                <i class="fa-solid fa-chevron-right arrow"></i>
            </div>

            <div class="menu-item" onclick="toggleTheme()">
                <div class="menu-left">
                    <i class="fa-solid fa-moon menu-icon"></i>
                    <span>Dark Mode</span>
                </div>
                <label class="switch">
                    <input type="checkbox" id="themeSwitch">
                    <span class="slider"></span>
                </label>
            </div>
            
            <a href="downloadCsv" class="menu-item">
                <div class="menu-left">
                    <i class="fa-solid fa-file-csv menu-icon"></i>
                    <span>Export Data (CSV)</span>
                </div>
                <i class="fa-solid fa-chevron-right arrow"></i>
            </a>
        </div>

        <div class="menu-group">
            <a href="logout" class="menu-item logout" onclick="return confirm('Are you sure you want to log out?');">
                <div class="menu-left">
                    <i class="fa-solid fa-right-from-bracket menu-icon"></i>
                    <span>Log Out</span>
                </div>
            </a>
        </div>
        
        <div style="text-align: center; color: var(--text-muted); font-size: 0.8rem; margin-top: 10px;">
            v1.0.0 • Expense Tracker
        </div>
    </div>

    <div class="modal-overlay" id="editProfileModal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Edit Profile</h3>
                <i class="fa-solid fa-xmark" onclick="closeModal('editProfileModal')" style="font-size:1.2rem; cursor:pointer;"></i>
            </div>
            <form action="updateProfile" method="post">
                <div class="form-group">
                    <label class="form-label">Full Name</label>
                    <input type="text" class="form-input" name="username" value="${sessionScope.user.username}" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Email Address</label>
                    <input type="email" class="form-input" name="email" value="${sessionScope.user.email}" required>
                </div>
                <button type="submit" class="btn-primary">Update Profile</button>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="changePasswordModal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Change Password</h3>
                <i class="fa-solid fa-xmark" onclick="closeModal('changePasswordModal')" style="font-size:1.2rem; cursor:pointer;"></i>
            </div>
            <form action="changePassword" method="post">
                <div class="form-group">
                    <label class="form-label">Current Password</label>
                    <input type="password" class="form-input" name="currentPassword" required>
                </div>
                <div class="form-group">
                    <label class="form-label">New Password</label>
                    <input type="password" class="form-input" name="newPassword" required>
                </div>
                <button type="submit" class="btn-primary">Update Password</button>
            </form>
        </div>
    </div>

    <a href="add-transaction.jsp" class="fab">+</a>

    <nav class="bottom-nav">
        <a href="home" class="nav-item">
            <i class="fa-solid fa-house"></i>
            <span>Home</span>
        </a>
        <a href="analytics" class="nav-item">
            <i class="fa-solid fa-chart-pie"></i>
            <span>Charts</span>
        </a>
        <a href="profile.jsp" class="nav-item active">
            <i class="fa-solid fa-user"></i>
            <span>Profile</span>
        </a>
    </nav>

    <script>
        // --- Modal Logic ---
        function openModal(id) { document.getElementById(id).classList.add('active'); }
        function closeModal(id) { document.getElementById(id).classList.remove('active'); }
        
        // Close modal if clicked outside
        window.onclick = function(event) {
            if (event.target.classList.contains('modal-overlay')) {
                event.target.classList.remove('active');
            }
        }

        // --- Theme Logic ---
        const themeSwitch = document.getElementById('themeSwitch');
        function toggleTheme() {
            document.body.classList.toggle('light-mode');
            const isLight = document.body.classList.contains('light-mode');
            localStorage.setItem('theme', isLight ? 'light' : 'dark');
            themeSwitch.checked = !isLight; 
        }
        
        // Init theme state
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme === 'light') {
            document.body.classList.add('light-mode');
            themeSwitch.checked = false;
        } else {
            themeSwitch.checked = true;
        }
        
        themeSwitch.addEventListener('click', (e) => e.stopPropagation());
    </script>
</body>
</html>