IF DB_ID(N'UP02_Andreev_BuildingMaterialsDB') IS NULL CREATE DATABASE [UP02_Andreev_BuildingMaterialsDB];
GO
USE [UP02_Andreev_BuildingMaterialsDB];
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
    CategoryName NVARCHAR(160) NOT NULL UNIQUE
);
CREATE TABLE dbo.Manufacturers (
    ManufacturerId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ManufacturerName NVARCHAR(160) NOT NULL UNIQUE
);
CREATE TABLE dbo.Suppliers (
    SupplierId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    SupplierName NVARCHAR(160) NOT NULL UNIQUE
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
    ProductId INT NULL,
    SourceArticle NVARCHAR(30) NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES dbo.Orders(OrderId),
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId),
    CONSTRAINT UQ_OrderItems_Order_Article UNIQUE (OrderId, SourceArticle)
);
GO
INSERT INTO dbo.Roles (RoleId, RoleName) VALUES
(1, N'Администратор'),
(2, N'Менеджер'),
(3, N'Авторизированный клиент');
GO
INSERT INTO dbo.Users (RoleId, FullName, Login, Password) VALUES
(1, N'Ворсин Петр Евгеньевич', N'94d5ous@gmail.com', N'uzWC67'),
(1, N'Старикова Елена Павловна', N'uth4iz@mail.com', N'2L6KZG'),
(1, N'Одинцов Серафим Артёмович', N'yzls62@outlook.com', N'JlFRCZ'),
(2, N'Степанов Михаил Артёмович', N'1diph5e@tutanota.com', N'8ntwUp'),
(2, N'Ворсин Петр Евгеньевич', N'tjde7c@yahoo.com', N'YOyhfR'),
(2, N'Старикова Елена Павловна', N'wpmrc3do@tutanota.com', N'RSbvHv'),
(3, N'Михайлюк Анна Вячеславовна', N'5d4zbu@tutanota.com', N'rwVDh9'),
(3, N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos'),
(3, N'Никифорова Весения Николаевна', N'1qz4kw@mail.com', N'gynQMT'),
(3, N'Сазонов Руслан Германович', N'4np6se@mail.com', N'AtnDjr');
GO
INSERT INTO dbo.Customers (FullName) VALUES
(N'Михайлюк Анна Вячеславовна'),
(N'Никифорова Весения Николаевна'),
(N'Сазонов Руслан Германович'),
(N'Ситдикова Елена Анатольевна');
GO
INSERT INTO dbo.Units (UnitName) VALUES
(N'шт.');
GO
INSERT INTO dbo.Categories (CategoryName) VALUES
(N'Защита лица, глаз, головы'),
(N'Общестроительные материалы'),
(N'Ручной инструмент'),
(N'Стеновые и фасадные материалы'),
(N'Сухие строительные смеси и гидроизоляция');
GO
INSERT INTO dbo.Manufacturers (ManufacturerName) VALUES
(N'Armero'),
(N'Delta'),
(N'Hesler'),
(N'Husqvarna'),
(N'KILIMGRIN'),
(N'Knauf'),
(N'MixMaster'),
(N'RUIZ'),
(N'Vinylon'),
(N'Weber'),
(N'Wenzo Roma'),
(N'ВОЛМА'),
(N'Изостронг'),
(N'Исток'),
(N'ЛСР'),
(N'М500'),
(N'Павловский завод');
GO
INSERT INTO dbo.Suppliers (SupplierName) VALUES
(N'Armero'),
(N'Delta'),
(N'Hesler'),
(N'Husqvarna'),
(N'KILIMGRIN'),
(N'Knauf'),
(N'MixMaster'),
(N'RUIZ'),
(N'Vinylon'),
(N'Weber'),
(N'Wenzo Roma'),
(N'ВОЛМА'),
(N'Изостронг'),
(N'Исток'),
(N'ЛСР'),
(N'М500'),
(N'Павловский завод');
GO
INSERT INTO dbo.OrderStatuses (StatusName) VALUES
(N'Завершен'),
(N'Новый');
GO
INSERT INTO dbo.Products (Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, DiscountPercent, StockQuantity, ProductDescription, ImagePath) VALUES
(N'PMEZMH', N'Цемент', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 440, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'М500'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'М500'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Общестроительные материалы'), 8, 34, N'Цемент Евроцемент М500 Д0 ЦЕМ I 42,5 50 кг', N'Images/PMEZMH.jpg'),
(N'BPV4MM', N'Пленка техническая', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 8, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Изостронг'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Изостронг'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Общестроительные материалы'), 8, 2, N'Пленка техническая полиэтиленовая Изостронг 60 мк 3 м рукав 1,5 м, пог.м', N'Images/BPV4MM.jpg'),
(N'JVL42J', N'Пленка техническая', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 13, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Изостронг'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Изостронг'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Общестроительные материалы'), 4, 34, N'Пленка техническая полиэтиленовая Изостронг 100 мк 3 м рукав 1,5 м, пог.м', N'Images/JVL42J.jpg'),
(N'F895RB', N'Песок строительный', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 102, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Knauf'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Knauf'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Общестроительные материалы'), 6, 7, N'Песок строительный 50 кг', N'Images/F895RB.jpg'),
(N'3XBOTN', N'Керамзит фракция', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 110, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'MixMaster'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'MixMaster'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Общестроительные материалы'), 5, 21, N'Керамзит фракция 10-20 мм 0,05 куб.м', N'Images/3XBOTN.jpg'),
(N'3L7RCZ', N'Газобетон', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 7400, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ЛСР'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'ЛСР'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Стеновые и фасадные материалы'), 2, 20, N'Газобетон ЛСР 100х250х625 мм D400', N'Images/3L7RCZ.jpg'),
(N'S72AM3', N'Пазогребневая плита', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 500, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ВОЛМА'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'ВОЛМА'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Стеновые и фасадные материалы'), 5, 35, N'Пазогребневая плита ВОЛМА Гидро 667х500х80 мм полнотелая', N'Images/S72AM3.jpg'),
(N'2G3280', N'Угол наружный', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 795, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Vinylon'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Vinylon'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Стеновые и фасадные материалы'), 9, 20, N'Угол наружный Vinylon 3050 мм серо-голубой', N'Images/2G3280.jpg'),
(N'MIO8YV', N'Кирпич', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 30, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ВОЛМА'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'ВОЛМА'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Стеновые и фасадные материалы'), 9, 31, N'Кирпич рядовой Боровичи полнотелый М150 250х120х65 мм 1NF', N'Images/MIO8YV.jpg'),
(N'UER2QD', N'Скоба для пазогребневой плиты', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 25, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Knauf'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Knauf'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Стеновые и фасадные материалы'), 8, 27, N'Скоба для пазогребневой плиты Knauf С1 120х100 мм', N'Images/UER2QD.jpg'),
(N'ZR70B4', N'Кирпич', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 16, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Павловский завод'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Павловский завод'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Стеновые и фасадные материалы'), 3, 0, N'Кирпич рядовой силикатный Павловский завод полнотелый М200 250х120х65 мм 1NF', NULL),
(N'LPDDM4', N'Штукатурка гипсовая', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 500, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Knauf'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Knauf'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Сухие строительные смеси и гидроизоляция'), 6, 38, N'Штукатурка гипсовая Knauf Ротбанд 30 кг', NULL),
(N'LQ48MW', N'Штукатурка гипсовая', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 462, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Weber'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Weber'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Сухие строительные смеси и гидроизоляция'), 6, 33, N'Штукатурка гипсовая Knauf МП-75 машинная 30 кг', NULL),
(N'O43COU', N'Шпаклевка', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 750, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ВОЛМА'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'ВОЛМА'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Сухие строительные смеси и гидроизоляция'), 1, 16, N'Шпаклевка полимерная Weber.vetonit LR + для сухих помещений белая 20 кг', NULL),
(N'M26EXW', N'Клей для плитки, керамогранита и камня', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 340, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Knauf'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Knauf'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Сухие строительные смеси и гидроизоляция'), 8, 0, N'Клей для плитки, керамогранита и камня Крепс Усиленный серый (класс С1) 25 кг', NULL),
(N'K0YACK', N'Смесь цементно-песчаная', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 160, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'MixMaster'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'MixMaster'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Сухие строительные смеси и гидроизоляция'), 8, 19, N'Смесь цементно-песчаная (ЦПС) 300 по ТУ MixMaster Универсал 25 кг', NULL),
(N'ASPXSG', N'Ровнитель', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 711, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Weber'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Weber'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Сухие строительные смеси и гидроизоляция'), 10, 20, N'Ровнитель (наливной пол) финишный Weber.vetonit 4100 самовыравнивающийся высокопрочный 20 кг', NULL),
(N'ZKQ5FF', N'Лезвие для ножа', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 65, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Hesler'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Hesler'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Ручной инструмент'), 6, 6, N'Лезвие для ножа Hesler 18 мм прямое (10 шт.)', NULL),
(N'4WZEOT', N'Лезвие для ножа', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 110, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Armero'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Armero'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Ручной инструмент'), 6, 17, N'Лезвие для ножа Armero 18 мм прямое (10 шт.)', NULL),
(N'4JR1HN', N'Шпатель', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 26, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Hesler'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Hesler'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Ручной инструмент'), 6, 7, N'Шпатель малярный 100 мм с пластиковой ручкой', NULL),
(N'Z3XFSP', N'Нож строительный', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 63, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Hesler'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Hesler'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Ручной инструмент'), 8, 5, N'Нож строительный Hesler 18 мм с ломающимся лезвием пластиковый корпус', NULL),
(N'I6MH89', N'Валик', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 326, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Wenzo Roma'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Wenzo Roma'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Ручной инструмент'), 12, 3, N'Валик Wenzo Roma полиакрил 250 мм ворс 18 мм для красок грунтов и антисептиков на водной основе с рукояткой', NULL),
(N'83M5ME', N'Кисть', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 122, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Armero'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Armero'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Ручной инструмент'), 9, 26, N'Кисть плоская смешанная щетина 100х12 мм для красок и антисептиков на водной основе', NULL),
(N'61PGH3', N'Очки защитные', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 184, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'KILIMGRIN'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'KILIMGRIN'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Защита лица, глаз, головы'), 6, 25, N'Очки защитные Delta Plus KILIMANDJARO (KILIMGRIN) открытые с прозрачными линзами', NULL),
(N'GN6ICZ', N'Каска защитная', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 154, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Исток'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Исток'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Защита лица, глаз, головы'), 15, 8, N'Каска защитная Исток (КАС001О) оранжевая', NULL),
(N'Z3LO0U', N'Очки защитные', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 228, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'RUIZ'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'RUIZ'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Защита лица, глаз, головы'), 9, 11, N'Очки защитные Delta Plus RUIZ (RUIZ1VI) закрытые с прозрачными линзами', NULL),
(N'QHNOKR', N'Маска защитная', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 251, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Исток'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Исток'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Защита лица, глаз, головы'), 2, 22, N'Маска защитная Исток (ЩИТ001) ударопрочная и термостойкая', NULL),
(N'EQ6RKO', N'Подшлемник', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 36, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Husqvarna'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Husqvarna'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Защита лица, глаз, головы'), 17, 22, N'Подшлемник для каски одноразовый', NULL),
(N'81F1WG', N'Каска защитная', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 1500, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Delta'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Delta'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Защита лица, глаз, головы'), 2, 13, N'Каска защитная Delta Plus BASEBALL DIAMOND V UP (DIAM5UPBCFLBS) белая', NULL),
(N'0YGHZ7', N'Очки защитные', (SELECT UnitId FROM dbo.Units WHERE UnitName=N'шт.'), 700, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Husqvarna'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Husqvarna'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Защита лица, глаз, головы'), 9, 36, N'Очки защитные Husqvarna Clear (5449638-01) открытые с прозрачными линзами', NULL);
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
(25, N'614164, г.Лесной,  ул. Степная, 30'),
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
INSERT INTO dbo.Orders (SourceOrderNumber, OrderDate, OrderDateSource, DeliveryDate, PickupPointId, CustomerId, PickupCode, StatusId) VALUES
(1, N'2025-02-27', NULL, N'2025-04-20', 1, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Михайлюк Анна Вячеславовна'), N'901', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Завершен')),
(2, N'2024-09-28', NULL, N'2025-04-21', 11, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Ситдикова Елена Анатольевна'), N'902', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Завершен')),
(3, N'2025-03-21', NULL, N'2025-04-22', 2, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Никифорова Весения Николаевна'), N'903', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Завершен')),
(4, N'2025-02-20', NULL, N'2025-04-23', 11, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Сазонов Руслан Германович'), N'904', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Завершен')),
(5, N'2025-03-17', NULL, N'2025-04-24', 2, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Михайлюк Анна Вячеславовна'), N'905', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Завершен')),
(6, N'2025-03-01', NULL, N'2025-04-25', 15, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Ситдикова Елена Анатольевна'), N'906', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Завершен')),
(7, NULL, N'30.02.2025', N'2025-04-26', 3, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Никифорова Весения Николаевна'), N'907', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Завершен')),
(8, N'2025-03-31', NULL, N'2025-04-27', 19, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Сазонов Руслан Германович'), N'908', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Новый')),
(9, N'2025-04-02', NULL, N'2025-04-28', 5, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Никифорова Весения Николаевна'), N'909', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Новый')),
(10, N'2025-04-03', NULL, N'2025-04-29', 19, (SELECT CustomerId FROM dbo.Customers WHERE FullName=N'Сазонов Руслан Германович'), N'910', (SELECT StatusId FROM dbo.OrderStatuses WHERE StatusName=N'Новый'));
GO
INSERT INTO dbo.OrderItems (OrderId, ProductId, SourceArticle, Quantity) VALUES
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=1), (SELECT ProductId FROM dbo.Products WHERE Article=N'PMEZMH'), N'PMEZMH', 2),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=1), (SELECT ProductId FROM dbo.Products WHERE Article=N'BPV4MM'), N'BPV4MM', 2),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=2), (SELECT ProductId FROM dbo.Products WHERE Article=N'JVL42J'), N'JVL42J', 1),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=2), (SELECT ProductId FROM dbo.Products WHERE Article=N'F895RB'), N'F895RB', 1),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=3), (SELECT ProductId FROM dbo.Products WHERE Article=N'3XBOTN'), N'3XBOTN', 10),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=3), (SELECT ProductId FROM dbo.Products WHERE Article=N'3L7RCZ'), N'3L7RCZ', 10),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=4), (SELECT ProductId FROM dbo.Products WHERE Article=N'S72AM3'), N'S72AM3', 5),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=4), (SELECT ProductId FROM dbo.Products WHERE Article=N'2G3280'), N'2G3280', 4),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=5), (SELECT ProductId FROM dbo.Products WHERE Article=N'MIO8YV'), N'MIO8YV', 2),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=5), (SELECT ProductId FROM dbo.Products WHERE Article=N'UER2QD'), N'UER2QD', 2),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=6), (SELECT ProductId FROM dbo.Products WHERE Article=N'ZR70B4'), N'ZR70B4', 1),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=6), (SELECT ProductId FROM dbo.Products WHERE Article=N'LPDDM4'), N'LPDDM4', 1),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=7), (SELECT ProductId FROM dbo.Products WHERE Article=N'LQ48MW'), N'LQ48MW', 10),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=7), (SELECT ProductId FROM dbo.Products WHERE Article=N'O43COU8'), N'O43COU8', 10),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=8), (SELECT ProductId FROM dbo.Products WHERE Article=N'M26EXW'), N'M26EXW', 5),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=8), (SELECT ProductId FROM dbo.Products WHERE Article=N'K0YACK'), N'K0YACK', 4),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=9), (SELECT ProductId FROM dbo.Products WHERE Article=N'ASPXSG'), N'ASPXSG', 5),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=9), (SELECT ProductId FROM dbo.Products WHERE Article=N'ZKQ5FF'), N'ZKQ5FF', 1),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=10), (SELECT ProductId FROM dbo.Products WHERE Article=N'4WZEOT'), N'4WZEOT', 5),
((SELECT OrderId FROM dbo.Orders WHERE SourceOrderNumber=10), (SELECT ProductId FROM dbo.Products WHERE Article=N'4JR1HN'), N'4JR1HN', 5);
GO
SELECT (SELECT COUNT(*) FROM dbo.Products) AS ProductCount, (SELECT COUNT(*) FROM dbo.Orders) AS OrderCount, (SELECT COUNT(*) FROM dbo.OrderItems) AS OrderItemCount, (SELECT COUNT(*) FROM dbo.PickupPoints) AS PickupPointCount;
GO
