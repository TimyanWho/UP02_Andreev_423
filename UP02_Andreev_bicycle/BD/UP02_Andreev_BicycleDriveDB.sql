IF DB_ID(N'UP02_Andreev_BicycleDriveDB]') IS NULL
BEGIN
    CREATE DATABASE [UP02_Andreev_BicycleDriveDB];
END;
GO

USE [UP02_Andreev_BicycleDriveDB];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles
    (
        RoleId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Roles PRIMARY KEY,
        RoleName NVARCHAR(100) NOT NULL CONSTRAINT UQ_Roles_RoleName UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users
    (
        UserId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
        RoleId INT NOT NULL,
        FullName NVARCHAR(200) NOT NULL,
        Login NVARCHAR(150) NOT NULL,
        [Password] NVARCHAR(150) NOT NULL,
        CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles(RoleId),
        CONSTRAINT UQ_Users_Login UNIQUE (Login)
    );
END;

IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customers
    (
        CustomerId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customers PRIMARY KEY,
        FullName NVARCHAR(200) NOT NULL CONSTRAINT UQ_Customers_FullName UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Units', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Units
    (
        UnitId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Units PRIMARY KEY,
        UnitName NVARCHAR(50) NOT NULL CONSTRAINT UQ_Units_UnitName UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Categories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Categories
    (
        CategoryId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
        CategoryName NVARCHAR(200) NOT NULL CONSTRAINT UQ_Categories_CategoryName UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Suppliers
    (
        SupplierId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Suppliers PRIMARY KEY,
        SupplierName NVARCHAR(150) NOT NULL CONSTRAINT UQ_Suppliers_SupplierName UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Manufacturers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Manufacturers
    (
        ManufacturerId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Manufacturers PRIMARY KEY,
        ManufacturerName NVARCHAR(150) NOT NULL CONSTRAINT UQ_Manufacturers_ManufacturerName UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Products', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Products
    (
        ProductId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Products PRIMARY KEY,
        Article NVARCHAR(50) NOT NULL,
        ProductName NVARCHAR(500) NOT NULL,
        UnitId INT NOT NULL,
        Price DECIMAL(12,2) NOT NULL,
        SupplierId INT NOT NULL,
        ManufacturerId INT NOT NULL,
        CategoryId INT NOT NULL,
        DiscountPercent DECIMAL(5,2) NOT NULL CONSTRAINT DF_Products_DiscountPercent DEFAULT (0),
        StockQuantity INT NOT NULL CONSTRAINT DF_Products_StockQuantity DEFAULT (0),
        ProductDescription NVARCHAR(MAX) NULL,
        ImagePath NVARCHAR(260) NULL,
        CONSTRAINT UQ_Products_Article UNIQUE (Article),
        CONSTRAINT CK_Products_Price CHECK (Price >= 0),
        CONSTRAINT CK_Products_Discount CHECK (DiscountPercent >= 0 AND DiscountPercent <= 100),
        CONSTRAINT CK_Products_Stock CHECK (StockQuantity >= 0),
        CONSTRAINT FK_Products_Units FOREIGN KEY (UnitId) REFERENCES dbo.Units(UnitId),
        CONSTRAINT FK_Products_Suppliers FOREIGN KEY (SupplierId) REFERENCES dbo.Suppliers(SupplierId),
        CONSTRAINT FK_Products_Manufacturers FOREIGN KEY (ManufacturerId) REFERENCES dbo.Manufacturers(ManufacturerId),
        CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(CategoryId)
    );
END;

IF OBJECT_ID(N'dbo.PickupPoints', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PickupPoints
    (
        PickupPointId INT NOT NULL CONSTRAINT PK_PickupPoints PRIMARY KEY,
        Address NVARCHAR(300) NOT NULL CONSTRAINT UQ_PickupPoints_Address UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.OrderStatuses', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrderStatuses
    (
        StatusId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderStatuses PRIMARY KEY,
        StatusName NVARCHAR(100) NOT NULL CONSTRAINT UQ_OrderStatuses_StatusName UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Orders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders
    (
        OrderId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Orders PRIMARY KEY,
        SourceOrderNumber INT NOT NULL,
        OrderDate DATE NULL,
        OrderDateSource NVARCHAR(50) NULL,
        DeliveryDate DATE NULL,
        PickupPointId INT NOT NULL,
        CustomerId INT NOT NULL,
        PickupCode NVARCHAR(50) NOT NULL,
        StatusId INT NOT NULL,
        CONSTRAINT UQ_Orders_SourceOrderNumber UNIQUE (SourceOrderNumber),
        CONSTRAINT FK_Orders_PickupPoints FOREIGN KEY (PickupPointId) REFERENCES dbo.PickupPoints(PickupPointId),
        CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId) REFERENCES dbo.Customers(CustomerId),
        CONSTRAINT FK_Orders_OrderStatuses FOREIGN KEY (StatusId) REFERENCES dbo.OrderStatuses(StatusId)
    );
END;

IF COL_LENGTH(N'dbo.Orders', N'OrderDateSource') IS NULL
BEGIN
    ALTER TABLE dbo.Orders ADD OrderDateSource NVARCHAR(50) NULL;
END;

ALTER TABLE dbo.Orders ALTER COLUMN OrderDate DATE NULL;

IF OBJECT_ID(N'dbo.OrderItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrderItems
    (
        OrderItemId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderItems PRIMARY KEY,
        OrderId INT NOT NULL,
        ProductId INT NOT NULL,
        Quantity INT NOT NULL,
        CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
        CONSTRAINT UQ_OrderItems_Order_Product UNIQUE (OrderId, ProductId),
        CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES dbo.Orders(OrderId),
        CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId)
    );
END;
GO

CREATE TABLE #ImportProducts
(
    [Артикул] NVARCHAR(50) NULL,
    [Наименование товара] NVARCHAR(500) NULL,
    [Единица измерения] NVARCHAR(50) NULL,
    [Цена] NVARCHAR(50) NULL,
    [Поставщик] NVARCHAR(150) NULL,
    [Производитель] NVARCHAR(150) NULL,
    [Категория товара] NVARCHAR(200) NULL,
    [Действующая скидка] NVARCHAR(50) NULL,
    [Кол-во на складе] NVARCHAR(50) NULL,
    [Описание товара] NVARCHAR(MAX) NULL,
    [Фото] NVARCHAR(260) NULL
);

CREATE TABLE #ImportUsers
(
    [Роль сотрудника] NVARCHAR(100) NULL,
    [ФИО] NVARCHAR(200) NULL,
    [Логин] NVARCHAR(150) NULL,
    [Пароль] NVARCHAR(150) NULL
);

CREATE TABLE #ImportOrders
(
    [Номер заказа] NVARCHAR(30) NULL,
    [Артикул заказа] NVARCHAR(500) NULL,
    [Дата заказа] NVARCHAR(50) NULL,
    [Дата доставки] NVARCHAR(50) NULL,
    [Адрес пункта выдачи] NVARCHAR(30) NULL,
    [ФИО авторизированного клиента] NVARCHAR(200) NULL,
    [Код для получения] NVARCHAR(50) NULL,
    [Статус заказа] NVARCHAR(100) NULL
);

CREATE TABLE #ImportPickupPoints
(
    ImportRowId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Адрес пункта выдачи] NVARCHAR(300) NULL
);
GO

INSERT INTO #ImportProducts ([Артикул], [Наименование товара], [Единица измерения], [Цена], [Поставщик], [Производитель], [Категория товара], [Действующая скидка], [Кол-во на складе], [Описание товара], [Фото])
VALUES
    (N'А112Т4', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 17" Черный (162-172 см)', N'шт.', N'19775', N'ВелоСтрана', N'Slash', N'Велосипед взрослый горный', N'30', N'15', N'Горный велосипед Slash Stream 27.5 (2025) – легкий и надежный компаньон для поездок по пересеченной местности. Мощные шатуны интенсивно передают усилия мышц на вал каретки. ', N'1.jpg'),
    (N'G843H5', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 19" Синий (172-182 см)', N'шт.', N'19791', N'ВелоСтрана', N'Slash', N'Велосипед взрослый горный', N'30', N'9', N'В комплектацию включены дисковые механические тормоза RPT DSC-310. Особый упор разработчики рамы данной модели сделали на увеличение прочности мест наибольшей нагрузки. ', N'2.jpg'),
    (N'D325D4', N'Велосипед городской подростковый серый', N'шт.', N'9919', N'ЯндексМаркет', N'Shimano', N'Велосипед городской подростковый', N'5', N'12', N'Городской подростковый велосипед - идеальный выбор для активного образа жизни!' + NCHAR(10) + N'Откройте для себя комфорт и свободу передвижения с нашим стильным городским велосипедом. ', N'3.jpg'),
    (N'S432T5', N'Велосипед Skill Bike 3051, городской, 21 скорость, сталь, 29" колеса, черно-красный', N'шт.', N'16442', N'Скилс', N'Skill bike', N'Велосипед городской взрослый', N'15', N'15', N'SKILL BIKE модель 3051 - горный велосипед на спицах, обеспечивающий уверенную и комфортную езду как по городским улицам, так и по горной местности.', N'4.jpg'),
    (N'F325D4', N'Велосипед Skillbike 3052, горный, складной, рама 17 дюймов, колеса 26 дюймов, 21 скорость', N'шт.', N'17985', N'Скилс', N'Skill bike', N'Велосипед взрослый горный', N'18', N'50', N'SKILL BIKE модель 3052 - велосипед складной, предназначен для тех, кто ценит комфорт, стиль и максимальную мобильность. Горный велосипед легко помещается в багажник и идеально подходит для активных поездок в городской суете.', N'5.jpg'),
    (N'G432G6', N'Велосипед Skill Bike 3053, горный, двухподвесный, рама 17 дюймов, колеса 26 дюймов, 21 скорость', N'шт.', N'17621', N'Скилс', N'Skill bike', N'Велосипед взрослый горный', N'20', N'0', N'SKILL BIKE модель 3053 - горный велосипед на литых дисках, имеет амортизаторы как на переднем, так и на заднем колесе.', N'6.jpg'),
    (N'H542F5', N'Велосипед MILANO M300, горный, для взрослых, 26", 7 скоростей', N'шт.', N'13509', N'ПерспективаГрупп', N'NEXT', N'Велосипед взрослый горный', N'4', N'5', N'Горный велосипед MILANO M300 с диаметром колес 26 дюйма подойдет для подростков и взрослых, без усилий позволит преодолевать любые непроходимые каменистые поверхности и зоны бездорожья.', N'7.jpg'),
    (N'C346F5', N'Горный велосипед скоростной, колёса 24", рама - 14", черно-красный', N'шт.', N'15212', N'ПерспективаГрупп', N'' + NCHAR(10) + N'Aero', N'Велосипед детский горный', N'5', N'4', N'Горный велосипед – это надежный и стильный выбор для любителей активного отдыха. Удобное седло из искусственной кожи и наличие подножки добавляют удобства во время поездок.', N'8.jpg'),
    (N'F256G6', N'26" Велосипед Fizard, 15" алюминий, дисковые тормоза, 21 скорость, серый', N'шт.', N'15126', N'ПерспективаГрупп', N'Fizard', N'Велосипед детский горный', N'25', N'3', N'Горный велосипед Fizard — надёжный универсальный маунтинбайк для города и бездорожья.', N'9.jpg'),
    (N'J532V5', N'Велосипед двухколесный детский 14 дюймов, со светящимися колесами, черный', N'шт.', N'6417', N'kari', N'kari', N'Велосипед детский городской', N'8', N'6', N'' + NCHAR(10) + N'Велосипед двухколесный детский 14 дюймов от Kari - это надежный и безопасный транспорт для вашего ребенка.', NULL);
GO

INSERT INTO #ImportUsers ([Роль сотрудника], [ФИО], [Логин], [Пароль])
VALUES
    (N'Администратор', N'Никифорова Весения Николаевна', N'94d5ous@gmail.com', N'uzWC67'),
    (N'Администратор', N'Сазонов Руслан Германович', N'uth4iz@mail.com', N'2L6KZG'),
    (N'Администратор', N'Одинцов Серафим Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9'),
    (N'Менеджер', N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos'),
    (N'Менеджер', N'Ворсин Петр Евгеньевич', N'1qz4kw@mail.com', N'gynQMT'),
    (N'Менеджер', N'Старикова Елена Павловна', N'4np6se@mail.com', N'AtnDjr'),
    (N'Авторизированный клиент', N'Никифорова Анна Семеновна', N'yzls62@outlook.com', N'JlFRCZ'),
    (N'Авторизированный клиент', N'Стелина Евгения Петровна', N'1diph5e@tutanota.com', N'8ntwUp'),
    (N'Авторизированный клиент', N'Михайлюк Анна Вячеславовна', N'tjde7c@yahoo.com', N'YOyhfR'),
    (N'Авторизированный клиент', N'Степанов Михаил Артёмович', N'wpmrc3do@tutanota.com', N'RSbvHv');
GO

INSERT INTO #ImportOrders ([Номер заказа], [Артикул заказа], [Дата заказа], [Дата доставки], [Адрес пункта выдачи], [ФИО авторизированного клиента], [Код для получения], [Статус заказа])
VALUES
    (N'1', N'А112Т4, 2, G843H5, 2', N'2023-02-27', N'2023-04-20', N'1', N'Степанов Михаил Артёмович', N'901', N'Новый '),
    (N'2', N'G843H5, 1, А112Т4, 1', N'2022-09-28', N'2023-04-21', N'11', N'Никифорова Весения Николаевна', N'902', N'Новый '),
    (N'3', N'D325D4, 10, S432T5, 10', N'2023-03-21', N'2023-04-22', N'2', N'Сазонов Руслан Германович', N'903', N'Новый '),
    (N'4', N'F325D4, 5, D325D4, 4', N'2023-02-20', N'2023-04-23', N'11', N'Одинцов Серафим Артёмович', N'904', N'Завершен'),
    (N'5', N'G432G6, 20, H542F5, 20', N'2023-03-17', N'2023-04-24', N'2', N'Степанов Михаил Артёмович', N'905', N'Завершен'),
    (N'6', N'А112Т4, 2, G843H5, 2', N'2023-03-01', N'2023-04-25', N'15', N'Никифорова Весения Николаевна', N'906', N'Завершен'),
    (N'7', N'C346F5, 3, F256G6, 3', N'30.02.2023', N'2023-04-26', N'3', N'Сазонов Руслан Германович', N'907', N'Завершен'),
    (N'8', N'F325D4, 1, G432G6, 1', N'2023-03-31', N'2023-04-27', N'19', N'Одинцов Серафим Артёмович', N'908', N'Новый '),
    (N'9', N'J532V5, 5, F256G6, 1', N'2023-04-02', N'2023-04-28', N'5', N'Степанов Михаил Артёмович', N'909', N'Новый '),
    (N'10', N'F256G6, 5, J532V5, 5', N'2023-04-03', N'2023-04-29', N'19', N'Степанов Михаил Артёмович', N'910', N'Новый ');
GO

INSERT INTO #ImportPickupPoints ([Адрес пункта выдачи])
VALUES
    (N'420151, г. Лесной, ул. Вишневая, 32'),
    (N'125061, г. Лесной, ул. Подгорная, 8'),
    (N'630370, г. Лесной, ул. Шоссейная, 24'),
    (N'400562, г. Лесной, ул. Зеленая, 32'),
    (N'614510, г. Лесной, ул. Маяковского, 47'),
    (N'410542, г. Лесной, ул. Светлая, 46'),
    (N'620839, г. Лесной, ул. Цветочная, 8'),
    (N'443890, г. Лесной, ул. Коммунистическая, 1'),
    (N'603379, г. Лесной, ул. Спортивная, 46'),
    (N'603721, г. Лесной, ул. Гоголя, 41'),
    (N'410172, г. Лесной, ул. Северная, 13'),
    (N'614611, г. Лесной, ул. Молодежная, 50'),
    (N'454311, г.Лесной, ул. Новая, 19'),
    (N'660007, г.Лесной, ул. Октябрьская, 19'),
    (N'603036, г. Лесной, ул. Садовая, 4'),
    (N'394060, г.Лесной, ул. Фрунзе, 43'),
    (N'410661, г. Лесной, ул. Школьная, 50'),
    (N'625590, г. Лесной, ул. Коммунистическая, 20'),
    (N'625683, г. Лесной, ул. 8 Марта'),
    (N'450983, г.Лесной, ул. Комсомольская, 26'),
    (N'394782, г. Лесной, ул. Чехова, 3'),
    (N'603002, г. Лесной, ул. Дзержинского, 28'),
    (N'450558, г. Лесной, ул. Набережная, 30'),
    (N'344288, г. Лесной, ул. Чехова, 1'),
    (N'614164, г.Лесной,  ул. Степная, 30'),
    (N'394242, г. Лесной, ул. Коммунистическая, 43'),
    (N'660540, г. Лесной, ул. Солнечная, 25'),
    (N'125837, г. Лесной, ул. Шоссейная, 40'),
    (N'125703, г. Лесной, ул. Партизанская, 49'),
    (N'625283, г. Лесной, ул. Победы, 46'),
    (N'614753, г. Лесной, ул. Полевая, 35'),
    (N'426030, г. Лесной, ул. Маяковского, 44'),
    (N'450375, г. Лесной ул. Клубная, 44'),
    (N'625560, г. Лесной, ул. Некрасова, 12'),
    (N'630201, г. Лесной, ул. Комсомольская, 17'),
    (N'190949, г. Лесной, ул. Мичурина, 26');
GO

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Roles (RoleName)
    SELECT DISTINCT source.[Роль сотрудника]
    FROM #ImportUsers AS source
    WHERE source.[Роль сотрудника] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Roles AS target
          WHERE target.RoleName = source.[Роль сотрудника]
      );

    INSERT INTO dbo.Users (RoleId, FullName, Login, [Password])
    SELECT roles.RoleId, source.[ФИО], source.[Логин], source.[Пароль]
    FROM #ImportUsers AS source
    INNER JOIN dbo.Roles AS roles ON roles.RoleName = source.[Роль сотрудника]
    WHERE source.[Логин] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Users AS target
          WHERE target.Login = source.[Логин]
      );

    INSERT INTO dbo.Units (UnitName)
    SELECT DISTINCT LTRIM(RTRIM(source.[Единица измерения]))
    FROM #ImportProducts AS source
    WHERE source.[Единица измерения] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Units AS target
          WHERE target.UnitName = LTRIM(RTRIM(source.[Единица измерения]))
      );

    INSERT INTO dbo.Categories (CategoryName)
    SELECT DISTINCT LTRIM(RTRIM(source.[Категория товара]))
    FROM #ImportProducts AS source
    WHERE source.[Категория товара] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Categories AS target
          WHERE target.CategoryName = LTRIM(RTRIM(source.[Категория товара]))
      );

    INSERT INTO dbo.Suppliers (SupplierName)
    SELECT DISTINCT LTRIM(RTRIM(source.[Поставщик]))
    FROM #ImportProducts AS source
    WHERE source.[Поставщик] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Suppliers AS target
          WHERE target.SupplierName = LTRIM(RTRIM(source.[Поставщик]))
      );

    INSERT INTO dbo.Manufacturers (ManufacturerName)
    SELECT DISTINCT LTRIM(RTRIM(source.[Производитель]))
    FROM #ImportProducts AS source
    WHERE source.[Производитель] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Manufacturers AS target
          WHERE target.ManufacturerName = LTRIM(RTRIM(source.[Производитель]))
      );

    INSERT INTO dbo.Products
    (
        Article, ProductName, UnitId, Price, SupplierId,
        ManufacturerId, CategoryId, DiscountPercent,
        StockQuantity, ProductDescription, ImagePath
    )
    SELECT
        source.[Артикул],
        source.[Наименование товара],
        units.UnitId,
        TRY_CONVERT(DECIMAL(12,2), REPLACE(source.[Цена], N',', N'.')),
        suppliers.SupplierId,
        manufacturers.ManufacturerId,
        categories.CategoryId,
        TRY_CONVERT(DECIMAL(5,2), REPLACE(source.[Действующая скидка], N',', N'.')),
        TRY_CONVERT(INT, source.[Кол-во на складе]),
        source.[Описание товара],
        source.[Фото]
    FROM #ImportProducts AS source
    INNER JOIN dbo.Units AS units ON units.UnitName = LTRIM(RTRIM(source.[Единица измерения]))
    INNER JOIN dbo.Suppliers AS suppliers ON suppliers.SupplierName = LTRIM(RTRIM(source.[Поставщик]))
    INNER JOIN dbo.Manufacturers AS manufacturers ON manufacturers.ManufacturerName = LTRIM(RTRIM(source.[Производитель]))
    INNER JOIN dbo.Categories AS categories ON categories.CategoryName = LTRIM(RTRIM(source.[Категория товара]))
    WHERE source.[Артикул] IS NOT NULL
      AND TRY_CONVERT(DECIMAL(12,2), REPLACE(source.[Цена], N',', N'.')) IS NOT NULL
      AND TRY_CONVERT(DECIMAL(5,2), REPLACE(source.[Действующая скидка], N',', N'.')) IS NOT NULL
      AND TRY_CONVERT(INT, source.[Кол-во на складе]) IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Products AS target
          WHERE target.Article = source.[Артикул]
      );

    UPDATE target
    SET target.ProductDescription = source.[Описание товара],
        target.ImagePath = source.[Фото]
    FROM dbo.Products AS target
    INNER JOIN #ImportProducts AS source ON source.[Артикул] = target.Article;

    INSERT INTO dbo.PickupPoints (PickupPointId, Address)
    SELECT source.ImportRowId, source.[Адрес пункта выдачи]
    FROM #ImportPickupPoints AS source
    WHERE NOT EXISTS
    (
        SELECT 1 FROM dbo.PickupPoints AS target
        WHERE target.PickupPointId = source.ImportRowId
    );

    UPDATE target
    SET target.Address = source.[Адрес пункта выдачи]
    FROM dbo.PickupPoints AS target
    INNER JOIN #ImportPickupPoints AS source ON source.ImportRowId = target.PickupPointId;

    INSERT INTO dbo.Customers (FullName)
    SELECT DISTINCT source.[ФИО авторизированного клиента]
    FROM #ImportOrders AS source
    WHERE source.[ФИО авторизированного клиента] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Customers AS target
          WHERE target.FullName = source.[ФИО авторизированного клиента]
      );

    INSERT INTO dbo.OrderStatuses (StatusName)
    SELECT DISTINCT LTRIM(RTRIM(source.[Статус заказа]))
    FROM #ImportOrders AS source
    WHERE source.[Статус заказа] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.OrderStatuses AS target
          WHERE target.StatusName = LTRIM(RTRIM(source.[Статус заказа]))
      );

    INSERT INTO dbo.Orders
    (
        SourceOrderNumber, OrderDate, OrderDateSource, DeliveryDate,
        PickupPointId, CustomerId, PickupCode, StatusId
    )
    SELECT
        TRY_CONVERT(INT, source.[Номер заказа]),
        TRY_CONVERT(DATE, source.[Дата заказа], 23),
        CASE WHEN TRY_CONVERT(DATE, source.[Дата заказа], 23) IS NULL
             THEN source.[Дата заказа] ELSE NULL END,
        TRY_CONVERT(DATE, source.[Дата доставки], 23),
        TRY_CONVERT(INT, source.[Адрес пункта выдачи]),
        customers.CustomerId,
        source.[Код для получения],
        statuses.StatusId
    FROM #ImportOrders AS source
    INNER JOIN dbo.Customers AS customers
        ON customers.FullName = source.[ФИО авторизированного клиента]
    INNER JOIN dbo.PickupPoints AS points
        ON points.PickupPointId = TRY_CONVERT(INT, source.[Адрес пункта выдачи])
    INNER JOIN dbo.OrderStatuses AS statuses
        ON statuses.StatusName = LTRIM(RTRIM(source.[Статус заказа]))
    WHERE TRY_CONVERT(INT, source.[Номер заказа]) IS NOT NULL
      AND TRY_CONVERT(DATE, source.[Дата доставки], 23) IS NOT NULL
      AND TRY_CONVERT(INT, source.[Адрес пункта выдачи]) IS NOT NULL
      AND source.[Код для получения] IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Orders AS target
          WHERE target.SourceOrderNumber = TRY_CONVERT(INT, source.[Номер заказа])
      );

    UPDATE dbo.Orders
    SET OrderDate = NULL,
        OrderDateSource = N'30.02.2023'
    WHERE SourceOrderNumber = 7;

    ;WITH ParsedOrderArticles AS
    (
        SELECT
            TRY_CONVERT(INT, source.[Номер заказа]) AS SourceOrderNumber,
            LTRIM(RTRIM(PARSENAME(REPLACE(source.[Артикул заказа], N',', N'.'), 4))) AS Article1,
            TRY_CONVERT(INT, LTRIM(RTRIM(PARSENAME(REPLACE(source.[Артикул заказа], N',', N'.'), 3)))) AS Quantity1,
            LTRIM(RTRIM(PARSENAME(REPLACE(source.[Артикул заказа], N',', N'.'), 2))) AS Article2,
            TRY_CONVERT(INT, LTRIM(RTRIM(PARSENAME(REPLACE(source.[Артикул заказа], N',', N'.'), 1)))) AS Quantity2
        FROM #ImportOrders AS source
    ),
    OrderItemPairs AS
    (
        SELECT SourceOrderNumber, Article1 AS Article, Quantity1 AS Quantity FROM ParsedOrderArticles
        UNION ALL
        SELECT SourceOrderNumber, Article2 AS Article, Quantity2 AS Quantity FROM ParsedOrderArticles
    )
    INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity)
    SELECT orders.OrderId, products.ProductId, pairs.Quantity
    FROM OrderItemPairs AS pairs
    INNER JOIN dbo.Orders AS orders ON orders.SourceOrderNumber = pairs.SourceOrderNumber
    INNER JOIN dbo.Products AS products ON products.Article = pairs.Article
    WHERE pairs.Quantity > 0
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.OrderItems AS target
          WHERE target.OrderId = orders.OrderId
            AND target.ProductId = products.ProductId
      );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

