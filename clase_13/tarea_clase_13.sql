-- =====================================
-- 				VISTAS
-- =====================================

-- EJERCICIO 1
CREATE OR REPLACE VIEW vista_detalle_ventas AS
SELECT
    v.id AS venta_id,
    v.fecha,
    c.nombre AS cliente,
    mp.nombre AS metodo_pago,
    pd.nombre AS producto,
    pv.nombre AS proveedor,
    vp.cantidad,
    vp.precio_unitario,
    (vp.cantidad * vp.precio_unitario) AS subtotal
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.id
INNER JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
INNER JOIN venta_productos vp ON v.id = vp.venta_id
INNER JOIN productos pd ON vp.producto_id = pd.id
INNER JOIN proveedores pv ON pd.proveedor_id = pv.id;

SELECT *
FROM vista_detalle_ventas
ORDER BY fecha DESC, venta_id DESC, producto ASC;

-- EJERCICIO 2a
SELECT
    cliente,
    COALESCE(SUM(subtotal), 0) AS total_gastado
FROM vista_detalle_ventas
GROUP BY cliente
ORDER BY total_gastado DESC, cliente ASC;

-- EJERCICIO 2b
SELECT
    producto,
    SUM(cantidad) AS unidades_vendidas
FROM vista_detalle_ventas
GROUP BY producto
ORDER BY unidades_vendidas DESC, producto ASC;

-- EJERCICIO 3
CREATE OR REPLACE VIEW vista_stock_bajo AS
SELECT
    pd.id,
    pd.nombre,
    pd.stock,
    pv.nombre AS proveedor,
    pv.telefono AS telefono_proveedor
FROM productos pd
INNER JOIN proveedores pv ON pd.proveedor_id = pv.id
WHERE pd.stock < 10;

SELECT *
FROM vista_stock_bajo
ORDER BY stock ASC, nombre ASC;

-- EJERCICIO 4
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_ventas_por_mes AS
SELECT
    DATE_TRUNC('month', v.fecha)::DATE AS mes,
    COUNT(DISTINCT v.id) AS cantidad_ventas,
    COALESCE(SUM(vp.cantidad * vp.precio_unitario), 0) AS total_vendido
FROM ventas v
LEFT JOIN venta_productos vp ON v.id = vp.venta_id
GROUP BY DATE_TRUNC('month', v.fecha)
ORDER BY mes DESC;

SELECT *
FROM mv_ventas_por_mes
ORDER BY mes DESC;

-- Insertar una venta nueva (y su detalle)
WITH nueva_venta AS (
    INSERT INTO ventas (cliente_id, metodo_pago_id, fecha, total)
    SELECT c.id, mp.id, NOW(), 0
    FROM clientes c
    CROSS JOIN metodos_pago mp
    ORDER BY c.id ASC, mp.id ASC
    LIMIT 1
    RETURNING id, fecha
),
primer_producto AS (
    SELECT id, precio
    FROM productos
    ORDER BY id ASC
    LIMIT 1
)
INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
SELECT nv.id, pp.id, 1, pp.precio
FROM nueva_venta nv
CROSS JOIN primer_producto pp;

-- Volver a consultar mv_ventas_por_mes:
-- ¿Cambió? NO. Una vista materializada almacena el resultado físico en disco y no se
-- actualiza automáticamente al insertar ventas nuevas hasta ejecutar REFRESH MATERIALIZED VIEW.
SELECT *
FROM mv_ventas_por_mes
ORDER BY mes DESC;

REFRESH MATERIALIZED VIEW mv_ventas_por_mes;

SELECT *
FROM mv_ventas_por_mes
ORDER BY mes DESC;


-- =====================================
-- 				INDICES
-- =====================================

-- EJERCICIO 5
/*
  ¿Qué columnas ya tienen índice y por qué?
  PostgreSQL crea automáticamente un índice único (B-tree) para cada restricción PRIMARY KEY
  y UNIQUE definida en las tablas . En cambio, las columnas FOREIGN KEY
  NO crean índices automáticamente en PostgreSQL.
*/
SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- EJERCICIO 6
CREATE TABLE prueba_indices (
    id INT,
    cliente_id INT,
    fecha TIMESTAMP,
    total NUMERIC(12, 2)
);

