-- Motor utilizado: MySQL 8.0
-- =====================================================================
-- Proyecto  : Ventas_Tech_DB (TechStore)
-- Autor     : Lucas Palmioli
-- Curso     : Data Analytics, Coderhouse
-- Entrega   : Pre-entrega 3, Módulo 3
-- Fecha     : Diciembre de 2026
--
-- Descripción:
--   Crea y carga la base Ventas_Tech_DB con cuatro tablas normalizadas
--   (3NF): categorias, clientes, productos y ventas.
--   Mantiene la misma lógica del modelo de RetailPro (módulos 1 y 2):
--   la categoría va en su propia tabla y ventas es la tabla de hechos,
--   conectada con las demás mediante claves foráneas (FK).
--
-- Tipos adaptados a MySQL: el booleano activo usa TINYINT(1).
-- El script es repetible: se puede ejecutar varias veces seguidas.
-- =====================================================================

-- Preparación: crea la base si no existe y la selecciona
CREATE DATABASE IF NOT EXISTS Ventas_Tech_DB
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE Ventas_Tech_DB;


-- =====================================================================
-- SECCIÓN 1: DROP
-- Se eliminan las tablas en orden inverso a sus dependencias:
-- primero las que tienen clave foránea (FK), al final las que no.
-- =====================================================================
DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS categorias;


-- =====================================================================
-- SECCIÓN 2: CREATE
-- Se crean primero las tablas que no dependen de nadie (categorias y
-- clientes) y al final las que apuntan a ellas (productos y ventas).
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla categorias
-- Dependencia funcional: id_categoria -> nombre_categoria, descripcion
-- ---------------------------------------------------------------------
CREATE TABLE categorias (
    id_categoria     INT           NOT NULL,
    nombre_categoria VARCHAR(50)   NOT NULL,
    descripcion      VARCHAR(200)  NULL,
    PRIMARY KEY (id_categoria)
);

-- ---------------------------------------------------------------------
-- Tabla clientes
-- Dependencia funcional:
--   id_cliente -> nombre, email, ciudad, fecha_registro
-- El email no se puede repetir (UNIQUE).
-- ---------------------------------------------------------------------
CREATE TABLE clientes (
    id_cliente      INT           NOT NULL,
    nombre          VARCHAR(100)  NOT NULL,
    email           VARCHAR(100)  NULL,
    ciudad          VARCHAR(50)   NULL,
    fecha_registro  DATE          NOT NULL,
    PRIMARY KEY (id_cliente),
    CONSTRAINT uq_clientes_email UNIQUE (email)
);

-- ---------------------------------------------------------------------
-- Tabla productos
-- Dependencia funcional:
--   id_producto -> nombre_producto, id_categoria, precio, stock, activo
-- id_categoria es una clave foránea (FK) hacia categorias: el nombre de
-- la categoría vive solo en categorias y no se repite en cada producto.
-- ---------------------------------------------------------------------
CREATE TABLE productos (
    id_producto      INT            NOT NULL,
    nombre_producto  VARCHAR(100)   NOT NULL,
    id_categoria     INT            NULL,
    precio           DECIMAL(10,2)  NOT NULL,
    stock            INT            NULL DEFAULT 0,
    activo           TINYINT(1)     NULL DEFAULT 1,
    PRIMARY KEY (id_producto),
    CONSTRAINT fk_productos_categorias FOREIGN KEY (id_categoria)
        REFERENCES categorias (id_categoria)
);

