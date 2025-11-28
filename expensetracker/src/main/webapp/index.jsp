<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Expense Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --bg-body: #050505; --bg-card: #141414;
            --text-main: #ffffff; --text-muted: #888888;
            --accent-green: #2ecc71; --accent-red: #ff4757;
            --accent-yellow: #f1c40f; --accent-blue: #3498db;
            --border-color: #2a2a2a;
        }

        /* --- ADDED: LIGHT MODE COLORS --- */
        body.light-mode {
            --bg-body: #f4f6f8; --bg-card: #ffffff;
            --text-main: #2d3748; --text-muted: #718096;
            --accent-blue: #3182ce; --accent-red: #e53e3e;
            --border-color: #e0e0e0;
        }

        body {
            background-color: var(--bg-body); color: var(--text-main);
            font-family: 'Poppins', sans-serif; margin: 0; padding: 20px;
            padding-bottom: 90px; /* Space for bottom nav */
            overflow-x: hidden; 
            transition: background-color 0.3s ease, color 0.3s ease;
        }

        h2 { font-size: 1.1rem; font-weight: 600; margin-bottom: 15px; color: var(--text-muted); }

        .card {
            background-color: var(--bg-card); border: 1px solid var(--border-color);
            border-radius: 16px; padding: 20px; margin-bottom: 20px;
        }

        /* --- ADDED: HEADER STYLES --- */
        .mobile-header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 20px; padding-top: 5px;
        }
        .header-title { font-size: 1.4rem; font-weight: 600; margin: 0; }
        
        .theme-toggle {
            background: var(--bg-card); border: 1px solid var(--border-color);
            color: var(--text-main); width: 38px; height: 38px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer; transition: transform 0.2s; font-size: 1.1rem;
        }
        .theme-toggle:active { transform: scale(0.9); }

        /* --- 1. MODERN OVERVIEW CARDS --- */
        .summary-grid {
            display: flex; gap: 12px; width: 100%;
        }
        
        .stat-box {
            flex: 1; min-width: 0;
            background: #18181b; 
            border-radius: 16px;
            padding: 20px 10px; /* Compact padding for mobile */
            position: relative; overflow: hidden;
            border: 1px solid #27272a;
            display: flex; flex-direction: column; justify-content: center;
            transition: transform 0.2s;
        }
        .stat-box:active { transform: scale(0.98); }

        /* Color Borders */
        .box-income { border-bottom: 3px solid var(--accent-green); }
        .box-expense { border-bottom: 3px solid var(--accent-red); }
        .box-balance { border-bottom: 3px solid var(--accent-blue); }

        .stat-label {
            color: #a1a1aa; font-size: 0.65rem; font-weight: 500;
            text-transform: uppercase; letter-spacing: 1px; margin-bottom: 5px;
            z-index: 2; position: relative;
        }

        .stat-value {
            font-size: 1rem; font-weight: 600;
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
            z-index: 2; position: relative;
        }

        /* Background Icons */
        .bg-icon {
            position: absolute; right: -5px; bottom: -10px;
            font-size: 3rem; opacity: 0.08; transform: rotate(-10deg);
            z-index: 1; pointer-events: none;
        }

        /* Text Glow Colors */
        .val-green { color: var(--accent-green); text-shadow: 0 0 15px rgba(46, 204, 113, 0.15); }
        .val-red { color: var(--accent-red); text-shadow: 0 0 15px rgba(255, 71, 87, 0.15); }
        .val-blue { color: var(--accent-blue); text-shadow: 0 0 15px rgba(52, 152, 219, 0.15); }

        /* Desktop Adjustments */
        @media (min-width: 400px) {
            .stat-value { font-size: 1.3rem; }
            .stat-label { font-size: 0.75rem; }
            .stat-box { padding: 25px 15px; }
        }

        /* --- 2. BUDGET STYLES --- */
        .budget-item { margin-bottom: 15px; }
        .budget-header { display: flex; justify-content: space-between; font-size: 0.85rem; margin-bottom: 5px; }
        .progress-track {
            background: var(--border-color); height: 8px; width: 100%; border-radius: 4px; overflow: hidden;
        }
        .progress-fill { height: 100%; border-radius: 4px; transition: width 0.5s ease; }
        .fill-green { background-color: var(--accent-green); }
        .fill-red { background-color: var(--accent-red); }

        /* Budget Actions */
        .budget-actions { display: inline-flex; gap: 10px; margin-left: 10px; opacity: 0.5; transition: opacity 0.2s; }
        .budget-item:hover .budget-actions { opacity: 1; }
        .b-btn { cursor: pointer; font-size: 0.8rem; color: var(--text-muted); text-decoration: none; }
        .b-btn:hover { color: var(--text-main); }
        .b-edit:hover { color: var(--accent-blue); }
        .b-delete:hover { color: var(--accent-red); }

        /* --- 3. TRANSACTIONS LIST --- */
        .date-header {
            font-size: 0.75rem; color: var(--text-muted); font-weight: 700;
            text-transform: uppercase; letter-spacing: 1px;
            margin: 25px 0 10px 0;
        }

        .list-item-wrapper {
            position: relative; overflow: hidden;
            border-bottom: 1px solid var(--border-color);
            cursor: pointer; 
        }
        
        .swipe-actions {
            position: absolute; top: 0; bottom: 0; right: 0;
            width: 140px; display: flex;
        }
        .swipe-btn {
            flex: 1; display: flex; align-items: center; justify-content: center;
            color: #fff; text-decoration: none; font-size: 1.1rem;
        }
        .swipe-edit { background-color: var(--accent-blue); }
        .swipe-delete { background-color: var(--accent-red); }

        .transaction-item {
            position: relative;
            background-color: var(--bg-card); 
            z-index: 2;
            display: flex; align-items: center; padding: 12px 0;
            transition: transform 0.2s ease-out, background-color 0.3s;
        }

      /* GLOBAL HOVER FIX: Show buttons on hover for ALL screen sizes */
