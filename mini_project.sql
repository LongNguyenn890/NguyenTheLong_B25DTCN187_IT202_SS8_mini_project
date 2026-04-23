CREATE DATABASE shop_management;
USE shop_management;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    email VARCHAR(50) UNIQUE NOT NULL,
    gender VARCHAR(10) NOT NULL,
    dob DATE
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50)
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    price DECIMAL(10 , 2 ) CHECK(price >= 0),
    category_id INT NOT NULL,
    FOREIGN KEY (category_id)
        REFERENCES Category (category_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Orders (
	order_id INT,
    customer_id INT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
	ON DELETE CASCADE ON UPDATE CASCADE,
    PRIMARY KEY (order_id, customer_id),
    order_date DATETIME DEFAULT (CURRENT_TIMESTAMP())
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT CHECK (quantity > 0),
    unit_price DECIMAL(10 , 2 ),
    PRIMARY KEY (order_id , product_id),
    FOREIGN KEY (order_id)
        REFERENCES Orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (product_id)
        REFERENCES Product (product_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

INSERT INTO Customer (customer_id,full_name, gender, email, dob) 
VALUES
	(1, 'Nguyen Van A', 'male', 'a@gmail.com', '2000-01-01'),
	(2, 'Tran Thi B', 'female', 'b@gmail.com', '1998-05-12'),
	(3, 'Le Van C', 'male', 'c@gmail.com', '2005-07-20'),
	(4, 'Pham Thi D', 'female', 'd@gmail.com', '2002-03-15'),
	(5, 'Hoang Van E', 'male', 'e@gmail.com', '1995-11-30');


INSERT INTO Category (category_id, category_name) 
VALUES
	(1, 'Electronics'),
	(2, 'Clothing'),
	(3, 'Home Appliances'),
	(4, 'Books'),
	(5, 'Food');

INSERT INTO Product (product_id, product_name, price, category_id) 
VALUES
	(1, 'Laptop', 2000, 1),
	(2, 'Phone', 1000, 1),
	(3, 'Tablet', 800, 1),
	(4, 'T-shirt', 20, 2),
	(5, 'Jeans', 40, 2),
	(6, 'Nồi cơm', 50, 3),
	(7, 'Máy xay', 70, 3),
	(8, 'Sách SQL', 15, 4),
	(9, 'Sách Java', 18, 4),
	(10, 'Bánh', 5, 5);


INSERT INTO Orders (order_id, customer_id, order_date)
VALUES
	(1, 1, '2024-01-01'),
	(2, 2, '2024-02-01'),
	(3, 3, '2024-03-01'),
	(4, 1, '2024-04-01'),
	(5, 5, '2024-05-01');

INSERT INTO Order_detail (order_id, product_id, quantity, unit_price) 
VALUES
	(1, 1, 1, 2000),
	(1, 2, 2, 1000),
	(2, 4, 3, 20),
	(3, 1, 1, 2000),
	(4, 6, 2, 50),
	(5, 3, 1, 800);

UPDATE Product
SET price = price * 1.1
WHERE product_id = 2;

UPDATE Customer
SET email = 'xyz@gmail.com'
WHERE customer_id = 3;

DELETE FROM order_Detail
WHERE order_id = 3 AND product_id = 5;

-- 1
SELECT full_name 'Họ tên', email 'Email', 
	CASE
		WHEN gender = 'male' THEN 'Nam'
        ELSE 'Nữ'
	END AS 'Giới tính'
FROM Customer;

-- 2
SELECT *, timestampdiff(YEAR, dob, NOW()) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

-- 3
SELECT o.*, c.full_name
FROM Orders AS o
JOIN Customer AS c ON c.customer_id = o.customer_id;

-- 4
SELECT Category.category_name, COUNT(Product.product_id) AS quantity
FROM Product
JOIN Category ON Product.category_id = Category.category_id
GROUP BY Product.category_id
HAVING quantity > 2;

-- 5
SELECT *
FROM Product
WHERE price > (
	SELECT AVG(price)
    FROM Product
);

-- 6
SELECT * 
FROM Customer
WHERE customer_id NOT IN (
	SELECT customer_id
    FROM orders
);

-- 7
SELECT p.category_id, SUM(o.unit_price * o.quantity) AS total_price
FROM Order_detail o
JOIN Product p ON p.product_id = o.product_id
GROUP BY p.category_id
HAVING total_price > (
	SELECT 1.2 * AVG(total_revenue)
    FROM (
		SELECT SUM(o2.unit_price * o2.quantity) AS total_revenue
        FROM Order_detail o2
        JOIN Product p2 ON p2.product_id = o2.product_id
        GROUP BY p2.category_id
    ) AS Temp
);

-- 8
SELECT category.category_id, category.category_name, p1.product_name, p1.price
FROM Category
JOIN Product p1 ON category.category_id = p1.category_id
WHERE p1.price = (
	SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p1.category_id
);

-- 9
SELECT full_name
FROM Customer
WHERE customer_id IN (
	SELECT customer_id
	FROM Orders 
	WHERE order_id IN (
		SELECT order_id
		FROM Order_Detail
		WHERE product_id IN (
			SELECT product_id
			FROM Product
			WHERE category_id = 1
		)
	)
);














