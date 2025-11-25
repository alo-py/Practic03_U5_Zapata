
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


--Apartir de aqui es la practica 3 FileGroups y Mirroring

--Se debe de cambiar la direccion donde se va guardar el archivo

-- 1. Creación de FileGroups
ALTER DATABASE PuntoDeVenta ADD FILEGROUP Sales2023;
ALTER DATABASE PuntoDeVenta ADD FILEGROUP Sales2024;
ALTER DATABASE PuntoDeVenta ADD FILEGROUP Sales2025;
ALTER DATABASE PuntoDeVenta ADD FILEGROUP SalesFuture; 

ALTER DATABASE PuntoDeVenta
ADD FILE (
    NAME = Sales2023Data,
    FILENAME = 'C:\Practica03\PUNTODEVENTA_FG_DATA\Sales2023File.ndf',
    SIZE = 5MB,
    MAXSIZE = UNLIMITED,
    FILEGROWTH = 5MB
)
TO FILEGROUP Sales2023;

ALTER DATABASE PuntoDeVenta
ADD FILE (
    NAME = Sales2024Data,
    FILENAME = 'C:\Practica03\PUNTODEVENTA_FG_DATA\Sales2024File.ndf',
    SIZE = 5MB,
    MAXSIZE = UNLIMITED,
    FILEGROWTH = 5MB
)
TO FILEGROUP Sales2024;

ALTER DATABASE PuntoDeVenta
ADD FILE (
    NAME = Sales2025Data,
    FILENAME = 'C:\Practica03\PUNTODEVENTA_FG_DATA\Sales2025File.ndf',
    SIZE = 5MB,
    MAXSIZE = UNLIMITED,
    FILEGROWTH = 5MB
)
TO FILEGROUP Sales2025;

ALTER DATABASE PuntoDeVenta
ADD FILE (
    NAME = SalesFutureData,
    FILENAME = 'C:\Practica03\PUNTODEVENTA_FG_DATA\SalesFutureFile.ndf',
    SIZE = 5MB,
    MAXSIZE = UNLIMITED,
    FILEGROWTH = 5MB
)
TO FILEGROUP SalesFuture;

GO


-- 2. CREACION DE PARTICIONES 
-- 2.1 Crear función de particionamiento
CREATE PARTITION FUNCTION fnVentaFecha (DATETIME)
AS RANGE LEFT
FOR VALUES (
    '20231231', -- Límite superior para Sales2023
    '20241231', -- Límite superior para Sales2024
    '20251231'  -- Límite superior para Sales2025
);
GO

-- 2.2 Crear esquema de particionamiento
CREATE PARTITION SCHEME schVentaFecha
AS PARTITION fnVentaFecha
TO (
    [PRIMARY],       -- Partición 1: Valores <='20231231' (Datos viejos/iniciales)
    Sales2024,       -- Partición 2: Valores >'20231231' y <='20241231'
    Sales2025,       -- Partición 3: Valores >'20241231' y <='20251231'
    SalesFuture      -- Partición 4: Valores >'20251231' (Datos futuros)
);
GO

-- La tabla Venta tiene una PRIMARY KEY que por defecto es un índice agrupado (CLUSERED).
-- Debemos eliminarla o convertirla a NONCLUSTERED, y luego crear el índice clúster sobre la columna de partición.
ALTER TABLE Venta DROP CONSTRAINT PK__Venta__077D56149E4AD0A2; -- El nombre de la PK puede variar, verifica.
GO

CREATE CLUSTERED INDEX cix_Venta_fecha
ON dbo.Venta (fecha)
ON schVentaFecha (fecha);
GO

-- Si aún se desea que idVenta sea la clave principal, debemos crearla como un índice no agrupado (NONCLUSTERED):
ALTER TABLE Venta ADD CONSTRAINT PK_Venta PRIMARY KEY NONCLUSTERED (idVenta) ON [PRIMARY];
GO

-- Comprobación de la tabla particionada
SELECT
    t.name AS TableName,
    i.name AS IndexName,
    ps.name AS PartitionSchemeName
FROM
    sys.tables AS t
JOIN
    sys.indexes AS i ON t.object_id = i.object_id
    AND i.type IN (0,1) -- 0: Heap (montón), 1: Clustered Index (índice agrupado)
JOIN
    sys.partition_schemes ps ON i.data_space_id = ps.data_space_id
WHERE
    t.name = 'Venta';


-- Determinar los Límites de Partición
SELECT
    t.name AS TableName,
    i.name AS IndexName,
    p.partition_number,
    f.type_desc AS PartitionFunctionType,
    r.value AS BoundaryValue 
FROM
    sys.tables AS t
JOIN
    sys.indexes AS i ON t.object_id = i.object_id
JOIN
    sys.partitions AS p ON i.object_id = p.object_id AND i.index_id = p.index_id
JOIN
    sys.partition_schemes AS s ON i.data_space_id = s.data_space_id
JOIN
    sys.partition_functions AS f ON s.function_id = f.function_id
LEFT JOIN
    sys.partition_range_values AS r ON f.function_id = r.function_id
    AND r.boundary_id = p.partition_number
WHERE
    t.name = 'Venta' AND i.type <= 1 
ORDER BY
    p.partition_number;


-- Determinar la Columna de Particionamiento
SELECT
    t.object_id AS ObjectID,
    t.name AS TableName,
    c.name AS PartitioningColumnName
FROM
    sys.tables AS t
JOIN
    sys.indexes AS i ON t.object_id = i.object_id
    AND i.type <= 1
JOIN
    sys.partition_schemes AS ps ON ps.data_space_id = i.data_space_id
JOIN
    sys.index_columns AS ic ON ic.object_id = i.object_id
    AND ic.index_id = i.index_id
    AND ic.partition_ordinal >= 1 
JOIN
    sys.columns AS c ON t.object_id = c.object_id
    AND ic.column_id = c.column_id
WHERE
    t.name = 'Venta';