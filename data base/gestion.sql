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

-- ========================================================
-- 1. POBLAR TABLA: eco_city
-- ========================================================
INSERT INTO eco_city (eco_city_name, eco_state) 
VALUES
('Bogotá', 'Cundinamarca'),
('Medellín', 'Antioquia'),
('Cali', 'Valle del Cauca'),
('Barranquilla', 'Atlántico'),
('Cartagena', 'Bolívar'),
('Bucaramanga', 'Santander'),
('Pereira', 'Risaralda'),
('Manizales', 'Caldas'),
('Cúcuta', 'Norte de Santander')
ON DUPLICATE KEY UPDATE eco_city_name=VALUES(eco_city_name);

SELECT * FROM eco_city;

-- ========================================================
-- 2. POBLAR TABLA: eco_category
-- ========================================================
INSERT INTO eco_category (eco_category_name, eco_description) VALUES
('Fruits', 'Frutas frescas y cítricos'),
('Dairy', 'Leches, huevos y derivados lácteos'),
('Meats', 'Carnes de res, pollo y cerdo'),
('Grains', 'Arroz, pasta y cereales'),
('Oils', 'Aceites de cocina y vegetales'),
('Vegetables', 'Verduras y hortalizas frescas')
ON DUPLICATE KEY UPDATE eco_category_name=VALUES(eco_category_name);

SELECT * FROM eco_category;

