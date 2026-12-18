-- ============================================================================
-- PROJECT: Online Learning Platform - Data Exploration & Sales Analysis
-- ============================================================================

-- 1. TABLE CREATION STATEMENTS
-- ============================================================================


create database Learner_DB;
use Learner_DB;

CREATE TABLE learners (
    learner_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(150) NOT NULL,
    category VARCHAR(50),
    unit_price DECIMAL(10, 2) NOT NULL
);

CREATE TABLE purchases (
    purchase_id INT PRIMARY KEY,
    learner_id INT,
    course_id INT,
    quantity INT NOT NULL,
    purchase_date DATE NOT NULL,
    FOREIGN KEY (learner_id) REFERENCES learners(learner_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- 2. SAMPLE DATA INSERTS
-- ============================================================================
INSERT INTO learners (learner_id, full_name, country) VALUES
(1, 'Aarav Sharma', 'India'),
(2, 'Priya Patel', 'India'),
(3, 'Liam O''Connor', 'United Kingdom'),
(4, 'Sofia Rodriguez', 'Spain'),
(5, 'Kenji Takahashi', 'Japan');

INSERT INTO courses (course_id, course_name, category, unit_price) VALUES
(101, 'SQL Fundamentals', 'Data Science', 49.99),
(102, 'Python for Data Analysis', 'Data Science', 79.50),
(103, 'Full-Stack Web Development', 'Web Development', 99.00),
(104, 'UI/UX Design Essentials', 'Design', 59.00),
(105, 'Advanced Machine Learning', 'Data Science', 120.00);

INSERT INTO purchases (purchase_id, learner_id, course_id, quantity, purchase_date) VALUES
(1001, 1, 101, 1, '2026-10-05'),
(1002, 1, 102, 2, '2026-10-12'),
(1003, 2, 103, 1, '2026-11-01'),
(1004, 3, 104, 1, '2026-11-15'),
(1005, 4, 101, 3, '2026-11-20'),
(1006, 2, 105, 1, '2026-12-02'),
(1007, 5, 103, 2, '2026-12-10');

-- 3. DATA EXPLORATION USING JOINS
-- ============================================================================

-- 3A. INNER JOIN: Active purchases with learner & course details
SELECT 
    l.full_name AS learner_name,
    l.country AS learner_country,
    c.course_name AS course_title,
    c.category AS course_category,
    p.quantity AS quantity_purchased,
    FORMAT(p.quantity * c.unit_price, 2) AS total_amount,
    p.purchase_date AS purchase_date
FROM learners l
INNER JOIN purchases p ON l.learner_id = p.learner_id
INNER JOIN courses c ON p.course_id = c.course_id
ORDER BY (p.quantity * c.unit_price) DESC;

-- 3B. LEFT JOIN: All learners (including those with zero purchases)
SELECT 
    l.full_name AS learner_name,
    l.country AS learner_country,
    c.course_name AS course_title,
    c.category AS course_category,
    COALESCE(p.quantity, 0) AS quantity_purchased,
    FORMAT(COALESCE(p.quantity * c.unit_price, 0), 2) AS total_amount,
    p.purchase_date AS purchase_date
FROM learners l
LEFT JOIN purchases p ON l.learner_id = p.learner_id
LEFT JOIN courses c ON p.course_id = c.course_id
ORDER BY COALESCE(p.quantity * c.unit_price, 0) DESC, l.full_name ASC;




-- 4. ANALYTICAL QUERIES (Q1 - Q5)
-- ============================================================================

-- Q1. Each learner's total spending along with their country
SELECT 
    l.learner_id AS learner_id,
    l.full_name AS learner_name,
    l.country AS country,
    FORMAT(COALESCE(SUM(p.quantity * c.unit_price), 0), 2) AS total_spent
FROM learners l
LEFT JOIN purchases p ON l.learner_id = p.learner_id
LEFT JOIN courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name, l.country
ORDER BY COALESCE(SUM(p.quantity * c.unit_price), 0) DESC;

-- Q2. Top 3 most purchased courses based on total quantity sold
SELECT 
    c.course_id AS course_id,
    c.course_name AS course_title,
    c.category AS course_category,
    SUM(p.quantity) AS total_quantity_sold,
    FORMAT(SUM(p.quantity * c.unit_price), 2) AS total_revenue
FROM courses c
INNER JOIN purchases p ON c.course_id = p.course_id
GROUP BY c.course_id, c.course_name, c.category
ORDER BY total_quantity_sold DESC
LIMIT 3;

-- Q3. Each course category's total revenue and unique learners
SELECT 
    c.category AS course_category,
    COUNT(DISTINCT p.learner_id) AS unique_learners,
    FORMAT(COALESCE(SUM(p.quantity * c.unit_price), 0), 2) AS total_revenue
FROM courses c
LEFT JOIN purchases p ON c.course_id = p.course_id
GROUP BY c.category
ORDER BY COALESCE(SUM(p.quantity * c.unit_price), 0) DESC;

-- Q4. Learners who purchased courses from more than one category
SELECT 
    l.learner_id AS learner_id,
    l.full_name AS learner_name,
    l.country AS country,
    COUNT(DISTINCT c.category) AS distinct_categories_purchased,
    FORMAT(SUM(p.quantity * c.unit_price), 2) AS total_spent
FROM learners l
INNER JOIN purchases p ON l.learner_id = p.learner_id
INNER JOIN courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name, l.country
HAVING COUNT(DISTINCT c.category) > 1
ORDER BY distinct_categories_purchased DESC, SUM(p.quantity * c.unit_price) DESC;

-- Q5. Courses that have not been purchased at all
SELECT 
    c.course_id AS course_id,
    c.course_name AS course_title,
    c.category AS course_category,
    FORMAT(c.unit_price, 2) AS unit_price
FROM courses c
LEFT JOIN purchases p ON c.course_id = p.course_id
WHERE p.purchase_id IS NULL
ORDER BY c.unit_price DESC, c.course_name ASC;
