CREATE DATABASE ecommercee_db;
USE ecommercee_db;
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255),
    phone VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    city VARCHAR(50),
    state VARCHAR(50),
    country VARCHAR(50),
    pincode VARCHAR(10),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100)
);
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150),
    description TEXT,
    price DECIMAL(10,2),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
CREATE TABLE sellers (
    seller_id INT AUTO_INCREMENT PRIMARY KEY,
    seller_name VARCHAR(100),
    email VARCHAR(100)
);
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    seller_id INT,
    stock INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (seller_id) REFERENCES sellers(seller_id)
);
CREATE TABLE cart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE cart_items (
    cart_item_id INT AUTO_INCREMENT PRIMARY KEY,
    cart_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (cart_id) REFERENCES cart(cart_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    address_id INT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (address_id) REFERENCES addresses(address_id)
);
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    payment_method VARCHAR(50),
    payment_status VARCHAR(50),
    amount DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    product_id INT,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO users (name, email, password, phone) VALUES
('Udhaya', 'udhaya@gmail.com', 'pass123', '8870172428'),
('Arun', 'arun@gmail.com', 'pass123', '9000000001'),
('Priya', 'priya@gmail.com', 'pass123', '9000000002'),
('Rahul', 'rahul@gmail.com', 'pass123', '9000000003'),
('Sneha', 'sneha@gmail.com', 'pass123', '9000000004');

INSERT INTO addresses (user_id, city, state, country, pincode) VALUES
(1, 'Chennai', 'TN', 'India', '600001'),
(2, 'Bangalore', 'KA', 'India', '560001'),
(3, 'Delhi', 'DL', 'India', '110001'),
(4, 'Mumbai', 'MH', 'India', '400001'),
(5, 'Hyderabad', 'TS', 'India', '500001');

INSERT INTO categories (category_name) VALUES
('Electronics'),
('Clothing');

INSERT INTO products (product_name, description, price, category_id) VALUES
('Laptop', 'Gaming laptop', 70000, 1),
('Mobile', 'Smartphone', 20000, 1),
('Headphones', 'Wireless headphones', 3000, 1),
('T-Shirt', 'Cotton T-shirt', 500, 2),
('Jeans', 'Denim jeans', 1500, 2);

INSERT INTO orders (user_id, address_id, status) VALUES
(1, 1, 'Delivered'),
(2, 2, 'Shipped'),
(3, 3, 'Pending'),
(4, 4, 'Delivered'),
(5, 5, 'Cancelled');

INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 70000),
(2, 2, 2, 20000),
(3, 3, 1, 3000),
(4, 4, 3, 500),
(5, 5, 2, 1500);

INSERT INTO payments (order_id, payment_method, payment_status, amount) VALUES
(1, 'UPI', 'Success', 70000),
(2, 'Card', 'Success', 40000),
(3, 'COD', 'Pending', 3000),
(4, 'UPI', 'Success', 1500),
(5, 'Card', 'Failed', 3000);


SELECT SUM(amount) AS total_sales FROM payments;
SELECT p.product_name, SUM(oi.quantity) AS total_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sold DESC;
SELECT u.name, o.order_id, o.status, o.order_date
FROM users u
JOIN orders o ON u.user_id = o.user_id;
SELECT p.product_name, AVG(r.rating) AS avg_rating
FROM products p
JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.product_name;
CREATE VIEW order_summary AS
SELECT o.order_id, u.name, SUM(oi.price * oi.quantity) AS total_amount
FROM orders o
JOIN users u ON o.user_id = u.user_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, u.name;
DELIMITER //

CREATE TRIGGER update_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE inventory
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;
END //

DELIMITER ;

SELECT * FROM users;
SELECT * FROM products;
SELECT * FROM categories;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;
SELECT * FROM reviews;

SELECT * FROM order_summary;

