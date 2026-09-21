# E-Commerce Revenue & Customer Retention Analysis

## 📌 Project Overview
This project analyzes multi-table transactional e-commerce data using MySQL to uncover primary revenue drivers, customer lifetime value (LTV) distribution, repeat purchase velocity, and retention drop-offs over time.

---

## 🛠️ Tech Stack & Key Concepts
* **Database Engine:** MySQL
* **Core Concepts:** Relational Database Design, Primary/Foreign Key Relationships, Multi-Table Joins, CTEs, Data Aggregations
* **Window Functions:** `DENSE_RANK()`, `ROW_NUMBER()`, `LAG()`
* **Analytics Applications:** Customer Lifetime Value (LTV) Segmentation, 45-Day Cohort Retention Tracking, Product Margin Contribution

---

## 📂 Repository Structure
```text
├── schema.sql           # Database initialization, table definitions, foreign keys & seed data
├── queries.sql          # Analytical queries (CTEs, window functions, retention models)
└── README.md            # Project documentation and summary
