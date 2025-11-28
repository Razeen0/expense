package com.expensetracker.listener;

import java.sql.Driver;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Enumeration;

import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

@WebListener // This automatically registers the listener
public class DBConnectionListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        // This will load the driver when the app starts
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            sce.getServletContext().log("Could not load MySQL driver", e);
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // This is the important part: it runs when the app stops
        
        // 1. Deregister the JDBC driver
        Enumeration<Driver> drivers = DriverManager.getDrivers();
        while (drivers.hasMoreElements()) {
            Driver driver = drivers.nextElement();
            if (driver.getClass().getClassLoader() == getClass().getClassLoader()) {
                try {
                    DriverManager.deregisterDriver(driver);
                    sce.getServletContext().log("Deregistered MySQL driver: " + driver);
                } catch (SQLException ex) {
                    sce.getServletContext().log("Error deregistering MySQL driver", ex);
                }
            }
        }
        
        // 2. Manually stop the MySQL cleanup thread
        try {
            AbandonedConnectionCleanupThread.checkedShutdown();
            sce.getServletContext().log("MySQL abandoned connection cleanup thread shut down.");
        } catch (Exception e) {
            sce.getServletContext().log("Error shutting down MySQL cleanup thread", e);
        }
    }
}