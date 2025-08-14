# 🛒 Olist E-Commerce SQL Analysis
### Dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## 📌 Project Overview
This project analyzes the *Olist Brazilian E-Commerce Public Dataset* using SQL Server Management Studio (SSMS) and T-SQL.  
The goal is to extract actionable business insights from real transactional data, covering sales, customers, sellers, products, delivery performance, and payment behavior.  

Over the course of this analysis, I solved *15 real-world business problems*, ranging from beginner-friendly queries to advanced SQL challenges involving multiple joins, subqueries, date calculations, and aggregations.


---
## Database Diagram
<img width="1416" height="896" alt="Image" src="https://github.com/user-attachments/assets/f032ad5e-7855-4575-8105-54aca9acbf2e" />

---

## 📂 Dataset Description
The dataset contains *8 interrelated tables*:

| Table Name      | Description |
|-----------------|-------------|
| *orders*      | Order-level details including order ID, customer ID, order status, timestamps for purchase, approval, shipping, and delivery. |
| *order_items* | Product-level data per order, including seller ID, price, freight value, and shipping date. |
| *customers*   | Customer demographic details including city, state, and unique customer IDs. |
| *geolocation* | Mapping of Brazilian zip codes to geographic coordinates (latitude & longitude). |
| *reviews*     | Customer reviews including review score, title, comment, and review date. |
| *sellers*     | Seller details such as location and unique seller IDs. |
| *products*    | Product information including category, physical dimensions, and weight. |
| *payments*    | Payment details including method, number of installments, and payment value. |

---

## 🎯 Business Problems Solved
1. *Top States by Unique Customers* – Identify the five states with the highest number of unique customers.  
2. *Heaviest Products* – List the 10 heaviest products sold in the past year.  
3. *Single-Order Customers* – Count customers who placed exactly one order last year.  
4. *High Revenue Sellers* – Find sellers who generated more than 50k revenue in the last 6 months.  
5. *Low Review Score States* – Identify states with the lowest average review score.  
6. *Highest Delivery Delays* – Find top 5 sellers with the highest average delivery delays (in days).  
7. *Popular Payment Method* – Determine the most common payment method for orders above $1000.  
8. *Top Revenue Categories with Good Reviews* – Identify product categories that bring in the most revenue and have above-average review scores.  
9. *Low Rating Products* – Find products with the highest percentage of low ratings (1 or 2 stars).  
10. *Repeat Purchase Segments* – Determine which customer segments (by state) have the highest repeat purchase rate.  
11. *Multi-Seller Orders* – Count orders containing items from more than 3 distinct sellers.  
12. *Delivery Delay vs Review Score Correlation* – Check if there is a correlation between late deliveries and low review scores.  
13. *Seasonal Sales* – Find product categories with the biggest sales spike during November–December.  
14. *Top Spending Customers* – List the top 20 customers by total spending since they joined.  
15. *Inactive Sellers* – Identify sellers who have not had any sales in the last 3 months.

---

## 🛠 Skills & Techniques Used
- *SQL Joins*: INNER JOIN, LEFT JOIN, RIGHT JOIN, multi-table joins  
- *Aggregate Functions*: SUM(), COUNT(), AVG(), MAX(), MIN()  
- *Grouping & Filtering*: GROUP BY, HAVING, conditional filters  
- *Date & Time Functions*: DATEADD(), DATEDIFF(), MONTH(), YEAR()  
- *Subqueries*: EXISTS, NOT EXISTS, correlated subqueries  
- *Window Functions*: RANK(), DENSE_RANK(), ROW_NUMBER()  
- *Conditional Logic*: CASE WHEN statements for categorization  
- *Data Cleaning*: Handling NULLs and ensuring unique values  

---

## 👨‍💻 About Me
*Name:* Adarsh Reji  
*Email:* adarshvr67@gmail.com  
*LinkedIn:* [linkedin.com/in/your-profile]([https://linkedin.com/in/your-profile](https://www.linkedin.com/in/adarsh-vr96))  
*GitHub:* [github.com/yourusername]([https://github.com/yourusername](https://github.com/Adarshvr-96))  

---

## 📜 License
This project uses publicly available data and is for educational and portfolio purposes only.
