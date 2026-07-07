-- ============================================================================
-- SCRIPT DE CONSULTAS Y REPORTES DE GESTIÓN ADMINISTRATIVA
-- Base de datos: bd_Luis_Mario_Suarez
-- Propósito: Reportes KPI para coordinadores y directores de área
-- ============================================================================

USE bd_Luis_Mario_Suarez;

-- ----------------------------------------------------------------------------
-- Query 1: Total disponible de mercancía global agrupada por producto
-- Destinatario: Analista de Compras e Inventarios
-- ----------------------------------------------------------------------------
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


-- ----------------------------------------------------------------------------
-- Query 2: Volumen de pedidos y cantidad de ítems procesados por ciudad
-- Destinatario: Coordinador de Rutas y Despacho Logístico
-- ----------------------------------------------------------------------------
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


-- ----------------------------------------------------------------------------
-- Query 3: Total financial revenue grouped by category 
-- Destinatario: Financial Manager (Director Financiero)
-- ----------------------------------------------------------------------------
SELECT 
    cat.eco_category_name AS "Category Name",
    SUM(od.eco_quantity * od.eco_unit_price) AS "Total Revenue"
FROM eco_category cat
INNER JOIN eco_product p ON cat.eco_category_id = p.eco_category_id
INNER JOIN eco_order_detail od ON p.eco_product_id = od.eco_product_id
GROUP BY cat.eco_category_id, cat.eco_category_name
ORDER BY SUM(od.eco_quantity * od.eco_unit_price) DESC;


-- ----------------------------------------------------------------------------
-- Query 4: Products with low inventory status less than 60 units 
-- Destinatario: Logistics Coordinator (Coordinador de Logística)
-- ----------------------------------------------------------------------------
SELECT 
    p.eco_sku AS "SKU",
    p.eco_product_name AS "Product Name",
    dc.eco_center_name AS "Warehouse Location",
    i.eco_quantity AS "Stock Level"
FROM eco_inventory i
INNER JOIN eco_product p ON i.eco_product_id = p.eco_product_id
INNER JOIN eco_distribution_center dc ON i.eco_center_id = dc.eco_center_id
WHERE i.eco_quantity < 60
ORDER BY i.eco_quantity ASC;


-- ----------------------------------------------------------------------------
-- Query 5: Active clients with highest order counts 
-- Destinatario: Commercial Director (Director Comercial)
-- ----------------------------------------------------------------------------
SELECT 
    cl.eco_email AS "Client Email / Tax ID Ref",
    CONCAT(cl.eco_first_name, ' ', cl.eco_last_name) AS "Client Corporate Name",
    COUNT(o.eco_order_id) AS "Orders Volume"
FROM eco_customer cl
INNER JOIN eco_order o ON cl.eco_customer_id = o.eco_customer_id
GROUP BY cl.eco_customer_id, cl.eco_email, cl.eco_first_name, cl.eco_last_name
ORDER BY COUNT(o.eco_order_id) DESC; 


-- ----------------------------------------------------------------------------
-- Query 6: Total financial asset value stored per warehouse center 
-- Destinatario: General Manager (Gerente General)
-- ----------------------------------------------------------------------------
SELECT 
    dc.eco_center_name AS "Warehouse Hub",
    SUM(i.eco_quantity) AS "Total Physical Units",
    SUM(i.eco_quantity * p.eco_unit_price) AS "Total Value Estimation"
FROM eco_inventory i
INNER JOIN eco_product p ON i.eco_product_id = p.eco_product_id
INNER JOIN eco_distribution_center dc ON i.eco_center_id = dc.eco_center_id
GROUP BY dc.eco_center_id, dc.eco_center_name
ORDER BY SUM(i.eco_quantity * p.eco_unit_price) DESC;
