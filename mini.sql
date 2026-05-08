CREATE DATABASE SalesManagement;
USE SalesManagement;

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200) NOT NULL,
    price DECIMAL(15, 2) NOT NULL CHECK (price >= 0),
    stock_quantity INT NOT NULL DEFAULT 0,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    address TEXT
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    customer_id INT,
    total_amount DECIMAL(15, 2) DEFAULT 0,
    status ENUM('Pending', 'Shipped', 'Cancelled', 'Completed') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE
);

-- 5. Bảng Chi tiết đơn hàng (OrderDetails)
CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(15, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO categories (category_name) VALUES 
('Điện tử'), 
('Gia dụng'), 
('Thời trang'), 
('Sách'), 
('Thực phẩm');

INSERT INTO products (product_name, price, stock_quantity, category_id) VALUES 
('Laptop Dell XPS', 25000000, 10, 1),
('iPhone 15 Pro', 28000000, 15, 1),
('Nồi chiên không dầu', 2500000, 20, 2),
('Áo thun Cotton', 250000, 50, 3),
('Sách Đắc Nhân Tâm', 120000, 100, 4);

INSERT INTO customers (full_name, email, phone, address) VALUES 
('Nguyễn Thành Phúc Nguyên', 'pn1612@gmail.com', '0901234567', 'TPHCM'),
('Nguyễn Thị Bình', 'thibinh@gmail.com', '0907654321', 'Hà Nội'),
('Trần Văn Cường', 'vancuong@gmail.com', '0912345678', 'Đà Nẵng'),
('Phạm Minh Đức', 'minhduc@gmail.com', '0987654321', 'Cần Thơ'),
('Hoàng Lan Chi', 'lanchi@gmail.com', '0933445566', 'Hải Phòng');

INSERT INTO orders (customer_id, total_amount, status) VALUES 
(1, 53000000, 'Completed'),
(2, 2500000, 'Shipped'),
(3, 120000, 'Pending'),
(4, 0, 'Cancelled'),
(1, 250000, 'Completed');

INSERT INTO order_details (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 25000000),
(1, 2, 1, 28000000),
(2, 3, 1, 2500000),
(3, 5, 1, 120000),
(5, 4, 1, 250000);

UPDATE products 
SET price = 26000000 
WHERE product_id = 1;

UPDATE customers 
SET email = 'pn1612@gmail.com' 
WHERE customer_id = 1;

DELETE FROM orders 
WHERE status = 'Cancelled';

SELECT 
    full_name AS 'Họ tên', 
    email AS 'Email',
    CASE 
        WHEN full_name LIKE '%Thị%' OR full_name LIKE '%Chi%' THEN 'Nữ'
        ELSE 'Nam'
    END AS 'Giới tính'
FROM customers;

SELECT 
    full_name, 
    email,
    (YEAR(NOW()) - 2000) AS age
FROM customers
ORDER BY age ASC
LIMIT 3;

SELECT 
    o.order_id, 
    o.order_date, 
    c.full_name
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;

SELECT 
    c.category_name, 
    COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT 
    product_name, 
    price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

SELECT * FROM customers
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE customer_id IS NOT NULL
);

SELECT 
    cat.category_name, 
    SUM(od.quantity * od.unit_price) AS total_revenue
FROM order_details od
JOIN products p ON od.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    SELECT AVG(revenue_per_cat) * 1.2
    FROM (
        SELECT SUM(od2.quantity * od2.unit_price) AS revenue_per_cat
        FROM order_details od2
        JOIN products p2 ON od2.product_id = p2.product_id
        GROUP BY p2.category_id
    ) AS sub_revenue
);

SELECT 
    p1.product_name, 
    p1.price, 
    p1.category_id
FROM products p1
WHERE p1.price = (
    SELECT MAX(price) 
    FROM products p2 
    WHERE p2.category_id = p1.category_id
);

SELECT full_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id 
    FROM orders 
    WHERE order_id IN (
        SELECT order_id 
        FROM order_details 
        WHERE product_id IN (
            SELECT product_id 
            FROM products 
            WHERE category_id IN (
                SELECT category_id 
                FROM categories 
                WHERE category_name = 'Điện tử'
            )
        )
    )
);