-- ---------------------------------------------------------------------
-- Tabla ventas (tabla de hechos)
-- Dependencia funcional:
--   id_venta -> id_cliente, id_producto, cantidad, precio_unitario,
--               fecha_venta
-- Cada fila es la venta de un producto a un cliente.
--   id_venta        identifica la venta (es el registro).
--   cantidad        son las unidades vendidas de ese producto.
--   precio_unitario es el precio al momento de la venta; se guarda aquí
--                   porque productos.precio puede cambiar con el tiempo.
-- Para contar ventas se usa COUNT(id_venta); para contar unidades,
-- SUM(cantidad).
-- ---------------------------------------------------------------------
CREATE TABLE ventas (
    id_venta         INT            NOT NULL,
    id_cliente       INT            NULL,
    id_producto      INT            NULL,
    cantidad         INT            NOT NULL,
    precio_unitario  DECIMAL(10,2)  NOT NULL,
    fecha_venta      DATE           NOT NULL,
    PRIMARY KEY (id_venta),
    CONSTRAINT fk_ventas_clientes FOREIGN KEY (id_cliente)
        REFERENCES clientes (id_cliente),
    CONSTRAINT fk_ventas_productos FOREIGN KEY (id_producto)
        REFERENCES productos (id_producto)
);


-- =====================================================================
-- SECCIÓN 3: INSERT
-- Se cargan 25 registros (4 + 5 + 6 + 10) en este orden: primero las
-- tablas sin dependencias y después las que tienen claves foráneas (FK).
-- =====================================================================

-- categorias: 4 registros
INSERT INTO categorias (id_categoria, nombre_categoria, descripcion)
VALUES
    (1, 'Computación',     'Laptops, PCs y monitores'),
    (2, 'Accesorios',      'Periféricos y complementos'),
    (3, 'Audio',           'Auriculares y parlantes'),
    (4, 'Almacenamiento',  'Discos y memorias');

-- clientes: 5 registros
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro)
VALUES
    (1, 'María López',   'maria@mail.com',  'Buenos Aires', '2024-01-05'),
    (2, 'Carlos Ruiz',   'carlos@mail.com', 'Córdoba',      '2024-01-10'),
    (3, 'Ana Gómez',     'ana@mail.com',    'Rosario',      '2024-02-01'),
    (4, 'Pedro Sanz',    'pedro@mail.com',  'Mendoza',      '2024-02-15'),
    (5, 'Laura Torres',  'laura@mail.com',  'Tucumán',      '2024-03-01');

-- productos: 6 registros
INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo)
VALUES
    (1, 'Laptop Pro 15',       1, 1200.00, 15, 1),
    (2, 'Mouse Inalámbrico',   2,   28.00, 80, 1),
    (3, 'Monitor 4K 27',       1,  450.00, 12, 1),
    (4, 'Auriculares BT Pro',  3,  120.00, 35, 1),
    (5, 'SSD Externo 1TB',     4,  130.00, 18, 1),
    (6, 'Teclado Mecánico',    2,   95.00, 40, 1);

-- ventas: 10 registros
INSERT INTO ventas (id_venta, id_cliente, id_producto, cantidad, precio_unitario, fecha_venta)
VALUES
    ( 1, 1, 1, 2, 1200.00, '2024-03-05'),
    ( 2, 2, 2, 5,   28.00, '2024-03-06'),
    ( 3, 3, 3, 1,  450.00, '2024-03-07'),
    ( 4, 1, 4, 2,  120.00, '2024-03-08'),
    ( 5, 4, 5, 3,  130.00, '2024-03-10'),
    ( 6, 2, 6, 4,   95.00, '2024-03-11'),
    ( 7, 5, 1, 1, 1200.00, '2024-03-12'),
    ( 8, 3, 2, 8,   28.00, '2024-03-13'),
    ( 9, 4, 4, 1,  120.00, '2024-03-14'),
    (10, 5, 3, 2,  450.00, '2024-03-15');


-- =====================================================================
-- SECCIÓN 4: VALIDACIÓN
-- Cada consulta tiene que devolver la cantidad de filas indicada.
-- =====================================================================
SELECT * FROM categorias;  -- esperado: 4 filas
SELECT * FROM clientes;    -- esperado: 5 filas
SELECT * FROM productos;   -- esperado: 6 filas
SELECT * FROM ventas;      -- esperado: 10 filas
