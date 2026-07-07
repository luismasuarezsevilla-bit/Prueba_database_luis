-- ============================================================================
-- SCRIPT DE CARGA DE DATOS (POBLAR TABLAS)
-- Base de datos: bd_Luis_Mario_Suarez
-- Propósito: Carga inicial de datos maestros, operativos y transaccionales
-- ============================================================================

USE bd_Luis_Mario_Suarez;

-- Desactivar temporalmente restricciones para permitir la inserción segura de IDs manuales
SET FOREIGN_KEY_CHECKS = 0;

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
AS new_city
ON DUPLICATE KEY UPDATE eco_city_name = new_city.eco_city_name;

SELECT * FROM eco_city;

-- ========================================================
-- 2. POBLAR TABLA: eco_category
-- ========================================================
INSERT INTO eco_category (eco_category_name, eco_description) 
VALUES
('Fruits', 'Frutas frescas y cítricos'),
('Dairy', 'Leches, huevos y derivados lácteos'),
('Meats', 'Carnes de res, pollo y cerdo'),
('Grains', 'Arroz, pasta y cereales'),
('Oils', 'Aceites de cocina y vegetales'),
('Vegetables', 'Verduras y hortalizas frescas')
AS new_cat
ON DUPLICATE KEY UPDATE eco_category_name = new_cat.eco_category_name;

SELECT * FROM eco_category;

-- ========================================================
-- 3. POBLAR TABLA: eco_distribution_center
-- ========================================================
INSERT INTO eco_distribution_center (eco_center_name, eco_address, eco_phone, eco_city_id) 
VALUES
('Center North', 'Calle 100 #15-20', '6012345678', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bogotá')),
('Center West', 'Avenida El Poblado #10-50', '6043456789', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Medellín')),
('South Hub', 'Calle 5 #80-10', '6024567890', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cali')),
('Coast DC', 'Vía 40 #50-120', '6055678901', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Barranquilla')),
('East Hub', 'Carrera 27 #45-30', '6076789012', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bucaramanga')),
('Coffee DC', 'Avenida Circunvalar #20-40', '6067890123', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Pereira'))
AS new_dc
ON DUPLICATE KEY UPDATE eco_center_name = new_dc.eco_center_name;

SELECT * FROM eco_distribution_center;

-- ========================================================
-- 4. POBLAR TABLA: eco_customer
-- ========================================================
INSERT INTO eco_customer (eco_first_name, eco_last_name, eco_email, eco_phone, eco_address, eco_city_id, eco_customer_type) 
VALUES
('SuperMax', 'Principal', 'contacto@supermax.com', '3001112233', 'Av Central', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bogotá'), 'Supermarket'),
('FreshMart', 'Sede Medellín', 'ventas@freshmart.com', '3004445566', 'Cl 50', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Medellín'), 'Store'),
('MiniShop', 'Sede Cali', 'info@minishop.com', '3007778899', 'Av 6', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cali'), 'Store'),
('EcoStore', 'Sede Cartagena', 'gerencia@ecostore.com', '3011112233', 'Cra 5', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cartagena'), 'Store'),
('MarketOne', 'Sede Bucaramanga', 'compras@marketone.com', '3014445566', 'Cl 36', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bucaramanga'), 'Store'),
('RetailCo', 'Sede Pereira', 'proveedores@retailco.com', '3017778899', 'Av 30 de Agosto', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Pereira'), 'Supermarket'),
('FoodPlus', 'Sede Manizales', 'pedidos@foodplus.com', '3021112233', 'Cra 23', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Manizales'), 'Restaurant'),
('GreenBuy', 'Sede Bogotá', 'contacto@greenbuy.com', '3024445566', 'Av Boyacá', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Bogotá'), 'Store'),
('QuickFood', 'Sede Cúcuta', 'admin@quickfood.com', '3027778899', 'Av 0', (SELECT eco_city_id FROM eco_city WHERE eco_city_name = 'Cúcuta'), 'Restaurant')
AS new_cust
ON DUPLICATE KEY UPDATE eco_email = new_cust.eco_email;

SELECT * FROM eco_customer;

-- ========================================================
-- 5. POBLAR TABLA: eco_product
-- ========================================================
INSERT INTO eco_product (eco_product_name, eco_sku, eco_unit_price, eco_category_id) 
VALUES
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
AS new_prod
ON DUPLICATE KEY UPDATE eco_sku = new_prod.eco_sku;

SELECT * FROM eco_product;

-- ========================================================
-- 6. POBLAR TABLA: eco_order
-- ========================================================
INSERT INTO eco_order (eco_order_id, eco_order_date, eco_status, eco_customer_id, eco_center_id) 
VALUES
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
AS new_ord
ON DUPLICATE KEY UPDATE eco_order_id = new_ord.eco_order_id;

SELECT * FROM eco_order;

-- ========================================================
-- 7. POBLAR TABLA: eco_order_detail
-- ========================================================
INSERT INTO eco_order_detail (eco_quantity, eco_unit_price, eco_order_id, eco_product_id) 
VALUES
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
(13, 2.30, 1020, 10)
AS new_det
ON DUPLICATE KEY UPDATE eco_quantity = new_det.eco_quantity;

SELECT * FROM eco_order_detail;

-- ========================================================
-- 8. POBLAR TABLA: eco_inventory
-- ========================================================
INSERT INTO eco_inventory (eco_quantity, eco_center_id, eco_product_id) 
VALUES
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
AS new_inv
ON DUPLICATE KEY UPDATE eco_quantity = new_inv.eco_quantity;

SELECT * FROM eco_inventory;

-- Reactivar validación de restricciones
SET FOREIGN_KEY_CHECKS = 1;
