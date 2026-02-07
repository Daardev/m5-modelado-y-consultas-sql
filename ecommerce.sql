-- B) DDL - TABLAS

DROP TABLE IF EXISTS orden_items;
DROP TABLE IF EXISTS ordenes;
DROP TABLE IF EXISTS inventario;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS usuarios;

CREATE TABLE usuarios (
  id_usuario SERIAL PRIMARY KEY,
  nombre TEXT NOT NULL,
  email TEXT UNIQUE,
  creado_en TIMESTAMP DEFAULT now()
);

CREATE TABLE productos (
  id_producto SERIAL PRIMARY KEY,
  nombre TEXT NOT NULL,
  precio NUMERIC(10,2) NOT NULL,
  activo BOOLEAN DEFAULT TRUE
);

CREATE TABLE inventario (
  id_producto INT PRIMARY KEY,
  stock INT CHECK (stock >= 0),
  FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
);

CREATE TABLE ordenes (
  id_orden SERIAL PRIMARY KEY,
  id_usuario INT NOT NULL,
  fecha DATE NOT NULL,
  total NUMERIC(12,2),
  FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE RESTRICT
);

CREATE TABLE orden_items (
  id_item SERIAL PRIMARY KEY,
  id_orden INT NOT NULL,
  id_producto INT NOT NULL,
  cantidad INT CHECK (cantidad > 0),
  precio_unitario NUMERIC(10,2),
  FOREIGN KEY (id_orden) REFERENCES ordenes(id_orden) ON DELETE CASCADE,
  FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);

-- Índices mínimos
CREATE INDEX idx_ordenes_fecha ON ordenes(fecha);
CREATE INDEX idx_ordenes_usuario ON ordenes(id_usuario);

-- C) DML - INSERTS

-- Usuarios
INSERT INTO usuarios (nombre, email) VALUES
('Ana Pérez', 'ana@mail.com'),
('Juan Soto', 'juan@mail.com'),
('María López', 'maria@mail.com'),
('Pedro Díaz', 'pedro@mail.com'),
('Lucía Torres', 'lucia@mail.com');

-- Productos
INSERT INTO productos (nombre, precio) VALUES
('Notebook', 800000),
('Mouse', 15000),
('Teclado', 30000),
('Monitor', 200000),
('Audífonos', 50000);

-- Inventario
INSERT INTO inventario (id_producto, stock) VALUES
(1, 10),
(2, 4),
(3, 8),
(4, 2),
(5, 15);

-- Órdenes
INSERT INTO ordenes (id_usuario, fecha) VALUES
(1, '2022-12-10'),
(2, '2022-12-15'),
(1, '2022-12-20'),
(3, '2022-11-05'),
(2, '2022-01-12');

-- Ítems de órdenes
INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 800000),
(1, 2, 2, 15000),
(2, 3, 1, 30000),
(2, 4, 1, 200000),
(3, 5, 3, 50000),
(4, 2, 1, 15000),
(5, 1, 1, 800000);

-- D) CONSULTAS


-- Oferta verano: -20%

UPDATE productos
SET precio = ROUND(precio * 0.80, 2);


-- Stock crítico (<=5)

SELECT p.id_producto, p.nombre, i.stock
FROM inventario i
JOIN productos p USING (id_producto)
WHERE i.stock <= 5;


-- Simular compra (IVA 19%)


-- 1) Crear orden
INSERT INTO ordenes (id_usuario, fecha)
VALUES (1, '2022-12-15')
RETURNING id_orden;

-- 2) Insertar ítems (usar el id_orden devuelto)
-- Ejemplo usando id_orden = 6
INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) VALUES
(6, 1, 1, 800000),
(6, 2, 2, 15000),
(6, 3, 1, 30000);

-- 3) Totales
SELECT
  SUM(oi.cantidad * oi.precio_unitario) AS subtotal,
  ROUND(SUM(oi.cantidad * oi.precio_unitario) * 1.19, 2) AS total_con_iva
FROM orden_items oi
WHERE oi.id_orden = 6;


-- Total ventas diciembre 2022

SELECT SUM(oi.cantidad * oi.precio_unitario) AS total_neto
FROM ordenes o
JOIN orden_items oi ON oi.id_orden = o.id_orden
WHERE o.fecha BETWEEN '2022-12-01' AND '2022-12-31';


-- Usuario con más compras (2022)

WITH por_usuario AS (
  SELECT id_usuario, COUNT(*) AS ordenes
  FROM ordenes
  WHERE fecha BETWEEN '2022-01-01' AND '2022-12-31'
  GROUP BY id_usuario
)
SELECT *
FROM por_usuario
ORDER BY ordenes DESC
LIMIT 1;
