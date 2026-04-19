CREATE DATABASE telecom_db;
USE telecom_db

SELECT * FROM customers

SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM network_usage;
SELECT COUNT(*) FROM network_issues;
SELECT COUNT(*) FROM billing;

--Create Relationships
ALTER TABLE network_usage
ADD CONSTRAINT fk_usage_customer
FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

ALTER TABLE network_issues
ADD CONSTRAINT fk_issues_customer
FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

ALTER TABLE billing
ADD CONSTRAINT fk_billing_customer
FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

--JOIN All Tables
SELECT 
    c.customer_id,
    c.city,
    u.network_type,
    i.issue_type,
    i.resolution_time_hrs,
    b.payment_status,
    b.bill_amount
FROM customers c
LEFT JOIN network_usage u ON c.customer_id = u.customer_id
LEFT JOIN network_issues i ON c.customer_id = i.customer_id
LEFT JOIN billing b ON c.customer_id = b.customer_id;

--Complaint Rate per Customer
SELECT 
    customer_id,
    COUNT(issue_id) AS total_complaints
FROM network_issues
GROUP BY customer_id
ORDER BY total_complaints DESC;

--City-wise Issues (Business Q1)
SELECT 
    City,
    COUNT(issue_id) AS total_issues,
    AVG(resolution_time_hrs) AS avg_resolution_time
FROM network_issues
GROUP BY City
ORDER BY total_issues DESC;

--Network Quality vs Payment (Business Q2)
SELECT 
    i.issue_type,
    b.payment_status,
    COUNT(*) AS count_users
FROM network_issues i
JOIN billing b ON i.customer_id = b.customer_id
GROUP BY i.issue_type, b.payment_status;

--5G vs Others (Business Q3)
SELECT 
    u.network_type,
    COUNT(i.issue_id) AS total_issues,
    AVG(i.resolution_time_hrs) AS avg_resolution
FROM network_usage u
LEFT JOIN network_issues i ON u.customer_id = i.customer_id
GROUP BY u.network_type;

--Monthly Trend
SELECT 
    MONTH(issue_date) AS month,
    COUNT(issue_id) AS total_issues,
    SUM(COUNT(issue_id)) OVER (ORDER BY MONTH(issue_date)) AS running_total
FROM network_issues
GROUP BY MONTH(issue_date)
ORDER BY month;