INSERT INTO prueba_indices (id, cliente_id, fecha, total)
SELECT
    g AS id,
    (1 + floor(random() * 5000))::INT AS cliente_id,
    NOW() - (random() * INTERVAL '365 days') AS fecha,
    ROUND((10 + random() * 500)::NUMERIC, 2) AS total
FROM generate_series(1, 1000000) AS g;

-- Antes del índice
EXPLAIN ANALYZE
SELECT *
FROM prueba_indices
WHERE cliente_id = 42;

CREATE INDEX idx_prueba_indices_cliente_id ON prueba_indices (cliente_id);

-- Después del índice
EXPLAIN ANALYZE
SELECT *
FROM prueba_indices
WHERE cliente_id = 42;

/*
  - Se hicieron dos pruebas (una nueva por peticion de correcion)
  - Sin índice -> Tipo de scan: Seq Scan | Execution Time: 99.579 ms / 95.774 ms
  - Con índice -> Tipo de scan: Bitmap Index Scan + Bitmap Heap Scan | Execution Time: 0.533 ms / 0.427 ms
  - Con índice va casi x200 veces mas rapido en las pruebas (x186.8 y x224.3)
*/

DROP TABLE prueba_indices;

SELECT tablename
FROM pg_tables
WHERE schemaname = 'public' AND tablename = 'prueba_indices';

-- EJERCICIO 7
CREATE INDEX IF NOT EXISTS idx_ventas_cliente_id ON ventas (cliente_id);
CREATE INDEX IF NOT EXISTS idx_venta_productos_producto_id ON venta_productos (producto_id);
CREATE INDEX IF NOT EXISTS idx_ventas_fecha ON ventas (fecha);

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN (
      'idx_ventas_cliente_id',
      'idx_venta_productos_producto_id',
      'idx_ventas_fecha'
  )
ORDER BY tablename, indexname;

-- =====================================
-- 		 FUNCIONES Y PROCEDIMIENTOS
-- =====================================