.list-item-wrapper:hover .transaction-item {
    transform: translateX(-140px); /* Slides left when you put mouse over it */
}

        .cat-icon {
            width: 42px; height: 42px; background-color: #1f1f1f;
            border-radius: 50%; display: flex; align-items: center; justify-content: center;
            margin-right: 15px; font-size: 1.1rem; color: #ddd;
        }

        .t-details { flex-grow: 1; }
        .t-title { font-size: 0.95rem; font-weight: 500; text-transform: capitalize; margin-bottom: 2px; }
        .t-cat { font-size: 0.75rem; color: var(--text-muted); }
        
        .text-green { color: var(--accent-green); }
        .text-red { color: var(--accent-red); }
        .t-amount { font-weight: 600; font-size: 1rem; }

        /* --- PAGINATION & FAB --- */
        .pagination-container {
            display: flex; justify-content: center; align-items: center;
            margin-top: 20px; gap: 15px;
        }
        .page-btn {
            background: var(--bg-card); border: 1px solid var(--border-color); color: var(--text-main);
            padding: 8px 16px; border-radius: 20px; text-decoration: none;
            font-size: 0.8rem;
        }
        .page-info { font-size: 0.8rem; color: var(--text-muted); }

        .fab {
            position: fixed; bottom: 85px; right: 20px;
            width: 55px; height: 55px; background: var(--text-main); color: var(--bg-body);
            border-radius: 50%; display: flex; align-items: center; justify-content: center;
            font-size: 26px; text-decoration: none; box-shadow: 0 4px 15px rgba(0,0,0,0.5);
            z-index: 100;
        }
        
        .empty-state { text-align: center; padding: 40px 20px; color: var(--text-muted); }
        .empty-state i { font-size: 2.5rem; margin-bottom: 10px; opacity: 0.3; }

        /* --- BOTTOM NAV --- */
        .bottom-nav {
            position: fixed; bottom: 0; left: 0; right: 0;
            background-color: var(--bg-card); border-top: 1px solid var(--border-color);
            display: flex; justify-content: space-around; padding: 12px 0;
            z-index: 1000;
        }
        .nav-item {
            color: var(--text-muted); text-decoration: none;
            display: flex; flex-direction: column; align-items: center;
            font-size: 0.75rem; transition: color 0.3s;
        }
        .nav-item.active { color: var(--accent-green); }
        .nav-item i { font-size: 1.3rem; margin-bottom: 4px; }

        /* --- CENTERED MODAL --- */
        .modal-overlay {
            position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0,0,0,0.85); z-index: 2000;
            display: none; 
            align-items: center; /* Center Vertically */
            justify-content: center; /* Center Horizontally */
            backdrop-filter: blur(4px);
        }
        .modal-overlay.active { display: flex; }
        
        .modal-content {
            background: var(--bg-card); 
            width: 90%; max-width: 400px;
            border-radius: 24px; padding: 30px;
            border: 1px solid var(--border-color);
            box-shadow: 0 20px 50px rgba(0,0,0,0.5);
            animation: zoomIn 0.2s ease-out;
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
        .btn-primary:active { transform: scale(0.98); }
        .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; }

    </style>
