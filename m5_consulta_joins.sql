-- Motor utilizado: SQL Server (SSMS)
-- Pre-entrega 5: Cruzando tablas para enriquecer el análisis
-- Base de datos: Ventas_Tech_DB (tablas: categorias, clientes, productos, ventas)

USE Ventas_Tech_DB;


-- === CONSULTA 1: VISTA BASE DEL PROYECTO (INNER JOIN) ===
-- Propósito: una fila por venta con cliente, ciudad, producto y categoría.

SELECT
    v.fecha_venta,
    v.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  AS p   ON v.id_producto  = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: devuelve 10 filas, una por cada venta, así que ninguna quedó sin cliente ni producto.
-- Computación concentra 4.950 de los 6.444 facturados (76,8%) y Buenos Aires es la ciudad que más compra (2.640).

-- === CONSULTA 2: CLIENTES SIN VENTAS (LEFT JOIN) ===
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 clientes sin compras; los 5 clientes registrados compraron al menos una vez.
-- Para CRM no hay una lista de clientes inactivos que contactar por ahora.

-- === CONSULTA 3: PRODUCTOS SIN VENTAS (LEFT JOIN) ===
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área de producto los revise.
SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos AS p
LEFT JOIN ventas     AS v   ON p.id_producto  = v.id_producto
LEFT JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 productos sin ventas; los 6 artículos del catálogo se vendieron al menos una vez.
-- Para producto no hay artículos sin rotación que revisar en este período.

-- === CONSULTA 4: CONSOLIDADO POR PERÍODO (UNION ALL) ===
-- Propósito: comparar la facturación de la primera y la segunda mitad de marzo de 2024.
-- La columna "periodo" no existe en las tablas: se crea como valor fijo en cada SELECT.
SELECT periodo, SUM(total) AS total_periodo
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Primera mitad de marzo' AS periodo
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Segunda mitad de marzo' AS periodo
    FROM ventas
    WHERE fecha_venta >= '2024-03-11'
) AS consolidado
GROUP BY periodo;
-- Hallazgo: la primera mitad de marzo facturó 3.620 (56,2%) y la segunda 2.824 (43,8%).
-- Entre los dos períodos suman 6.444, igual que el total de la Consulta 1 del M4, así que ninguna venta se perdió ni se duplicó.
