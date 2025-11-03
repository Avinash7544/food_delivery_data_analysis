Food Delivery Data Analysis – SQL Project
📘 Project Overview

This project simulates a real-world food delivery business like Zomato or Swiggy.
It focuses on SQL-based data analysis to extract business insights from multiple interrelated tables:
customers, orders, restaurants, deliveries, and riders.

The goal is to help the business understand sales trends, customer behavior, delivery efficiency, and restaurant performance.

🧩 Dataset Details

The database consists of several tables:

Customers: Customer demographics and IDs

Orders: Order details, timestamps, and total amounts

Restaurants: Restaurant names, cities, and IDs

Deliveries: Delivery times, statuses, and rider assignments

Riders: Rider details and identifiers

🧠 Business Questions Answered

This project includes 19 analytical SQL queries answering practical business questions such as:

Top 5 Most Ordered Items by a customer in the last year

Most Popular Time Slot for orders (based on 2-hour intervals)

Average Order Value (AOV) per customer with more than 7 orders

High Value Customers with total spending over ₹1000

Orders Not Delivered – by restaurant and city

Restaurant Revenue Ranking within each city

Top 5 Restaurants by total revenue (city-wise)

Most Popular Dish in each city

Customer Retention: Customers who ordered in 2023 but not in 2024

Yearly Cancellation Rate Comparison (2024 vs 2025)

Average Delivery Time per Rider

Monthly Growth Ratio for each restaurant

Customer Segmentation: Gold vs Silver (based on AOV)

Rider Earnings: Monthly income (8% of delivered amount)

Peak Ordering Day for each restaurant

Customer Lifetime Value (CLV)

Monthly Sales Trends (month-over-month growth %)

Seasonal Item Popularity – identifying demand spikes

City Revenue Ranking for 2024

⚙️ SQL Concepts Used

Aggregate Functions: SUM, COUNT, AVG

Joins: INNER JOIN, LEFT JOIN

Window Functions: RANK(), LAG(), OVER (PARTITION BY …)

CTEs (Common Table Expressions) for modular and readable queries

Date Functions: YEAR(), MONTH(), DATEADD(), FORMAT()

Conditional Logic: CASE WHEN

Subqueries and Nested Queries for segmentation and comparisons

📊 Business Insights Derived

Identified top-performing restaurants and cities with highest revenue

Recognized seasonal food demand patterns

Segmented customers into Gold and Silver categories

Measured delivery performance and rider efficiency

Tracked monthly and yearly sales growth

Monitored order cancellation trends and restaurant consistency

🧰 Tools & Environment

Database: SQL Server

Language: SQL 
