-- Ejercicios clase 9
-- Creacion de las tablas
CREATE TABLE apartments (
	id				SERIAL PRIMARY KEY,
	name			VARCHAR(50),
	address			VARCHAR(50),
	city			VARCHAR(50),
	postal_code		VARCHAR(10),
	bedrooms		INT,
	area_m2			NUMERIC(6,2),
	price			NUMERIC(10,2),
	available		BOOLEAN,
	published_date	DATE
);

-- Datos generados con IA para completarla
INSERT INTO apartments (name, address, city, postal_code, bedrooms, area_m2, price, available, published_date) VALUES
('Depto A', 'Av. Siempre Viva 123', 'Buenos Aires', 'C1000', 2, 55.5, 120000.00, TRUE, '2025-01-10'),
('Loft Palermo', 'Honduras 4800', 'Buenos Aires', 'C1414', 1, 42.0, 95000.00, TRUE, '2025-02-15'),
('Torre Belgrano', 'Av. Cabildo 2100', 'Buenos Aires', 'C1428', 3, 85.0, 185000.00, FALSE, '2025-03-01'),
('Studio Recoleta', 'Av. Callao 1200', 'Buenos Aires', 'C1023', 1, 35.0, 80000.00, TRUE, '2025-03-12'),
('PH San Telmo', 'Defensa 800', 'Buenos Aires', 'C1065', 2, 70.0, 135000.00, TRUE, '2025-04-05'),
('Vista al Río', 'Av. Libertador 4500', 'Buenos Aires', 'C1426', 4, 120.5, 290000.00, FALSE, '2025-04-20'),
('Depto Centro', 'Av. Corrientes 1500', 'Buenos Aires', 'C1042', 2, 50.0, 110000.00, TRUE, '2025-05-02'),
('Nunciatura Norte', 'Amenábar 3200', 'Buenos Aires', 'C1429', 3, 90.0, 210000.00, TRUE, '2025-05-18'),
('Monoambiente Almagro', 'Rivadavia 4100', 'Buenos Aires', 'C1205', 1, 28.5, 65000.00, FALSE, '2025-06-01'),
('Cabaña Córdoba', 'San Martín 450', 'Córdoba', 'X5000', 2, 65.0, 90000.00, TRUE, '2025-06-15'),
('Nueva Córdoba Loft', 'Chacabuco 700', 'Córdoba', 'X5000', 1, 40.0, 75000.00, TRUE, '2025-07-01'),
('Residencia Guemes', 'Belgrano 900', 'Córdoba', 'X5000', 3, 95.0, 150000.00, FALSE, '2025-07-10'),
('Depto Parque', 'Av. Hipólito Yrigoyen 200', 'Córdoba', 'X5000', 2, 60.0, 98000.00, TRUE, '2025-07-22'),
('Rosario Centro', 'Córdoba 1200', 'Rosario', 'S2000', 2, 58.0, 92000.00, TRUE, '2025-08-01'),
('Pichincha Suite', 'Brown 2400', 'Rosario', 'S2000', 1, 45.0, 82000.00, TRUE, '2025-08-14'),
('Torre Paraná', 'Av. Illia 500', 'Rosario', 'S2000', 3, 88.0, 160000.00, FALSE, '2025-08-25'),
('Mendoza Central', 'Mitre 750', 'Mendoza', 'M5500', 2, 62.0, 105000.00, TRUE, '2025-09-03'),
('Loft Chacras', 'Viamonte 5000', 'Mendoza', 'M5507', 1, 50.0, 115000.00, TRUE, '2025-09-15'),
('Vista Cordillera', 'Av. Emilio Civit 300', 'Mendoza', 'M5500', 3, 110.0, 220000.00, TRUE, '2025-10-01'),
('Mar del Plata Playa', 'Boulevard Marítimo 1500', 'Mar del Plata', 'B7600', 2, 68.0, 140000.00, FALSE, '2025-10-12'),
('Studio Colón', 'Av. Colón 2200', 'Mar del Plata', 'B7600', 1, 32.0, 70000.00, TRUE, '2025-10-20'),
('Duplex Güemes', 'Olavarría 3000', 'Mar del Plata', 'B7600', 3, 100.0, 195000.00, TRUE, '2025-11-05'),
('La Plata Imperial', 'Calle 51 800', 'La Plata', 'B1900', 2, 57.0, 95000.00, TRUE, '2025-11-18'),
('Depto Catedral', 'Calle 14 700', 'La Plata', 'B1900', 1, 41.0, 78000.00, TRUE, '2025-12-01'),
('Tucumán Norte', '25 de Mayo 400', 'San Miguel de Tucumán', 'T4000', 2, 60.0, 85000.00, FALSE, '2025-12-10'),
('Salta Colonial', 'España 600', 'Salta', 'A4400', 3, 92.0, 130000.00, TRUE, '2026-01-05'),
('Neuquén Patagonia', 'Álvaro Barros 300', 'Neuquén', 'Q8300', 2, 64.0, 115000.00, TRUE, '2026-01-15'),
('Bariloche Lago', 'Bustillo Km 4', 'San Carlos de Bariloche', 'R8400', 3, 105.0, 250000.00, TRUE, '2026-02-01'),
('San Juan Sol', 'Av. Libertador San Martín 900', 'San Juan', 'J5400', 2, 59.0, 88000.00, TRUE, '2026-02-14'),
('Ushuaia Austral', 'San Martín 1200', 'Ushuaia', 'V9410', 2, 55.0, 160000.00, TRUE, '2026-03-01');

