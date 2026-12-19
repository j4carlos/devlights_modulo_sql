-- EJERCIO 1 - INNER JOIN
SELECT 
	pv.nombre AS proveedor,
	pd.nombre AS producto
FROM proveedores pv
INNER JOIN productos pd ON pv.id = pd.proveedor_id
ORDER BY proveedor ASC, producto DESC;

-- LEFT JOIN
-- EJERCICIO 2
SELECT 
    pv.id,
    pv.nombre AS proveedor,
    COUNT(pd.id) AS cantidad_productos
FROM proveedores pv
LEFT JOIN productos pd ON pv.id = pd.proveedor_id
GROUP BY pv.id, pv.nombre
ORDER BY cantidad_productos DESC;

-- EJERCICIO 3
SELECT v.*
FROM ventas v
LEFT JOIN venta_productos vp ON v.id = vp.venta_id
WHERE vp.venta_id IS NULL
ORDER BY v.fecha DESC, v.id DESC;

-- EJERCICIO 4 - RIGHT JOIN
SELECT 
    mp.id,
    mp.nombre AS metodo_pago,
    COUNT(v.id) AS cantidad_ventas
FROM ventas v
RIGHT JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
GROUP BY mp.id, mp.nombre
ORDER BY cantidad_ventas DESC, metodo_pago ASC;

-- EJERCICIO 5 - FULL OUTER JOIN
SELECT 
    pd.id,
    pd.nombre AS producto,
    pd.stock,
    pd.precio
FROM productos pd
FULL OUTER JOIN venta_productos vp ON pd.id = vp.producto_id
WHERE pd.id IS NOT NULL
  AND vp.producto_id IS NULL
ORDER BY pd.nombre ASC;

-- EJERCICIO 6 - CROSS JOIN
SELECT 
    pd.nombre AS producto,
    pd.precio,
    mp.nombre AS metodo_pago
FROM productos pd
CROSS JOIN metodos_pago mp
ORDER BY pd.nombre ASC, mp.nombre ASC;
-- Y cuantas filas tiene?:
SELECT 
    (SELECT COUNT(*) FROM productos) * 
	(SELECT COUNT(*) FROM metodos_pago) 
AS total_combinaciones;

-- JOIN MULTIPLE
-- EJERCICIO 7
SELECT 
    v.id AS venta_id,
    c.nombre AS cliente,
    v.fecha,
    COALESCE(SUM(vp.cantidad), 0) AS total_unidades
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.id
LEFT JOIN venta_productos vp ON v.id = vp.venta_id
GROUP BY v.id, c.nombre, v.fecha
ORDER BY v.fecha DESC;

-- EJERCICIO 8
SELECT 
    pv.id,
    pv.nombre AS proveedor,
    COALESCE(SUM(vp.cantidad * vp.precio_unitario), 0) AS total_facturado
FROM proveedores pv
LEFT JOIN productos pd ON pv.id = pd.proveedor_id
LEFT JOIN venta_productos vp ON pd.id = vp.producto_id
GROUP BY pv.id, pv.nombre
ORDER BY total_facturado DESC, proveedor ASC;

-- JOIN MULITPLE COMBINADO
-- EJERCICIO 9
SELECT 
    pd.id,
    pd.nombre AS producto,
    pv.nombre AS proveedor,
    COALESCE(SUM(vp.cantidad), 0) AS unidades_vendidas
FROM productos pd
INNER JOIN proveedores pv ON pd.proveedor_id = pv.id
LEFT JOIN venta_productos vp ON pd.id = vp.producto_id
GROUP BY pd.id, pd.nombre, pv.nombre
ORDER BY unidades_vendidas DESC, producto ASC;

-- EJERCICIO 10
SELECT 
    v.id AS venta_id,
    c.nombre AS cliente,
    mp.nombre AS metodo_pago,
    COUNT(DISTINCT vp.producto_id) AS productos_distintos
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.id
INNER JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
LEFT JOIN venta_productos vp ON v.id = vp.venta_id
GROUP BY v.id, c.nombre, mp.nombre
ORDER BY v.id DESC;

--EJERCICIO 11
SELECT 
    pv.id,
    pv.nombre AS proveedor,
    COUNT(DISTINCT vp.venta_id) AS ventas_distintas
FROM proveedores pv
LEFT JOIN productos pd ON pv.id = pd.proveedor_id
INNER JOIN venta_productos vp ON pd.id = vp.producto_id
GROUP BY pv.id, pv.nombre
ORDER BY ventas_distintas DESC, proveedor ASC;

/*
	El segundo INNER JOIN anula el efecto del primer LEFT JOIN 
	y descarta tanto a los proveedores sin productos como a los
	que tienen productos nunca vendidos
*/
-- Doble LEFT JOIN
SELECT
    pv.id,
    pv.nombre AS proveedor,
    COUNT(DISTINCT vp.venta_id) AS ventas_distintas
FROM proveedores pv
LEFT JOIN productos pd ON pv.id = pd.proveedor_id
LEFT JOIN venta_productos vp ON pd.id = vp.producto_id
GROUP BY pv.id, pv.nombre
ORDER BY ventas_distintas DESC, proveedor ASC;
