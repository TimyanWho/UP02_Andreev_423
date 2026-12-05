IF DB_ID(N'UP02_Andreev_ToysDB') IS NULL CREATE DATABASE [UP02_Andreev_ToysDB];
GO
USE [UP02_Andreev_ToysDB];
GO
GO
IF OBJECT_ID(N'dbo.OrderItems', N'U') IS NOT NULL DROP TABLE dbo.OrderItems;
GO
IF OBJECT_ID(N'dbo.Orders', N'U') IS NOT NULL DROP TABLE dbo.Orders;
GO
IF OBJECT_ID(N'dbo.Products', N'U') IS NOT NULL DROP TABLE dbo.Products;
GO
IF OBJECT_ID(N'dbo.PickupPoints', N'U') IS NOT NULL DROP TABLE dbo.PickupPoints;
GO
IF OBJECT_ID(N'dbo.Customers', N'U') IS NOT NULL DROP TABLE dbo.Customers;
GO
IF OBJECT_ID(N'dbo.Users', N'U') IS NOT NULL DROP TABLE dbo.Users;
GO
IF OBJECT_ID(N'dbo.OrderStatuses', N'U') IS NOT NULL DROP TABLE dbo.OrderStatuses;
GO
IF OBJECT_ID(N'dbo.Units', N'U') IS NOT NULL DROP TABLE dbo.Units;
GO
IF OBJECT_ID(N'dbo.Categories', N'U') IS NOT NULL DROP TABLE dbo.Categories;
GO
IF OBJECT_ID(N'dbo.Manufacturers', N'U') IS NOT NULL DROP TABLE dbo.Manufacturers;
GO
IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NOT NULL DROP TABLE dbo.Suppliers;
GO
IF OBJECT_ID(N'dbo.Roles', N'U') IS NOT NULL DROP TABLE dbo.Roles;
GO
CREATE TABLE dbo.Roles (
    RoleId INT NOT NULL PRIMARY KEY,
    RoleName NVARCHAR(60) NOT NULL UNIQUE
);
CREATE TABLE dbo.Users (
    UserId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    RoleId INT NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Login NVARCHAR(150) NOT NULL UNIQUE,
    Password NVARCHAR(100) NOT NULL,
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles(RoleId)
);
CREATE TABLE dbo.Customers (
    CustomerId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FullName NVARCHAR(150) NOT NULL UNIQUE
);
CREATE TABLE dbo.Units (
    UnitId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    UnitName NVARCHAR(40) NOT NULL UNIQUE
);
CREATE TABLE dbo.Categories (
    CategoryId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CategoryName NVARCHAR(120) NOT NULL UNIQUE
);
CREATE TABLE dbo.Manufacturers (
    ManufacturerId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ManufacturerName NVARCHAR(120) NOT NULL UNIQUE
);
CREATE TABLE dbo.Suppliers (
    SupplierId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    SupplierName NVARCHAR(120) NOT NULL UNIQUE
);
CREATE TABLE dbo.Products (
    ProductId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Article NVARCHAR(30) NOT NULL UNIQUE,
    ProductName NVARCHAR(500) NOT NULL,
    UnitId INT NOT NULL,
    Price DECIMAL(12,2) NOT NULL CHECK (Price >= 0),
    SupplierId INT NOT NULL,
    ManufacturerId INT NOT NULL,
    CategoryId INT NOT NULL,
    DiscountPercent DECIMAL(5,2) NOT NULL DEFAULT(0) CHECK (DiscountPercent >= 0 AND DiscountPercent <= 100),
    StockQuantity INT NOT NULL DEFAULT(0) CHECK (StockQuantity >= 0),
    ProductDescription NVARCHAR(MAX) NULL,
    ImagePath NVARCHAR(260) NULL,
    CONSTRAINT FK_Products_Units FOREIGN KEY (UnitId) REFERENCES dbo.Units(UnitId),
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (SupplierId) REFERENCES dbo.Suppliers(SupplierId),
    CONSTRAINT FK_Products_Manufacturers FOREIGN KEY (ManufacturerId) REFERENCES dbo.Manufacturers(ManufacturerId),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(CategoryId)
);
CREATE TABLE dbo.PickupPoints (
    PickupPointId INT NOT NULL PRIMARY KEY,
    Address NVARCHAR(250) NOT NULL UNIQUE
);
CREATE TABLE dbo.OrderStatuses (
    StatusId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    StatusName NVARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE dbo.Orders (
    OrderId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    SourceOrderNumber INT NOT NULL UNIQUE,
    OrderDate DATETIME2 NULL,
    OrderDateSource NVARCHAR(50) NULL,
    DeliveryDate DATETIME2 NOT NULL,
    PickupPointId INT NOT NULL,
    CustomerId INT NOT NULL,
    PickupCode NVARCHAR(30) NOT NULL,
    StatusId INT NOT NULL,
    CONSTRAINT FK_Orders_PickupPoints FOREIGN KEY (PickupPointId) REFERENCES dbo.PickupPoints(PickupPointId),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId) REFERENCES dbo.Customers(CustomerId),
    CONSTRAINT FK_Orders_OrderStatuses FOREIGN KEY (StatusId) REFERENCES dbo.OrderStatuses(StatusId)
);
CREATE TABLE dbo.OrderItems (
    OrderItemId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES dbo.Orders(OrderId),
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId),
    CONSTRAINT UQ_OrderItems_Order_Product UNIQUE (OrderId, ProductId)
);
GO
INSERT INTO dbo.Roles (RoleId, RoleName) VALUES (1, N'Администратор'), (2, N'Менеджер'), (3, N'Авторизированный клиент');
GO
INSERT INTO dbo.Users (RoleId, FullName, Login, Password) VALUES
(1, N'Ворсин Петр Евгеньевич', N'94d5ous@gmail.com', N'uzWC67'),
(1, N'Старикова Елена Павловна', N'uth4iz@mail.com', N'2L6KZG'),
(1, N'Одинцов Серафим Артёмович', N'yzls62@outlook.com', N'JlFRCZ'),
(2, N'Михайлюк Анна Вячеславовна', N'1diph5e@tutanota.com', N'8ntwUp'),
(2, N'Ситдикова Елена Анатольевна', N'tjde7c@yahoo.com', N'YOyhfR'),
(2, N'Никифорова Весения Николаевна', N'wpmrc3do@tutanota.com', N'RSbvHv'),
(3, N'Степанов Михаил Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9'),
(3, N'Ворсин Петр Евгеньевич', N'ptec8ym@yahoo.com', N'LdNyos'),
(3, N'Старикова Елена Павловна', N'1qz4kw@mail.com', N'gynQMT'),
(3, N'Сазонов Руслан Германович', N'4np6se@mail.com', N'AtnDjr');
GO
INSERT INTO dbo.Customers (FullName) VALUES (N'Степанов Михаил Артёмович'), (N'Ворсин Петр Евгеньевич'), (N'Старикова Елена Павловна'), (N'Сазонов Руслан Германович');
GO
INSERT INTO dbo.Units (UnitName) VALUES (N'шт.');
GO
INSERT INTO dbo.Categories (CategoryName) VALUES (N'Игровой набор'), (N'Конструктор'), (N'Детский музыкальный инструмент'), (N'Машинка');
GO
INSERT INTO dbo.Manufacturers (ManufacturerName) VALUES (N'ABSпластик'), (N'BambiniFelici'), (N'Junion');
GO
INSERT INTO dbo.Suppliers (SupplierName) VALUES (N'Pikeshop'), (N'Playbig'), (N'Knauf'), (N'CHILITOY'), (N'Vinylon');
GO
INSERT INTO dbo.Products (Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, DiscountPercent, StockQuantity, ProductDescription, ImagePath) VALUES
(N'PMEZMH', N'Детский игровой набор машинок Щенячий патруль / Dogs mini . 9 героев + 9 инерфионных машинок', 1, 1414, 1, 1, 1, 22, 50, N'Детский набор машинок с героями мультсериала «Щенячий патруль» подойдет как для мальчиков, так и для девочек. В детский набор входит 9 фигурок щенков спасателей.', N'Images/1.JPG'),
(N'BPV4MM', N'Конструктор Гарри Поттер Сова Букля 630 деталей совместим с lego harry potter, лего совместимый)', 1, 771, 2, 1, 2, 15, 26, N'Коллекционная модель Букля состоит из множества потрясающих элементов, а также специального механизма внутри. С его помощью можно плавно поднимать-опускать крылья птицы.', N'Images/2.JPG'),
(N'JVL42J', N'Музыкальные инструменты для детей, ксилофон, барабаны, развивающие игрушки, игрушки для детей', 1, 2750, 2, 2, 3, 15, 0, N'Откройте мир музыки для вашего ребенка с этой уникальной игрушкой! Это многофункциональное музыкальное чудо объединяет в себе всё, что нужно для творческого развития.', N'Images/3.JPG'),
(N'F895RB', N'Машинка игрушка диско шар светящаяся музыкальная', 1, 368, 3, 1, 4, 6, 7, N'Светящаяся музыкальная машина с диско шаром переливается разными цветами, играет ритмичные мелодии, объезжает препятствия и крутится, поэтому с ней точно не будет скучно.', N'Images/4.JPG'),
(N'3XBOTN', N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track, с машинкой и удобным хранением, HTK16', 1, 3426, 3, 2, 1, 10, 21, N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track - это уникальная игра, которая позволит вам испытать себя и своих друзей в скорости и ловкости. Этот набор состоит из металлической дорожки с циклоном, которая создает потрясающий эффект и добавляет дополнительную сложность в игру.', N'Images/5.JPG'),
(N'3L7RCZ', N'Игровой набор с деревянными машинками Стройплощадка Кран-Паркс, Junion', 1, 7400, 3, 3, 1, 15, 0, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'Images/6.JPG'),
(N'S72AM3', N'Синтезатор детский с микрофоном 61 клавиша', 1, 1749, 4, 3, 3, 10, 35, N'Откройте для ребенка дверь в мир музыки с детским синтезатором! Этот компактный инструмент с микрофоном станет верным другом для юных музыкантов, помогая им развивать творческий потенциал и получать удовольствие от игры.', N'Images/7.JPG'),
(N'2G3280', N'Деревянный игровой набор JUNION Стройплощадка "Кран-Паркс" с подъёмным, строительным краном и машинками, 18 предметов, подвижные элементы', 1, 1624, 5, 3, 1, 9, 20, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'Images/8.JPG'),
(N'MIO8YV', N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', 1, 305, 5, 2, 3, 9, 31, N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', N'Images/9.JPG'),
(N'UER2QD', N'Большой набор опытов и экспериментов для детей 14 в 1', 1, 2506, 5, 2, 1, 8, 27, N'Большой набор опытов и экспериментов для детей 14 в 1', N'Images/10.JPG');
GO
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES
(1, N'420151, г. Лесной, ул. Вишневая, 32'),
(2, N'125061, г. Лесной, ул. Подгорная, 8'),
(3, N'630370, г. Лесной, ул. Шоссейная, 24'),
(4, N'400562, г. Лесной, ул. Зеленая, 32'),
(5, N'614510, г. Лесной, ул. Маяковского, 47'),
(6, N'410542, г. Лесной, ул. Светлая, 46'),
(7, N'620839, г. Лесной, ул. Цветочная, 8'),
(8, N'443890, г. Лесной, ул. Коммунистическая, 1'),
(9, N'603379, г. Лесной, ул. Спортивная, 46'),
(10, N'603721, г. Лесной, ул. Гоголя, 41'),
(11, N'410172, г. Лесной, ул. Северная, 13'),
(12, N'614611, г. Лесной, ул. Молодежная, 50'),
(13, N'454311, г.Лесной, ул. Новая, 19'),
(14, N'660007, г.Лесной, ул. Октябрьская, 19'),
(15, N'603036, г. Лесной, ул. Садовая, 4'),
(16, N'394060, г.Лесной, ул. Фрунзе, 43'),
(17, N'410661, г. Лесной, ул. Школьная, 50'),
(18, N'625590, г. Лесной, ул. Коммунистическая, 20'),
(19, N'625683, г. Лесной, ул. 8 Марта'),
(20, N'450983, г.Лесной, ул. Комсомольская, 26'),
(21, N'394782, г. Лесной, ул. Чехова, 3'),
(22, N'603002, г. Лесной, ул. Дзержинского, 28'),
(23, N'450558, г. Лесной, ул. Набережная, 30'),
(24, N'344288, г. Лесной, ул. Чехова, 1'),
(25, N'614164, г.Лесной,  ул. Степная, 30'),
(26, N'394242, г. Лесной, ул. Коммунистическая, 43'),
(27, N'660540, г. Лесной, ул. Солнечная, 25'),
(28, N'125837, г. Лесной, ул. Шоссейная, 40'),
(29, N'125703, г. Лесной, ул. Партизанская, 49'),
(30, N'625283, г. Лесной, ул. Победы, 46'),
(31, N'614753, г. Лесной, ул. Полевая, 35'),
(32, N'426030, г. Лесной, ул. Маяковского, 44'),
(33, N'450375, г. Лесной ул. Клубная, 44'),
(34, N'625560, г. Лесной, ул. Некрасова, 12'),
(35, N'630201, г. Лесной, ул. Комсомольская, 17'),
(36, N'190949, г. Лесной, ул. Мичурина, 26');
GO
INSERT INTO dbo.OrderStatuses (StatusName) VALUES (N'Завершен'), (N'Новый');
GO
INSERT INTO dbo.Orders (SourceOrderNumber, OrderDate, OrderDateSource, DeliveryDate, PickupPointId, CustomerId, PickupCode, StatusId) VALUES
(1, '2025-02-27', NULL, '2025-04-20', 1, 1, N'901', 1),
(2, '2024-09-28', NULL, '2025-04-21', 11, 2, N'902', 1),
(3, '2025-03-21', NULL, '2025-04-22', 2, 3, N'903', 1),
(4, '2025-02-20', NULL, '2025-04-23', 11, 4, N'904', 1),
(5, '2025-03-17', NULL, '2025-04-24', 2, 1, N'905', 1),
(6, '2025-03-01', NULL, '2025-04-25', 15, 2, N'906', 1),
(7, NULL, N'30.02.2025', '2025-04-26', 3, 3, N'907', 1),
(8, '2025-03-31', NULL, '2025-04-27', 19, 4, N'908', 2),
(9, '2025-04-02', NULL, '2025-04-28', 5, 3, N'909', 2),
(10, '2025-04-03', NULL, '2025-04-29', 19, 4, N'910', 2);
GO
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) VALUES
(1, 1, 2),
(1, 2, 2),
(2, 3, 1),
(2, 4, 1),
(3, 5, 10),
(3, 6, 10),
(4, 7, 5),
(4, 8, 4),
(5, 9, 2),
(5, 10, 2),
(6, 1, 2),
(6, 2, 2),
(7, 3, 1),
(7, 4, 1),
(8, 5, 10),
(8, 6, 10),
(9, 7, 5),
(9, 8, 4),
(10, 9, 2),
(10, 10, 2);
GO
SELECT (SELECT COUNT(*) FROM dbo.Products) AS ProductCount, (SELECT COUNT(*) FROM dbo.Orders) AS OrderCount, (SELECT COUNT(*) FROM dbo.OrderItems) AS OrderItemCount, (SELECT COUNT(*) FROM dbo.PickupPoints) AS PickupPointCount;
GO
