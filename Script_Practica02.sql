
CREATE DATABASE PuntoDeVenta;
GO

USE PuntoDeVenta;
GO

CREATE TABLE Producto (
    claveProducto INT PRIMARY KEY, -- Esto crea un ÍNDICE AGRUPADO
    descProd VARCHAR(100),
    precio DECIMAL(10, 2),
    stock INT
);
GO

--pequeño cambio

INSERT INTO Producto (claveProducto, descProd, precio, stock) VALUES
(10, 'Leche Entera 1L', 24.50, 150),
(20, 'Pan de Caja Blanco', 38.00, 80),
(30, 'Huevo Blanco 18 pzas', 45.00, 100),
(15, 'Yogurt Fresa 1Kg', 32.70, 60),
(40, 'Jamón de Pavo 250g', 55.00, 40),
(50, 'Queso Manchego 400g', 89.90, 30),
(25, 'Tortillas de Maíz 1Kg', 22.00, 120),
(60, 'Refresco Cola 3L', 35.00, 200),
(70, 'Atún en Agua 140g', 18.50, 250),
(80, 'Mayonesa 390g', 29.90, 70),
(5,  'Manzana Roja 1Kg', 42.00, 90),
(90, 'Arroz Grano Largo 1Kg', 30.00, 110),
(100, 'Frijol Negro 1Kg', 33.00, 100),
(12, 'Jugo de Naranja 1L', 28.50, 50),
(110, 'Aceite Vegetal 1L', 48.00, 60),
(120, 'Pasta Espagueti 200g', 7.50, 300),
(130, 'Salsa Cátsup 340g', 25.00, 80),
(140, 'Cereal de Maíz 500g', 65.00, 55),
(150, 'Galletas Marías 170g', 15.00, 150),
(160, 'Café Soluble 100g', 75.00, 45);
GO

SELECT * FROM Producto;

CREATE NONCLUSTERED INDEX IX_Producto_Desc ON Producto (descProd);
GO

SELECT * FROM Producto
WHERE descProd = 'Leche Entera 1L'; 

CREATE ROLE Supervisor;
GO
CREATE ROLE Vendedor;
GO

CREATE TABLE Venta (idVenta INT PRIMARY KEY);
CREATE TABLE DetalleVenta (idDetalle INT PRIMARY KEY);
CREATE TABLE Compra (idCompra INT PRIMARY KEY);
GO

-- Privilegios del Supervisor [cite: 41]
GRANT DELETE ON Venta TO Supervisor;
GRANT DELETE ON DetalleVenta TO Supervisor;
GRANT INSERT ON Compra TO Supervisor;

-- Privilegios del Vendedor [cite: 42]
GRANT INSERT ON Venta TO Vendedor;
GRANT INSERT ON DetalleVenta TO Vendedor;
GRANT SELECT ON Producto TO Vendedor;
GO

CREATE LOGIN sup1 WITH PASSWORD = 'sup1', CHECK_POLICY = OFF;
CREATE LOGIN sup2 WITH PASSWORD = 'sup2', CHECK_POLICY = OFF;
CREATE LOGIN sup3 WITH PASSWORD = 'sup3', CHECK_POLICY = OFF;

CREATE LOGIN ven1 WITH PASSWORD = 'ven1', CHECK_POLICY = OFF;
CREATE LOGIN ven2 WITH PASSWORD = 'ven2', CHECK_POLICY = OFF;
CREATE LOGIN ven3 WITH PASSWORD = 'ven3', CHECK_POLICY = OFF;
GO

CREATE USER sup1 FOR LOGIN sup1;
CREATE USER sup2 FOR LOGIN sup2;
CREATE USER sup3 FOR LOGIN sup3;

CREATE USER ven1 FOR LOGIN ven1;
CREATE USER ven2 FOR LOGIN ven2;
CREATE USER ven3 FOR LOGIN ven3;
GO

-- 3. Añadir los usuarios a sus respectivos roles
ALTER ROLE Supervisor ADD MEMBER sup1;
ALTER ROLE Supervisor ADD MEMBER sup2;
ALTER ROLE Supervisor ADD MEMBER sup3;

ALTER ROLE Vendedor ADD MEMBER ven1;
ALTER ROLE Vendedor ADD MEMBER ven2;
ALTER ROLE Vendedor ADD MEMBER ven3;
GO

-- Preparar tablas (Sucursal, Venta, DetalleVenta
DROP TABLE IF EXISTS DetalleVenta;
DROP TABLE IF EXISTS Venta;

CREATE TABLE Sucursal (
    idSucursal INT PRIMARY KEY,
    nombre VARCHAR(100),
    folioVentaActual INT
);
GO
INSERT INTO Sucursal (idSucursal, nombre, folioVentaActual)
VALUES (1, 'Sucursal Centro', 1000);
GO

CREATE TABLE Venta (
    idVenta INT PRIMARY KEY,
    idSucursal INT,
    fecha DATETIME DEFAULT GETDATE(),
    total DECIMAL(10, 2)
);
GO

CREATE TABLE DetalleVenta (
    idDetalle INT IDENTITY(1,1) PRIMARY KEY,
    idVenta INT,
    claveProducto INT,
    cantidad INT,
    precio DECIMAL(10, 2)
);
GO