-- EJERCICIO 8
CREATE OR REPLACE FUNCTION fn_total_gastado(p_cliente_id INT)
RETURNS NUMERIC(12, 2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total NUMERIC(12, 2);
BEGIN
    SELECT COALESCE(SUM(vp.cantidad * vp.precio_unitario), 0)
    INTO v_total
    FROM ventas v
    INNER JOIN venta_productos vp ON v.id = vp.venta_id
    WHERE v.cliente_id = p_cliente_id;

    RETURN COALESCE(v_total, 0);
END;
$$;

SELECT
    c.id,
    c.nombre AS cliente,
    fn_total_gastado(c.id) AS total_gastado
FROM clientes c
ORDER BY total_gastado DESC, c.nombre ASC;

-- EJERCICIO 9
CREATE OR REPLACE PROCEDURE sp_aumentar_precios(
    p_proveedor_id INT,
    p_porcentaje NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_actualizados INT;
BEGIN
    UPDATE productos
    SET precio = ROUND((precio * (1 + p_porcentaje / 100.0))::NUMERIC, 2)
    WHERE proveedor_id = p_proveedor_id;

    GET DIAGNOSTICS v_actualizados = ROW_COUNT;
    RAISE NOTICE 'Productos actualizados: %', v_actualizados;
END;
$$;

-- Precios ANTES del aumento del 10 % para "Lácteos del Valle"
SELECT
    pd.id,
    pd.nombre AS producto,
    pv.nombre AS proveedor,
    pd.precio AS precio_antes
FROM productos pd
INNER JOIN proveedores pv ON pd.proveedor_id = pv.id
WHERE pv.nombre = 'Lácteos del Valle'
ORDER BY pd.id;

-- Ejecutar procedimiento aumentando 10 %
DO $$
DECLARE
    v_proveedor_id INT;
BEGIN
    SELECT id INTO v_proveedor_id
    FROM proveedores
    WHERE nombre = 'Lácteos del Valle';

    CALL sp_aumentar_precios(v_proveedor_id, 10);
END;
$$;

-- Precios DESPUÉS del aumento del 10 % para "Lácteos del Valle"
SELECT
    pd.id,
    pd.nombre AS producto,
    pv.nombre AS proveedor,
    pd.precio AS precio_despues
FROM productos pd
INNER JOIN proveedores pv ON pd.proveedor_id = pv.id
WHERE pv.nombre = 'Lácteos del Valle'
ORDER BY pd.id;

-- =====================================
-- 		 		 TRIGGERS
-- =====================================

-- EJERCICIO 10
CREATE OR REPLACE FUNCTION fn_descontar_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock_actual INT;
BEGIN
    SELECT stock
    INTO v_stock_actual
    FROM productos
    WHERE id = NEW.producto_id
    FOR UPDATE;

    IF v_stock_actual IS NULL THEN
        RAISE EXCEPTION 'El producto con id % no existe.', NEW.producto_id;
    END IF;

    IF v_stock_actual < NEW.cantidad THEN
        RAISE EXCEPTION 'Stock insuficiente para el producto id % (stock actual: %, solicitado: %).',
            NEW.producto_id, v_stock_actual, NEW.cantidad;
    END IF;

    UPDATE productos
    SET stock = stock - NEW.cantidad
    WHERE id = NEW.producto_id;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_descontar_stock ON venta_productos;

CREATE TRIGGER trg_descontar_stock
AFTER INSERT ON venta_productos
FOR EACH ROW
EXECUTE FUNCTION fn_descontar_stock();

-- Stock de "Leche Entera" ANTES de la venta
SELECT id, nombre, stock, precio
FROM productos
WHERE nombre ILIKE 'Leche Entera';

-- Crear venta nueva obteniendo su id con RETURNING y agregar 1 unidad de "Leche Entera"
WITH venta_creada AS (
    INSERT INTO ventas (cliente_id, metodo_pago_id, fecha, total)
    SELECT c.id, mp.id, NOW(), 0
    FROM clientes c
    CROSS JOIN metodos_pago mp
    ORDER BY c.id ASC, mp.id ASC
    LIMIT 1
    RETURNING id
),
leche AS (
    SELECT id, precio
    FROM productos
    WHERE nombre ILIKE 'Leche Entera'
    LIMIT 1
)
INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
SELECT vc.id, l.id, 1, l.precio
FROM venta_creada vc
CROSS JOIN leche l
RETURNING venta_id, producto_id, cantidad, precio_unitario;

-- Stock de "Leche Entera" DESPUÉS de la venta
SELECT id, nombre, stock, precio
FROM productos
WHERE nombre ILIKE 'Leche Entera';

-- Detalle de la última venta creada para confirmar que se guardó la línea
SELECT
    vp.venta_id,
    pd.nombre AS producto,
    vp.cantidad,
    vp.precio_unitario
FROM venta_productos vp
INNER JOIN productos pd ON vp.producto_id = pd.id
WHERE vp.venta_id = (SELECT MAX(id) FROM ventas);

-- EJERCICIO 11
/*
  ¿Qué pasa? ¿Se guardó la línea en venta_productos?
  Al intentar insertar "Jamón Cocido" (con stock 0), el trigger trg_descontar_stock detecta
  que el stock disponible es menor que la cantidad solicitada y lanza una excepción
  (RAISE EXCEPTION). PostgreSQL aborta automáticamente esa sentencia INSERT, por lo que
  NO se descuenta stock ni se guarda la línea en venta_productos.
*/
INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
SELECT
    (SELECT MAX(id) FROM ventas),
    pd.id,
    1,
    pd.precio
FROM productos pd
WHERE pd.nombre = 'Jamón Cocido';

SELECT
    vp.venta_id,
    pd.nombre AS producto,
    vp.cantidad,
    vp.precio_unitario
FROM venta_productos vp
INNER JOIN productos pd ON vp.producto_id = pd.id
WHERE vp.venta_id = (SELECT MAX(id) FROM ventas);