IF OBJECT_ID(N'dbo.ImportProducts', N'U') IS NOT NULL DROP TABLE dbo.ImportProducts;
IF OBJECT_ID(N'dbo.ImportUsers', N'U') IS NOT NULL DROP TABLE dbo.ImportUsers;
IF OBJECT_ID(N'dbo.ImportOrders', N'U') IS NOT NULL DROP TABLE dbo.ImportOrders;
IF OBJECT_ID(N'dbo.ImportPickupPoints', N'U') IS NOT NULL DROP TABLE dbo.ImportPickupPoints;
IF OBJECT_ID(N'dbo.ImportIssues', N'U') IS NOT NULL DROP TABLE dbo.ImportIssues;
GO

SELECT N'Roles' AS TableName, COUNT(*) AS TotalRows FROM dbo.Roles
UNION ALL SELECT N'Users', COUNT(*) FROM dbo.Users
UNION ALL SELECT N'Products', COUNT(*) FROM dbo.Products
UNION ALL SELECT N'Categories', COUNT(*) FROM dbo.Categories
UNION ALL SELECT N'Suppliers', COUNT(*) FROM dbo.Suppliers
UNION ALL SELECT N'Manufacturers', COUNT(*) FROM dbo.Manufacturers
UNION ALL SELECT N'Units', COUNT(*) FROM dbo.Units
UNION ALL SELECT N'PickupPoints', COUNT(*) FROM dbo.PickupPoints
UNION ALL SELECT N'Customers', COUNT(*) FROM dbo.Customers
UNION ALL SELECT N'Orders', COUNT(*) FROM dbo.Orders
UNION ALL SELECT N'OrderItems', COUNT(*) FROM dbo.OrderItems;
GO