CREATE TABLE sales (
    id SERIAL PRIMARY KEY,
    product VARCHAR(50),
    category VARCHAR(30),
    price NUMERIC,
    quantity INT,
    sale_date DATE
);

INSERT INTO sales (product, category, price, quantity, sale_date) VALUES
('Mouse', 'Electronics', 15, 4, '2023-07-10'),
('Keyboard', 'Electronics', 30, 2, '2023-07-11'),
('Notebook', 'Stationery', 8, 10, '2023-07-12'),
('Pen', 'Stationery', 2, 25, '2023-07-13'),
('Headphones', 'Electronics', 40, 3, '2023-07-14'),
('Monitor', 'Electronics', 120, 1, '2023-07-15'),
('Desk Chair', 'Furniture', 85, 2, '2023-07-16'),
('Notebook Case', 'Accessories', 25, 3, '2023-07-17'),
('Printer Paper', 'Stationery', 6, 15, '2023-07-18'),
('USB Drive', 'Electronics', 12, 5, '2023-07-19'),
('Desk Lamp', 'Furniture', 35, 4, '2023-07-20'),
('Stapler', 'Stationery', 7, 6, '2023-07-21'),
('Calculator', 'Electronics', 20, 3, '2023-07-22'),
('Water Bottle', 'Accessories', 10, 8, '2023-07-23'),
('Laptop Stand', 'Accessories', 45, 2, '2023-07-24'),
('Office Desk', 'Furniture', 150, 1, '2023-07-25'),
('Whiteboard', 'Furniture', 60, 1, '2023-07-26'),
('Marker Set', 'Stationery', 5, 12, '2023-07-27'),
('Mouse Pad', 'Accessories', 8, 7, '2023-07-28'),
('Webcam', 'Electronics', 50, 2, '2023-07-29'),
('Smartphone', 'Electronics', 300, 1, '2023-07-30'),
('Notebook Pro', 'Electronics', 900, 1, '2023-07-31'),
('File Cabinet', 'Furniture', 120, 1, '2023-08-01'),
('Backpack', 'Accessories', 40, 3, '2023-08-02'),
('Binder', 'Stationery', 4, 20, '2023-08-03'),
('Headset Stand', 'Accessories', 15, 5, '2023-08-04'),
('Desk Organizer', 'Accessories', 12, 6, '2023-08-05'),
('Laptop Sleeve', 'Accessories', 30, 2, '2023-08-06'),
('Paper Clips', 'Stationery', 1, 50, '2023-08-07'),
('Surge Protector', 'Electronics', 25, 3, '2023-08-08'),
('Pen Holder', 'Accessories', 5, 10, '2023-08-09');

-- -------------Parte 1--------------------
-- Ejercicio 1
SELECT * 
FROM apartments
WHERE available = true
ORDER BY price ASC;

-- Ejercicio 2
SELECT city, ROUND(AVG(price),2)
FROM apartments
GROUP BY city;

-- Ejercicio 3
SELECT *
FROM apartments
WHERE bedrooms >= 2 AND area_m2 >= 60;


-- -------------Parte 2--------------------
-- Ejercicio 1
SELECT *
FROM sales
WHERE category = 'Electronics';

-- Ejercicio 2
SELECT category, SUM(price * quantity) AS category_sales
FROM sales
GROUP BY category;

-- Ejercicio 3
SELECT category, SUM(price * quantity) AS category_sales
FROM sales
GROUP BY category
ORDER BY category_sales DESC
LIMIT 1;

-- Ejercicio 4
SELECT *
FROM sales
WHERE price > 20;

-- Ejercicio 5
SELECT product, SUM(quantity) AS total_quantity
FROM sales
GROUP BY product;

-- Ejercicio 6
SELECT product, ROUND(AVG(price * quantity),2) AS avg_income_product
FROM sales
GROUP BY product;

-- Ejercicio 7
SELECT product, SUM(quantity) AS total_quantity
FROM sales
GROUP BY product
ORDER BY total_quantity DESC
LIMIT 3;

-- Ejercicio 8
SELECT *
FROM sales
WHERE sale_date > '2023-07-12';

-- Ejercicio 9
SELECT category, SUM(price * quantity) AS total_income
FROM sales
GROUP BY category
HAVING SUM(price * quantity) > 50;

-- Ejercicio 10
SELECT *
FROM sales
WHERE product LIKE 'H%';

-- Ejercicio 11
SELECT category, ROUND(AVG(quantity),2) AS average_sales
FROM sales
GROUP BY category;

-- Ejercicio 12
SELECT id, product, category, price * quantity AS income, sale_date
FROM sales
ORDER BY income DESC;

-- Ejercicio 13
SELECT *
FROM sales
WHERE category = 'Electronics' 
	AND quantity > 2 
	AND price < 40;