-- ========================================================
-- 3. POBLAR TABLA: eco_distribution_center
-- ========================================================
INSERT INTO eco_distribution_center (eco_center_name, eco_address, eco_phone, eco_city_id) VALUES
('Center North', 'Calle 100 #15-20', '6012345678', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bogotá')),
('Center West', 'Avenida El Poblado #10-50', '6043456789', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Medellín')),
('South Hub', 'Calle 5 #80-10', '6024567890', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cali')),
('Coast DC', 'Vía 40 #50-120', '6055678901', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Barranquilla')),
('East Hub', 'Carrera 27 #45-30', '6076789012', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bucaramanga')),
('Coffee DC', 'Avenida Circunvalar #20-40', '6067890123', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Pereira'))
AS new_data -- <--- Este es el alias para las filas entrantes
ON DUPLICATE KEY UPDATE eco_center_name=VALUES(eco_center_name);

SELECT * FROM eco_distribution_center;

-- ========================================================
-- 4. POBLAR TABLA: eco_customer
-- ========================================================
INSERT INTO eco_customer (eco_first_name, eco_last_name, eco_email, eco_phone, eco_address, eco_city_id, eco_customer_type) VALUES
('SuperMax', 'Principal', 'contacto@supermax.com', '3001112233', 'Av Central', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bogotá'), 'Supermarket'),
('FreshMart', 'Sede Medellín', 'ventas@freshmart.com', '3004445566', 'Cl 50', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Medellín'), 'Store'),
('MiniShop', 'Sede Cali', 'info@minishop.com', '3007778899', 'Av 6', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cali'), 'Store'),
('EcoStore', 'Sede Cartagena', 'gerencia@ecostore.com', '3011112233', 'Cra 5', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cartagena'), 'Store'),
('MarketOne', 'Sede Bucaramanga', 'compras@marketone.com', '3014445566', 'Cl 36', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bucaramanga'), 'Store'),
('RetailCo', 'Sede Pereira', 'proveedores@retailco.com', '3017778899', 'Av 30 de Agosto', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Pereira'), 'Supermarket'),
('FoodPlus', 'Sede Manizales', 'pedidos@foodplus.com', '3021112233', 'Cra 23', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Manizales'), 'Restaurant'),
('GreenBuy', 'Sede Bogotá', 'contacto@greenbuy.com', '3024445566', 'Av Boyacá', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bogotá'), 'Store'),
('QuickFood', 'Sede Cúcuta', 'admin@quickfood.com', '3027778899', 'Av 0', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cúcuta'), 'Restaurant')
AS new_data_2
ON DUPLICATE KEY UPDATE eco_email=VALUES(eco_email);

SELECT * FROM eco_customer;

-- ========================================================
-- 5. POBLAR TABLA: eco_product
-- ========================================================
INSERT INTO eco_product (eco_product_name, eco_sku, eco_unit_price, eco_category_id) VALUES
('Apple Gala', 'SKU-APP-GALA', 2.50, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Fruits')),
('Banana', 'SKU-BAN-STAN', 1.20, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Fruits')),
('Whole Milk', 'SKU-MIL-WHOLE', 3.80, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Dairy')),
('Chicken Breast', 'SKU-CHI-BREA', 6.50, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Meats')),
('Rice 1kg', 'SKU-RIC', 2.00, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Grains')),
('Olive Oil', 'SKU-OIL-OLIV', 8.90, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Oils')),
('Eggs x12', 'SKU-EGG', 4.20, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Dairy')),
('Tomato', 'SKU-TOM-RED', 1.80, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Vegetables')),
('Lettuce', 'SKU-LET-ICE', 1.10, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Vegetables')),
('Pasta', 'SKU-PAS-STAN', 2.30, (SELECT eco_category_id FROM eco_category WHERE eco_category_name = 'Grains'))
ON DUPLICATE KEY UPDATE eco_sku=VALUES(eco_sku);

SELECT * FROM eco_product;

INSERT INTO eco_order (eco_order_id, eco_order_date, eco_status, eco_customer_id, eco_center_id) VALUES
(1001, '2026-05-01', 'Delivered', 1, 1),
(1002, '2026-05-02', 'Delivered', 1, 1),
(1003, '2026-05-02', 'Delivered', 2, 2),
(1004, '2026-05-03', 'Delivered', 2, 2),
(1005, '2026-05-04', 'Delivered', 3, 3),
(1006, '2026-05-05', 'Delivered', 3, 3),
(1007, '2026-05-06', 'Delivered', 1, 4),
(1008, '2026-05-07', 'Delivered', 1, 4),
(1009, '2026-05-08', 'Delivered', 4, 4),
(1010, '2026-05-09', 'Delivered', 4, 4),
(1011, '2026-05-10', 'Delivered', 5, 5),
(1012, '2026-05-11', 'Delivered', 5, 5),
(1013, '2026-05-12', 'Delivered', 6, 6),
(1014, '2026-05-13', 'Delivered', 6, 6),
(1015, '2026-05-14', 'Delivered', 7, 6),
(1016, '2026-05-15', 'Delivered', 7, 6),
(1017, '2026-05-16', 'Delivered', 8, 1),
(1018, '2026-05-17', 'Delivered', 8, 1),
(1019, '2026-05-18', 'Delivered', 9, 5),
(1020, '2026-05-19', 'Delivered', 9, 5)
ON DUPLICATE KEY UPDATE eco_order_id=VALUES(eco_order_id);

-- solo para eco_order
SELECT * FROM eco_order;

INSERT INTO eco_order_detail (eco_quantity, eco_unit_price, eco_order_id, eco_product_id) VALUES
(10, 2.50, 1001, 1),
(5,  2.50, 1002, 1),
(20, 1.20, 1003, 2),
(15, 1.20, 1004, 2),
(12, 3.80, 1005, 3),
(8,  3.80, 1006, 3),
(25, 6.50, 1007, 4),
(10, 6.50, 1008, 4),
(30, 2.00, 1009, 5),
(18, 2.00, 1010, 5),
(6,  8.90, 1011, 6),
(4,  8.90, 1012, 6),
(14, 4.20, 1013, 7),
(9,  4.20, 1014, 7),
(22, 1.80, 1015, 8),
(16, 1.80, 1016, 8),
(11, 1.10, 1017, 9),
(7,  1.10, 1018, 9),
(19, 2.30, 1019, 10),
(13, 2.30, 1020, 10);

-- solo para eco_order_detail
SELECT * FROM eco_order_detail;

-- ========================================================
-- 8. POBLAR TABLA: eco_inventory (Último Stock Registrado)
-- ========================================================
INSERT INTO eco_inventory (eco_quantity, eco_center_id, eco_product_id) VALUES
(100, 1, 1),
(95,  1, 1),
(180, 2, 2),
(165, 2, 2),
(60,  3, 3),
(52,  3, 3),
(70,  4, 4),
(60,  4, 4),
(200, 4, 5),
(182, 4, 5),
(40,  5, 6),
(36,  5, 6),
(90,  6, 7),
(81,  6, 7),
(120, 6, 8),
(104, 6, 8),
(50,  1, 9),
(43,  1, 9),
(140, 5, 10),
(127, 5, 10)
ON DUPLICATE KEY UPDATE eco_quantity=VALUES(eco_quantity);

-- solo para eco_inventary
SELECT * FROM eco_inventory;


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


SELECT 
    p.eco_sku AS "SKU",
    p.eco_product_name AS "Product Name",
    c.eco_category_name AS "Category",
    SUM(i.eco_quantity) AS "Available Stock"
FROM eco_product p
INNER JOIN eco_category c ON p.eco_category_id = c.eco_category_id
INNER JOIN eco_inventory i ON p.eco_product_id = i.eco_product_id
GROUP BY p.eco_product_id, p.eco_sku, p.eco_product_name, c.eco_category_name
ORDER BY SUM(i.eco_quantity) DESC;

SELECT 
    cit.eco_city_name AS "City Name",
    COUNT(DISTINCT o.eco_order_id) AS "Total Orders Placed",
    SUM(od.eco_quantity) AS "Total Items Ordered"
FROM eco_city cit
INNER JOIN eco_customer cl ON cit.eco_city_id = cl.eco_city_id
INNER JOIN eco_order o ON cl.eco_customer_id = o.eco_customer_id
INNER JOIN eco_order_detail od ON o.eco_order_id = od.eco_order_id
GROUP BY cit.eco_city_id, cit.eco_city_name
ORDER BY COUNT(DISTINCT o.eco_order_id) DESC;

-- Query 3: Total financial revenue grouped by category (For the Financial Manager)
SELECT 
    cat.eco_category_name AS "Category Name",
    SUM(od.eco_quantity * od.eco_unit_price) AS "Total Revenue"
FROM eco_category cat
INNER JOIN eco_product p ON cat.eco_category_id = p.eco_category_id
INNER JOIN eco_order_detail od ON p.eco_product_id = od.eco_product_id
GROUP BY cat.eco_category_id, cat.eco_category_name
ORDER BY SUM(od.eco_quantity * od.eco_unit_price) DESC;

-- Query 4: Products with low inventory status less than 60 units (For the Logistics Coordinator)
SELECT 
    p.eco_sku AS "SKU",
    p.eco_product_name AS "Product Name",
    dc.eco_center_name AS "Warehouse Location",
    i.eco_quantity AS "Stock Level"
FROM eco_inventory i
INNER JOIN eco_product p ON i.eco_product_id = p.eco_product_id
INNER JOIN eco_distribution_center dc ON i.eco_center_id = dc.eco_center_id
WHERE i.eco_quantity < 60 -- Filtra los productos con menos de 60 unidades
ORDER BY i.eco_quantity ASC; -- Ordena desde el más crítico (menor stock) al mayor

-- Query 5: Active clients with highest order counts (For the Commercial Director)
SELECT 
    cl.eco_email AS "Client Email / Tax ID Ref",
    CONCAT(cl.eco_first_name, ' ', cl.eco_last_name) AS "Client Corporate Name",
    COUNT(o.eco_order_id) AS "Orders Volume"
FROM eco_customer cl
INNER JOIN eco_order o ON cl.eco_customer_id = o.eco_customer_id
GROUP BY cl.eco_customer_id, cl.eco_email, cl.eco_first_name, cl.eco_last_name
ORDER BY COUNT(o.eco_order_id) DESC; 

 -- Query 6: Total financial asset value stored per warehouse center (For the General Manager)
SELECT 
    dc.eco_center_name AS "Warehouse Hub",
    SUM(i.eco_quantity) AS "Total Physical Units",
    SUM(i.eco_quantity * p.eco_unit_price) AS "Total Value Estimation"
FROM eco_inventory i
INNER JOIN eco_product p ON i.eco_product_id = p.eco_product_id
INNER JOIN eco_distribution_center dc ON i.eco_center_id = dc.eco_center_id
GROUP BY dc.eco_center_id, dc.eco_center_name
ORDER BY SUM(i.eco_quantity * p.eco_unit_price) DESC; 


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

