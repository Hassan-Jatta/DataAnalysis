-- Création des tables

CREATE TABLE customers (
	customer_id VARCHAR(255),
    customer_unique_id VARCHAR(255),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(255),
    customer_state VARCHAR(10)
);

CREATE TABLE orders (
	order_id VARCHAR(255),
    customer_id VARCHAR(255),
    order_status VARCHAR(50),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);

CREATE TABLE products(
	product_id VARCHAR(255),
    product_category_name VARCHAR(255)
);

CREATE TABLE payments (
	order_id VARCHAR(255),
    payment_sequential INT,
    payment_type VARCHAR(255),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);


CREATE TABLE order_items (
    order_id VARCHAR(255),
    order_item_id INT,
    product_id VARCHAR(255),
    seller_id VARCHAR(255), -- Le voici !
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);


-- 1. Les clés primaires 
ALTER TABLE customers ADD PRIMARY KEY (customer_id);
ALTER TABLE orders ADD PRIMARY KEY (order_id);
ALTER TABLE products ADD PRIMARY KEY (product_id);

-- 2. Les clés primaires composites (les tables de faits)
ALTER TABLE order_items ADD PRIMARY KEY (order_id, order_item_id);
ALTER TABLE payments ADD PRIMARY KEY (order_id, payment_sequential);


-- Vue Commandes enrichie

CREATE VIEW v_orders_complete AS
SELECT 
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    DATEDIFF(o.order_estimated_delivery_date, o.order_delivered_customer_date) AS delivery_delta_days,
    c.customer_city,
    c.customer_state
FROM orders o
LEFT JOIN customers c 
    ON o.customer_id = c.customer_id;
    
-- Vue Catalogue & Ventes

CREATE VIEW v_order_items_complete AS
SELECT 
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.shipping_limit_date,
    oi.price,
    oi.freight_value,
    p.product_category_name
FROM order_items oi 
LEFT JOIN products p
ON oi.product_id = p.product_id ;