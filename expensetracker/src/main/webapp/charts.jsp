<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
    <title>Analytics</title>
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        :root {
            /* Dark Mode (Default) */
            --bg-body: #050505; 
            --bg-card: #141414; 
            --border-color: #2a2a2a;
            --text-main: #ffffff; 
            --text-muted: #888888;
            --nav-height: 60px; 
            --bottom-nav-height: 70px;
            --accent-blue: #3498db; 
            --accent-red: #ff4757;
            --accent-green: #2ecc71;
            --shadow: 0 4px 20px rgba(0,0,0,0.5);
            --radius-card: 16px;
        }
        
        body.light-mode {
            --bg-body: #f4f6f8; 
            --bg-card: #ffffff; 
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
            padding-top: calc(var(--nav-height) + 24px);
            padding-bottom: calc(var(--bottom-nav-height) + 24px);
            padding-left: 20px; 
            padding-right: 20px;
            transition: background-color 0.3s ease, color 0.3s ease;
        }

        /* --- Header --- */
        .mobile-header {
            position: fixed; top: 0; left: 0; right: 0;
            height: var(--nav-height); 
            background-color: var(--bg-body); 
            border-bottom: 1px solid var(--border-color);
            display: flex; align-items: center; justify-content: space-between;
            padding: 0 24px; z-index: 1000;
        }
        .header-left { display: flex; align-items: center; gap: 16px; }
        .mobile-back { font-size: 1.25rem; color: var(--text-main); text-decoration: none; opacity: 0.8; }
        .mobile-title { font-weight: 600; font-size: 1rem; letter-spacing: 0.5px; }

        .theme-toggle {
            background: var(--bg-card); border: 1px solid var(--border-color);
            color: var(--text-main); width: 32px; height: 32px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer; transition: transform 0.2s;
        }

        /* --- Layout --- */
        .container { max-width: 1000px; margin: 0 auto; }
        .charts-grid { display: grid; grid-template-columns: repeat(12, 1fr); gap: 24px; }
        
        .chart-card {
            background-color: var(--bg-card); 
            border: 1px solid var(--border-color);
            border-radius: var(--radius-card); 
            padding: 24px; 
            display: flex; flex-direction: column;
        }

        .col-full { grid-column: span 12; }
        .col-half { grid-column: span 6; }

        .chart-header { margin-bottom: 20px; }
        .chart-title { font-size: 0.95rem; font-weight: 600; color: var(--text-main); }
        .chart-subtitle { font-size: 0.75rem; color: var(--text-muted); font-weight: 400; margin-top: 4px; display: block; }
        .canvas-wrapper { position: relative; width: 100%; flex-grow: 1; min-height: 200px; }

        /* --- Calendar CSS --- */
        .calendar-header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 15px; padding-bottom: 10px;
            border-bottom: 1px solid var(--border-color);
        }
        .week-days { display: grid; grid-template-columns: repeat(7, 1fr); margin-bottom: 10px; }
        .week-day { text-align: center; font-size: 0.75rem; color: var(--text-muted); font-weight: 500; }
        
        .calendar-grid { display: grid; grid-template-columns: repeat(7, 1fr); gap: 8px; }
        
        .day-cell {
            aspect-ratio: 1; display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            border-radius: 8px;
            background-color: rgba(255, 255, 255, 0.05); /* Visible bg */
            font-size: 0.85rem; color: var(--text-main);
            position: relative; 
        }
        
        .day-cell.today {
            background-color: var(--accent-blue);
            color: #fff; font-weight: 700;
        }
        
        .dot {
            width: 5px; height: 5px; border-radius: 50%;
            background-color: var(--accent-red); margin-top: 4px;
            opacity: 0;
        }
        .day-cell.has-spend .dot { opacity: 1; }
        .day-cell.today.has-spend .dot { background-color: #fff; }

        /* --- Bottom Nav (Matches Home) --- */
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
        .nav-item.active { color: var(--accent-green); } /* Green active state */
        .nav-item i { font-size: 1.3rem; margin-bottom: 4px; }

        /* --- Responsive --- */
        @media (max-width: 900px) {
            .charts-grid { display: flex; flex-direction: column; gap: 20px; }
            .col-half { width: 100%; }
            .chart-card { padding: 20px; }
        }
    </style>
</head>
<body>
    
    <div class="mobile-header">
        <div class="header-left">
            <a href="home" class="mobile-back">&#8592;</a>
            <span class="mobile-title">Analytics</span>
        </div>
        <button class="theme-toggle" onclick="toggleTheme()" id="themeBtn">&#9789;</button>
    </div>

    <div class="container">
        <div class="charts-grid">
            
            <div class="chart-card col-full">
                <div class="chart-header">
                    <div class="chart-title">Weekly Spending</div>
                    <span class="chart-subtitle">Last 7 days trends</span>
                </div>
                <div class="canvas-wrapper" style="height: 220px;">
                    <canvas id="trendChart"></canvas>
                </div>
            </div>

            <div class="chart-card col-half">
                <div class="calendar-header">
                    <span class="chart-title">Activity Log</span>
                    <span style="font-size: 0.8rem; color: var(--text-muted);" id="currentMonthName"></span>
                </div>
                <div class="week-days">
                    <div class="week-day">S</div><div class="week-day">M</div><div class="week-day">T</div>
                    <div class="week-day">W</div><div class="week-day">T</div><div class="week-day">F</div>
                    <div class="week-day">S</div>
                </div>
                <div class="calendar-grid" id="calendarGrid"></div>
            </div>

            <div class="chart-card col-half">
                <div class="chart-header">
                    <div class="chart-title">Distribution</div>
                    <span class="chart-subtitle">Expense by category</span>
                </div>
                <c:if test="${empty categoryLabelsJson || categoryLabelsJson == '[]'}">
                     <div style="display: flex; align-items: center; justify-content: center; height: 100%; color: var(--text-muted); font-size: 0.9rem;">
                        No data available
                     </div>
                </c:if>
                <c:if test="${not empty categoryLabelsJson && categoryLabelsJson != '[]'}">
                    <div class="canvas-wrapper" style="height: 220px;">
                        <canvas id="doughnutChart"></canvas>
                    </div>
                </c:if>
            </div>

            <c:if test="${not empty categoryLabelsJson && categoryLabelsJson != '[]'}">
                <div class="chart-card col-full">
                    <div class="chart-header">
                        <div class="chart-title">Category Breakdown</div>
                        <span class="chart-subtitle">Detailed comparison</span>
                    </div>
                    <div class="canvas-wrapper" style="height: 200px;">
                        <canvas id="barChart"></canvas>
                    </div>
                </div>
            </c:if>

        </div>
    </div>

    <nav class="bottom-nav">
        <a href="home" class="nav-item">
            <i class="fa-solid fa-house"></i>
            <span>Home</span>
        </a>
        <a href="analytics" class="nav-item active">
            <i class="fa-solid fa-chart-pie"></i>
            <span>Charts</span>
        </a>
        <a href="profile.jsp" class="nav-item">
            <i class="fa-solid fa-user"></i>
            <span>Profile</span>
        </a>
    </nav>

    <script>
        // --- Theme Logic ---
        function getThemeColors() {
            const isLight = document.body.classList.contains('light-mode');
            return { 
                text: isLight ? '#0f172a' : '#f4f4f5', 
                grid: isLight ? '#f1f5f9' : '#27272a',
                accent: isLight ? '#2563eb' : '#3b82f6'
            };
        }

        function toggleTheme() {
            document.body.classList.toggle('light-mode');
            const isLight = document.body.classList.contains('light-mode');
            localStorage.setItem('theme', isLight ? 'light' : 'dark');
            document.getElementById('themeBtn').innerHTML = isLight ? '&#9728;' : '&#9789;';
            location.reload(); 
        }

        if (localStorage.getItem('theme') === 'light') {
            document.body.classList.add('light-mode');
            document.getElementById('themeBtn').innerHTML = '&#9728;';
        }

        const colors = getThemeColors();
        Chart.defaults.font.family = "'Poppins', sans-serif";
        Chart.defaults.font.size = 11;
        Chart.defaults.color = colors.text;
        Chart.defaults.scale.grid.color = 'transparent'; 

        // Data Parsing
        let labels = [], dataValues = [];
        try {
            const rawLabels = '<c:out value="${categoryLabelsJson}" escapeXml="false"/>';
            const rawData = '<c:out value="${categoryAmountsJson}" escapeXml="false"/>';
            if (rawLabels) labels = JSON.parse(rawLabels);
            if (rawData) dataValues = JSON.parse(rawData);
        } catch (e) {}

        const palette = ['#3b82f6', '#8b5cf6', '#ec4899', '#f43f5e', '#f97316', '#eab308', '#22c55e', '#14b8a6'];

        // --- Trend Chart ---
        const ctxTrend = document.getElementById('trendChart').getContext('2d');
        let gradient = ctxTrend.createLinearGradient(0, 0, 0, 300);
        gradient.addColorStop(0, colors.accent + '40'); 
        gradient.addColorStop(1, colors.accent + '00');

        new Chart(ctxTrend, {
            type: 'line',
            data: {
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'], 
                datasets: [{
                    label: 'Spent',
                    data: [120, 190, 30, 50, 20, 300, 100], 
                    borderColor: colors.accent,
                    backgroundColor: gradient,
                    borderWidth: 2,
                    pointRadius: 0,
                    pointHoverRadius: 6,
                    fill: true,
                    tension: 0.4 
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { x: { display: false }, y: { display: false } }
            }
        });

        // --- Doughnut & Bar Charts ---
        if (labels.length > 0) {
            new Chart(document.getElementById('doughnutChart'), {
                type: 'doughnut',
                data: { labels: labels, datasets: [{ data: dataValues, backgroundColor: palette, borderWidth: 0, hoverOffset: 4 }] },
                options: { 
                    responsive: true, maintainAspectRatio: false, 
                    plugins: { legend: { position: 'right', labels: { boxWidth: 8, usePointStyle: true } } }, 
                    cutout: '75%' 
                }
            });

            new Chart(document.getElementById('barChart'), {
                type: 'bar',
                data: { labels: labels, datasets: [{ label: 'Amount', data: dataValues, backgroundColor: palette, borderRadius: 6 }] },
                options: { 
                    responsive: true, maintainAspectRatio: false, 
                    plugins: { legend: { display: false } }, 
                    scales: { 
                        x: { grid: { display: false } },
                        y: { grid: { color: colors.grid, borderDash: [5, 5] }, border: { display: false } }
                    } 
                }
            });
        }

        // --- Updated Calendar Logic ---
        function renderCalendar() {
            const date = new Date();
            const year = date.getFullYear();
            const month = date.getMonth(); 
            
            const monthNames = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
            document.getElementById('currentMonthName').innerText = monthNames[month];

            const firstDay = new Date(year, month, 1).getDay(); 
            const daysInMonth = new Date(year, month + 1, 0).getDate();
            const grid = document.getElementById('calendarGrid');
            grid.innerHTML = "";

            // --- REAL DATA PARSING ---
            let spendingDays = [];
            try {
                // Get data from Java Servlet
                const rawDays = '<c:out value="${spendingDaysJson}" default="[]"/>'; 
                spendingDays = JSON.parse(rawDays);
            } catch (e) {
                console.log("No calendar data found");
            }

            for (let i = 0; i < firstDay; i++) {
                const emptyCell = document.createElement('div');
                emptyCell.className = 'day-cell empty';
                grid.appendChild(emptyCell);
            }

            const today = date.getDate();
            for (let i = 1; i <= daysInMonth; i++) {
                const cell = document.createElement('div');
                cell.className = 'day-cell';
                
                if (i === today) cell.classList.add('today');
                if (spendingDays.includes(i)) cell.classList.add('has-spend');

                cell.innerHTML = `<span>${i}</span><div class="dot"></div>`;
                grid.appendChild(cell);
            }
        }
        renderCalendar();
    </script>
</body>
</html>