</head>
<body>

    <div class="mobile-header">
        <h1 class="header-title">Dashboard</h1>
        <button class="theme-toggle" onclick="toggleTheme()" id="themeBtn">
            <i class="fa-solid fa-moon"></i>
        </button>
    </div>

    <div class="card">
        <h2>Overview</h2>
        <div class="summary-grid">
            
            <div class="stat-box box-income">
                <i class="fa-solid fa-arrow-trend-up bg-icon" style="color: var(--accent-green);"></i>
                <span class="stat-label">Income</span>
                <div class="stat-value val-green">
                    <fmt:formatNumber value="${totalIncome}" type="currency" currencySymbol="₹" minFractionDigits="0"/>
                </div>
            </div>

            <div class="stat-box box-expense">
                <i class="fa-solid fa-arrow-trend-down bg-icon" style="color: var(--accent-red);"></i>
                <span class="stat-label">Expense</span>
                <div class="stat-value val-red">
                    <fmt:formatNumber value="${totalExpense}" type="currency" currencySymbol="₹" minFractionDigits="0"/>
                </div>
            </div>

            <div class="stat-box box-balance" style="position: relative;">
                <i class="fa-solid fa-pen-to-square" 
                   onclick="openModal('adjustBalanceModal')" 
                   style="position: absolute; top: 15px; right: 15px; font-size: 1rem; cursor: pointer; color: rgba(255,255,255,0.5); z-index: 10;">
                </i>
                <i class="fa-solid fa-wallet bg-icon" style="color: var(--accent-blue);"></i>
                <span class="stat-label">Balance</span>
                <div class="stat-value val-blue">
                    <fmt:formatNumber value="${totalBalance}" type="currency" currencySymbol="₹" minFractionDigits="0"/>
                </div>
            </div>

        </div>
    </div>

    <div class="card">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 15px;">
            <h2 style="margin:0;">Monthly Budgets</h2>
            <i class="fa-solid fa-gear" onclick="openBudgetModal()" style="cursor:pointer; color: var(--text-muted); font-size: 1.1rem;"></i>
        </div>
        
        <c:forEach var="b" items="${budgetList}">
             <div class="budget-item">
                <div class="budget-header">
                    <div style="display:flex; align-items:center;">
                        <span>${b.category}</span>
                        <div class="budget-actions">
                            <i class="fa-solid fa-pen b-btn b-edit" 
                               onclick="editBudget('${b.category}', '${b.limitAmount}')" 
                               title="Edit"></i>
                            <a href="deleteBudget?id=${b.id}" class="b-btn b-delete" 
                               onclick="return confirm('Delete budget for ${b.category}?')" 
                               title="Delete">
                               <i class="fa-solid fa-trash"></i>
                            </a>
                        </div>
                    </div>

                    <span style="color:${b.isOverBudget() ? 'var(--accent-red)' : 'var(--accent-green)'}">
                        <fmt:formatNumber value="${b.remainingAmount}" type="currency" currencySymbol="₹" minFractionDigits="0"/> left
                    </span>
                </div>
                <div class="progress-track">
                    <div class="progress-fill ${b.isOverBudget() ? 'fill-red' : 'fill-green'}" style="width: ${b.percentage}%;"></div>
                </div>
            </div>
        </c:forEach>

        <c:if test="${empty budgetList}">
            <div class="empty-state" style="padding: 10px 0; font-size: 0.85rem;">
                <p>No budgets set yet.</p>
                <small>Tap the gear icon to add one.</small>
            </div>
        </c:if>
    </div>

    <div class="card" style="padding: 0; background: transparent; border: none; box-shadow: none;">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 10px; padding: 0 5px;">
            <h2 style="margin:0;">Recent</h2>
            <a href="downloadCsv" title="Export CSV" style="color:var(--text-main); opacity:0.7;"><i class="fa-solid fa-file-arrow-down"></i></a>
        </div>

        <div style="background-color: var(--bg-card); border: 1px solid var(--border-color); border-radius: 16px; padding: 0 20px 20px 20px;">
            
            <c:if test="${empty transactionsList}">
                <div class="empty-state">
                    <i class="fa-solid fa-receipt"></i>
                    <p>No transactions yet</p>
                </div>
            </c:if>

            <c:set var="prevDate" value="" scope="page" />

            <c:forEach var="t" items="${transactionsList}">
                <fmt:formatDate value="${t.transactionDate}" pattern="MMM dd, yyyy" var="currDateStr" />
                
                <c:if test="${currDateStr != prevDate}">
                    <div class="date-header">
                        <fmt:formatDate value="${t.transactionDate}" pattern="MMM dd" />
                    </div>
                    <c:set var="prevDate" value="${currDateStr}" />
                </c:if>

                <div class="list-item-wrapper">
                    <div class="swipe-actions">
                        <a href="editTransaction?id=${t.id}" class="swipe-btn swipe-edit"><i class="fa-solid fa-pen"></i></a>
                        <a href="deleteTransaction?id=${t.id}" class="swipe-btn swipe-delete" onclick="return confirm('Delete this transaction?')"><i class="fa-solid fa-trash"></i></a>
                    </div>

                    <div class="transaction-item swipeable">
                        <div class="cat-icon">
                            <c:choose>
                                <c:when test="${fn:containsIgnoreCase(t.category, 'food')}"><i class="fa-solid fa-utensils"></i></c:when>
                                <c:when test="${fn:containsIgnoreCase(t.category, 'travel')}"><i class="fa-solid fa-bus"></i></c:when>
                                <c:when test="${fn:containsIgnoreCase(t.category, 'shop')}"><i class="fa-solid fa-bag-shopping"></i></c:when>
                                <c:when test="${fn:containsIgnoreCase(t.category, 'recharge')}"><i class="fa-solid fa-mobile-screen"></i></c:when>
                                <c:otherwise><i class="fa-solid fa-tag"></i></c:otherwise>
                            </c:choose>
                        </div>
                        <div class="t-details">
                            <div class="t-title">${t.description}</div>
                            <div class="t-cat">${t.category}</div>
                        </div>
                        <div class="t-amount ${t.type == 'Income' ? 'text-green' : 'text-red'}">
                            ${t.type == 'Income' ? '+' : '-'} <fmt:formatNumber value="${t.amount}" type="currency" currencySymbol="₹" minFractionDigits="0"/>
                        </div>
                    </div>
                </div>
            </c:forEach>

            <c:if test="${totalPages > 1}">
                <div class="pagination-container">
                    <c:if test="${currentPage > 1}">
                        <a href="?page=${currentPage - 1}" class="page-btn"><i class="fa-solid fa-chevron-left"></i> Prev</a>
                    </c:if>
                    <span class="page-info">${currentPage} / ${totalPages}</span>
                    <c:if test="${currentPage < totalPages}">
                        <a href="?page=${currentPage + 1}" class="page-btn">Next <i class="fa-solid fa-chevron-right"></i></a>
                    </c:if>
                </div>
            </c:if>
        </div>
    </div>

    <a href="add-transaction.jsp" class="fab">+</a>

    <nav class="bottom-nav">
        <a href="home" class="nav-item active">
            <i class="fa-solid fa-house"></i>
            <span>Home</span>
        </a>
        <a href="analytics" class="nav-item">
            <i class="fa-solid fa-chart-pie"></i>
            <span>Charts</span>
        </a>
        <a href="profile.jsp" class="nav-item">
            <i class="fa-solid fa-user"></i>
            <span>Profile</span>
        </a>
    </nav>

    <div class="modal-overlay" id="budgetModal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Set Budget</h3>
                <i class="fa-solid fa-xmark" onclick="closeBudgetModal()" style="font-size:1.2rem; cursor:pointer;"></i>
            </div>
            
            <form action="saveBudget" method="post">
                <div class="form-group">
                    <label class="form-label">Category</label>
                    <select class="form-input" name="category" required>
                        <option value="Food & Dining">Food & Dining</option>
                        <option value="Travel">Travel</option>
                        <option value="Shopping">Shopping</option>
                        <option value="Recharge">Recharge</option>
                        <option value="Utilities">Utilities</option>
                        <option value="Other">Other</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label class="form-label">Monthly Limit (₹)</label>
                    <input type="number" class="form-input" name="limitAmount" placeholder="5000" step="0.01" required>
                </div>
                
                <button type="submit" class="btn-primary">Save Limit</button>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="adjustBalanceModal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Correct Balance</h3>
                <i class="fa-solid fa-xmark" onclick="closeModal('adjustBalanceModal')" style="font-size:1.2rem; cursor:pointer;"></i>
            </div>
            <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 20px;">
                Enter the actual amount you have right now. A transaction will be created to adjust the difference.
            </p>
            <form action="adjustBalance" method="post">
                <div class="form-group">
                    <label class="form-label">Actual Current Balance (₹)</label>
                    <input type="number" class="form-input" name="newBalance" placeholder="Ex: 5000" step="0.01" required>
                </div>
                <button type="submit" class="btn-primary">Update Balance</button>
            </form>
        </div>
    </div>
    <script>
        // Keep existing functions so old code doesn't break
        function openBudgetModal() { document.getElementById('budgetModal').classList.add('active'); }
        function closeBudgetModal() { document.getElementById('budgetModal').classList.remove('active'); }
        
        // START ADDED: Generic functions for the new modal
        function openModal(id) { document.getElementById(id).classList.add('active'); }
        function closeModal(id) { document.getElementById(id).classList.remove('active'); }
        // END ADDED

        function editBudget(category, amount) {
            openBudgetModal();
            const form = document.querySelector('#budgetModal form');
            form.querySelector('select[name="category"]').value = category;
            form.querySelector('input[name="limitAmount"]').value = amount;
        }

        // EDITED: Updated to close ANY modal on outside click
        window.onclick = function(event) {
            if (event.target.classList.contains('modal-overlay')) {
                event.target.classList.remove('active');
            }
        }

        // --- ADDED: THEME TOGGLE LOGIC ---
        function toggleTheme() {
            document.body.classList.toggle('light-mode');
            const isLight = document.body.classList.contains('light-mode');
            localStorage.setItem('theme', isLight ? 'light' : 'dark');
            updateThemeIcon(isLight);
        }

        function updateThemeIcon(isLight) {
            const btn = document.getElementById('themeBtn');
            if(isLight) {
                btn.innerHTML = '<i class="fa-solid fa-sun"></i>';
                // btn.style.color = 'var(--text-main)'; // Optional overrides
            } else {
                btn.innerHTML = '<i class="fa-solid fa-moon"></i>';
            }
        }

        // Init Theme from LocalStorage
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme === 'light') {
            document.body.classList.add('light-mode');
            updateThemeIcon(true);
        } else {
            updateThemeIcon(false);
        }

        // Swipe Logic
        document.addEventListener('DOMContentLoaded', () => {
            const listItems = document.querySelectorAll('.swipeable');
            listItems.forEach(item => {
                let startX = 0, currentX = 0, isDragging = false;
                const maxSwipe = -140; 
                item.addEventListener('touchstart', (e) => {
                    startX = e.touches[0].clientX; isDragging = true;
                    listItems.forEach(el => { if(el !== item) el.style.transform = `translateX(0px)`; });
                }, {passive: true});
                item.addEventListener('touchmove', (e) => {
                    if (!isDragging) return;
                    const diff = e.touches[0].clientX - startX;
                    if (diff < 0 && diff > maxSwipe - 50) item.style.transform = `translateX(${diff}px)`;
                }, {passive: true});
                item.addEventListener('touchend', (e) => {
                    isDragging = false;
                    const currentTransform = parseInt(item.style.transform.replace('translateX(', '').replace('px)', '') || 0);
                    if (currentTransform < -50) item.style.transform = `translateX(${maxSwipe}px)`;
                    else item.style.transform = `translateX(0px)`;
                });
            });
        });
    </script>
</body>
</html>