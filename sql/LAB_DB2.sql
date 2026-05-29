DROP DATABASE IF EXISTS Lab_DB2;
CREATE DATABASE Lab_DB2;
GO
DROP TABLE IF EXISTS restaurant;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS deliveries;
--建表
USE Lab_DB2;
GO

CREATE TABLE restaurant (
    id     INT PRIMARY KEY NOT NULL,
    name   VARCHAR(30),
    city   VARCHAR(30),
    rating NUMERIC(3, 2),
    votes  INT
);

CREATE TABLE orders (
    order_id      INT PRIMARY KEY NOT NULL,
    user_id       INT,
    restaurant_id INT,
    amount        NUMERIC(10, 2),
    vertical      VARCHAR(30),
    order_date    DATETIME
);

CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY NOT NULL,
    partner_id  INT,
    status      VARCHAR(30),
    rating      NUMERIC(3, 2)
);
GO

-- 插入数据
INSERT INTO restaurant VALUES (1, 'Spice Garden',    'Bangalore', 4.50, 320);
INSERT INTO restaurant VALUES (2, 'Tandoori Nights', 'Bangalore', 4.20, 180);
INSERT INTO restaurant VALUES (3, 'Mumbai Express',  'Mumbai',    4.80, 400);
INSERT INTO restaurant VALUES (4, 'Bangalore Bistro','Bangalore', 4.70, 250);
INSERT INTO restaurant VALUES (5, 'Southern Spice',  'Chennai',   4.30, 150);
INSERT INTO restaurant VALUES (6, 'Green Leaf Cafe', 'Bangalore', 4.60, 190);
INSERT INTO restaurant VALUES (7, 'Royal Diner',     'Bangalore', 4.00, 120);
INSERT INTO restaurant VALUES (8, 'Punjab Grill',    'Bangalore', 4.40, 220);

INSERT INTO orders VALUES (101, 1001, 1, 850.00,  'Food Delivery', '2026-01-15 19:30:00');
INSERT INTO orders VALUES (102, 1002, 1, 1200.50, 'Food Delivery', '2026-01-20 13:15:00');
INSERT INTO orders VALUES (103, 1003, 2, 650.00,  'Dine-in',       '2026-01-10 20:00:00');
INSERT INTO orders VALUES (104, 1001, 4, 950.00,  'Food Delivery', '2026-01-18 12:45:00');
INSERT INTO orders VALUES (105, 1004, 4, 1100.00, 'Takeaway',      '2026-01-22 18:20:00');
INSERT INTO orders VALUES (106, 1005, 6, 750.00,  'Food Delivery', '2026-01-12 19:00:00');
INSERT INTO orders VALUES (107, 1002, 6, 820.00,  'Dine-in',       '2026-01-25 20:30:00');
INSERT INTO orders VALUES (108, 1006, 6, 900.00,  'Food Delivery', '2026-01-28 14:00:00');
INSERT INTO orders VALUES (109, 1003, 7, 500.00,  'Takeaway',      '2026-01-14 16:45:00');
INSERT INTO orders VALUES (110, 1005, 8, 1300.00, 'Food Delivery', '2026-01-16 20:15:00');
INSERT INTO orders VALUES (111, 1006, 1, 700.00,  'Food Delivery', '2026-01-30 19:00:00');
INSERT INTO orders VALUES (112, 1007, 8, 950.00,  'Dine-in',       '2026-01-23 21:00:00');

INSERT INTO deliveries VALUES (201, 501, 'Delivered', 4.50);
INSERT INTO deliveries VALUES (202, 502, 'Delivered', 4.80);
INSERT INTO deliveries VALUES (203, 503, 'Cancelled', NULL);
INSERT INTO deliveries VALUES (204, 504, 'Delivered', 4.20);
GO

-- 查询
SELECT TOP 5
    r.name                     AS restaurant_name,
    r.city                     AS city,
    AVG(r.rating)              AS average_rating,
    COUNT(DISTINCT o.order_id) AS order_count
FROM restaurant r
INNER JOIN orders o ON r.id = o.restaurant_id
WHERE LOWER(r.city) = 'bangalore'
GROUP BY r.name, r.city, r.rating
ORDER BY average_rating DESC;