CREATE DATABASE bd_Luis_Mario_Suarez;
USE bd_Luis_Mario_Suarez;


-- Table: eco_city
CREATE TABLE eco_city (
    eco_city_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_city_name VARCHAR(100) NOT NULL,
    eco_state VARCHAR(100) NOT NULL,
    UNIQUE KEY uk_city_name (eco_city_name)
) ENGINE=InnoDB;

-- Table: eco_category
CREATE TABLE eco_category (
    eco_category_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_category_name VARCHAR(100) NOT NULL,
    eco_description TEXT,
    UNIQUE KEY uk_category_name (eco_category_name)
) ENGINE=InnoDB;

-- Table: eco_distribution_center
CREATE TABLE eco_distribution_center (
    eco_center_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_center_name VARCHAR(150) NOT NULL,
    eco_address TEXT NOT NULL,
    eco_phone VARCHAR(20),
    eco_city_id INT NOT NULL,
    UNIQUE KEY uk_center_name (eco_center_name),
    CONSTRAINT fk_center_city FOREIGN KEY (eco_city_id) REFERENCES eco_city(eco_city_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Table: eco_customer
CREATE TABLE eco_customer (
    eco_customer_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_first_name VARCHAR(100) NOT NULL,
    eco_last_name VARCHAR(100) NOT NULL,
    eco_email VARCHAR(150) NOT NULL,
    eco_phone VARCHAR(20),
    eco_address TEXT,
    eco_city_id INT NOT NULL,
    eco_customer_type ENUM('Supermarket', 'Restaurant', 'Store') NOT NULL,
    UNIQUE KEY uk_email (eco_email),
    CONSTRAINT fk_customer_city FOREIGN KEY (eco_city_id) REFERENCES eco_city(eco_city_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Table: eco_product
CREATE TABLE eco_product (
    eco_product_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_product_name VARCHAR(150) NOT NULL,
    eco_sku VARCHAR(50) NOT NULL,
    eco_unit_price DECIMAL(10,2) NOT NULL CHECK (eco_unit_price > 0),
    eco_category_id INT NOT NULL,
    UNIQUE KEY uk_sku (eco_sku),
    UNIQUE KEY uk_product_category (eco_product_name, eco_category_id),
    CONSTRAINT fk_product_category FOREIGN KEY (eco_category_id) REFERENCES eco_category(eco_category_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Table: eco_order
CREATE TABLE eco_order (
    eco_order_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    eco_status ENUM('Pending', 'Shipped', 'Delivered', 'Cancelled') NOT NULL DEFAULT 'Pending',
    eco_customer_id INT NOT NULL,
    eco_center_id INT NOT NULL,
    CONSTRAINT fk_order_customer FOREIGN KEY (eco_customer_id) REFERENCES eco_customer(eco_customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_order_center FOREIGN KEY (eco_center_id) REFERENCES eco_distribution_center(eco_center_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Table: eco_order_detail
CREATE TABLE eco_order_detail (
    eco_order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_quantity INT NOT NULL CHECK (eco_quantity > 0),
    eco_unit_price DECIMAL(10,2) NOT NULL,
    eco_order_id INT NOT NULL,
    eco_product_id INT NOT NULL,
    UNIQUE KEY uk_order_product (eco_order_id, eco_product_id),
    CONSTRAINT fk_detail_order FOREIGN KEY (eco_order_id) REFERENCES eco_order(eco_order_id) ON DELETE CASCADE,
    CONSTRAINT fk_detail_product FOREIGN KEY (eco_product_id) REFERENCES eco_product(eco_product_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Table: eco_inventory
CREATE TABLE eco_inventory (
    eco_inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_quantity INT NOT NULL DEFAULT 0 CHECK (eco_quantity >= 0),
    eco_last_update DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    eco_center_id INT NOT NULL,
    eco_product_id INT NOT NULL,
    UNIQUE KEY uk_inventory_center_product (eco_center_id, eco_product_id),
    CONSTRAINT fk_inventory_center FOREIGN KEY (eco_center_id) REFERENCES eco_distribution_center(eco_center_id) ON DELETE CASCADE,
    CONSTRAINT fk_inventory_product FOREIGN KEY (eco_product_id) REFERENCES eco_product(eco_product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

SELECT 
    c.eco_first_name AS ClientName,
    ci.eco_city_name AS City,
    p.eco_product_name AS Product,
    cat.eco_category_name AS Category,
    dc.eco_center_name AS DistributionCenter,
    o.eco_order_id AS OrderID,
    o.eco_order_date AS OrderDate,
    od.eco_quantity AS Quantity,
    od.eco_unit_price AS UnitPrice,
    (od.eco_quantity * od.eco_unit_price) AS TotalSales -- Calcula el total de la venta
FROM eco_order_detail od
INNER JOIN eco_order o ON od.eco_order_id = o.eco_order_id
INNER JOIN eco_product p ON od.eco_product_id = p.eco_product_id
INNER JOIN eco_category cat ON p.eco_category_id = cat.eco_category_id
INNER JOIN eco_customer c ON o.eco_customer_id = c.eco_customer_id
INNER JOIN eco_distribution_center dc ON o.eco_center_id = dc.eco_center_id
INNER JOIN eco_city ci ON c.eco_city_id = ci.eco_city_id
ORDER BY o.eco_order_date ASC;

SELECT 
    dc.eco_center_name AS DistributionCenter,
    ci.eco_city_name AS City,
    p.eco_product_name AS Product,
    cat.eco_category_name AS Category,
    i.eco_quantity AS Stock,
    i.eco_last_update AS LastUpdate
FROM eco_inventory i
INNER JOIN eco_distribution_center dc ON i.eco_center_id = dc.eco_center_id
INNER JOIN eco_product p ON i.eco_product_id = p.eco_product_id
INNER JOIN eco_category cat ON p.eco_category_id = cat.eco_category_id
INNER JOIN eco_city ci ON dc.eco_city_id = ci.eco_city_id
ORDER BY dc.eco_center_name ASC, p.eco_product_name ASC;




-- --------------------------------------------------------------------------------------------------------
-- Esta consulta viene por mi cuenta para tener presente la visualizacion de la tabla de excel desde el mysql
-- y tener un control mucho mejor
-- ---------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vista_reporte_excel AS
SELECT 
    c.eco_first_name AS ClientName,
    ci.eco_city_name AS City,
    p.eco_product_name AS Product,
    cat.eco_category_name AS Category,
    dc.eco_center_name AS DistributionCenter,
    SUM(od.eco_quantity) AS TotalQuantity, -- Suma todas las cantidades vendidas
    od.eco_unit_price AS UnitPrice,
    SUM(od.eco_quantity * od.eco_unit_price) AS TotalSales -- Suma el total financiero acumulado
FROM eco_order_detail od
INNER JOIN eco_order o ON od.eco_order_id = o.eco_order_id
INNER JOIN eco_product p ON od.eco_product_id = p.eco_product_id
INNER JOIN eco_category cat ON p.eco_category_id = cat.eco_category_id
INNER JOIN eco_customer c ON o.eco_customer_id = c.eco_customer_id
INNER JOIN eco_distribution_center dc ON o.eco_center_id = dc.eco_center_id
INNER JOIN eco_city ci ON c.eco_city_id = ci.eco_city_id
GROUP BY 
    c.eco_first_name, 
    ci.eco_city_name, 
    p.eco_product_name, 
    cat.eco_category_name, 
    dc.eco_center_name,
    od.eco_unit_price
ORDER BY TotalSales DESC;

SELECT * FROM vista_reporte_excel;

