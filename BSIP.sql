USE sales_db;


-- STEP 1: CUSTOMERS TABLE
-- Purpose: Store customer details

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50),
    signup_date DATE DEFAULT (CURRENT_DATE)
);

/* Sample customer (required for placing orders) */
INSERT INTO customers (customer_name, email, city)
VALUES ('Amit Sharma', 'amit@gmail.com', 'Mumbai');


-- STEP 2: PRODUCTS TABLE
-- Purpose: Store product catalog
CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) NOT NULL
);

/* Sample products (required for order items) */
INSERT INTO products (product_name, category, price)
VALUES
('Laptop', 'Electronics', 60000.00),
('Headphones', 'Accessories', 2000.00);



-- STEP 3: ORDERS TABLE
-- Purpose: Store order-level information

CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE DEFAULT (CURRENT_DATE),
    total_amount DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);



-- STEP 4: ORDER_ITEMS TABLE
-- Purpose: Store products inside each order
   
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


-- STEP 5: FUNCTIONAL FLOW – PLACE ORDER
/* STEP 5.1: Create a new order for customer_id = 1 */
INSERT INTO orders (customer_id)
VALUES (1);

/* STEP 5.2: Add products to the order (order_id = 1) */
INSERT INTO order_items (order_id, product_id, quantity, price)
VALUES (1, 1, 1, 60000.00);
INSERT INTO order_items (order_id, product_id, quantity, price)
VALUES (1, 2, 2, 2000.00);

/* STEP 5.3: Update total amount of the order */
UPDATE orders
SET total_amount = (
    SELECT SUM(price * quantity)
    FROM order_items
    WHERE order_id = 1
)
WHERE order_id = 1;


-- FINAL VERIFICATION 
SELECT * FROM orders;
SELECT * FROM order_items;


-- STEP 6: TRIGGER TO AUTO UPDATE ORDER TOTAL

DELIMITER $$

CREATE TRIGGER update_order_total_after_insert

AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders
    SET total_amount = (
        SELECT SUM(price * quantity)
        FROM order_items
        WHERE order_id = NEW.order_id
    )
    WHERE order_id = NEW.order_id;
END $$

DELIMITER ;

/* =========================================================
   STEP 7: STORED PROCEDURES
   Purpose 1 : Encapsulate business logic for order operations
   Description:
   - Creates a new order for a given customer
   - order_id is auto-generated
   - order_date is auto-set
   --------------------------------------------------------- */

DELIMITER $$

CREATE PROCEDURE create_order (
    IN p_customer_id INT
)
BEGIN
    INSERT INTO orders (customer_id)
    VALUES (p_customer_id);
END $$

DELIMITER ;


-- PROCEDURE 2: ADD ITEM TO ORDER
-- Description: Adds a product to an existing order, Trigger will automatically update total_amount

DELIMITER $$

CREATE PROCEDURE add_order_item (
    IN p_order_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_price DECIMAL(10,2)
)
BEGIN
    INSERT INTO order_items (order_id, product_id, quantity, price)
    VALUES (p_order_id, p_product_id, p_quantity, p_price);
END $$

DELIMITER ;

