# UP02_Andreev_buildingmaterials

## Описание проекта

Настольное приложение «СтройМатериалы» разработано в рамках учебной практики УП.02.01. Программа предназначена для просмотра каталога строительных материалов и управления товарами и заказами.

**Автор:** Андреев Тимофей Андреевич.

## Функциональные возможности

### Каталог товаров
- Просмотр каталога строительных материалов с фотографиями и характеристиками.
- Поиск товаров по различным текстовым полям.
- Фильтрация товаров по производителю.
- Сортировка по цене, остатку на складе и размеру скидки.
- Одновременное применение поиска, фильтрации и сортировки.
- Отображение стоимости товара с учётом скидки.

### Пользователи и роли

Приложение поддерживает авторизацию и гостевой режим.

| Роль | Возможности |
|---|---|
| Гость | Просмотр каталога |
| Клиент | Просмотр каталога |
| Менеджер | Просмотр каталога, поиск, фильтрация, сортировка и просмотр заказов |
| Администратор | Возможности менеджера, управление товарами и заказами |

### Работа с заказами
- Просмотр списка заказов.
- Просмотр информации о покупателях, товарах, пунктах выдачи и статусах.
- Добавление, редактирование и удаление заказов администратором.

## Используемые технологии

- C#
- WPF и XAML
- .NET Framework 4.8
- Microsoft SQL Server
- Entity Framework 6 (Database First)
- LINQ

## База данных

**Название:** `UP02_Andreev_BuildingMaterialsDB`.

База данных содержит информацию о пользователях, ролях, покупателях, категориях, производителях, поставщиках, товарах, заказах, позициях заказов, пунктах выдачи и статусах заказов.

В папке `BD` находятся SQL-скрипт создания и заполнения базы данных, а также резервная копия базы данных.

## Запуск приложения

1. Установить Microsoft SQL Server.
2. Выполнить SQL-скрипт создания базы данных.
3. Проверить строку подключения в файле `App.config` и при необходимости изменить имя сервера.
4. Открыть файл `UP02_Andreev_buildingmaterials.sln` в Visual Studio 2022.
5. Собрать решение и запустить приложение.

## Структура проекта

```text
.
├── README.md
├── db/
│   └── schema.sql
├── images/
├── docs/
│   ├── N ДиаграммаПрецедентов Андреев.drawio
│   ├── N ДиаграммаПрецедентов Андреев.pdf
│   ├── N ТестовыеСценарии Андреев.docx
│   └── N ТестовыеСценарии Андреев.pdf
└── UP02_Andreev_buildingmaterials/
    ├── Assets/
    │   ├── icon.ico
    │   ├── icon.jpg
    │   └── icon.png
    ├── BD/
    │   ├── Excel_Source/
    │   │   ├── Tovar.xlsx
    │   │   ├── user_import.xlsx
    │   │   ├── Заказ_import.xlsx
    │   │   └── Пункты выдачи_import.xlsx
    │   ├── UP02_Andreev_BuildingMaterialsDB.sql
    │   └── UP02_Andreev_BuildingMaterialsDB.bak
    ├── Images/
    │   ├── 2G3280.jpg
    │   ├── 3L7RCZ.jpg
    │   ├── 3XBOTN.jpeg
    │   ├── BPV4MM.jpg
    │   ├── F895RB.jpg
    │   ├── JVL42J.jpg
    │   ├── MIO8YV.jpg
    │   ├── PMEZMH.jpg
    │   ├── S72AM3.jpg
    │   ├── UER2QD.jpg
    │   └── picture.png
    ├── Models/
    │   ├── OrderSummary.cs
    │   ├── Product.cs
    │   └── UserSession.cs
    ├── Pages/
    │   ├── CatalogWindow.xaml
    │   ├── CatalogWindow.xaml.cs
    │   ├── LoginWindow.xaml
    │   ├── LoginWindow.xaml.cs
    │   ├── OrderEditWindow.xaml
    │   ├── OrderEditWindow.xaml.cs
    │   ├── OrdersWindow.xaml
    │   ├── OrdersWindow.xaml.cs
    │   ├── ProductEditWindow.xaml
    │   └── ProductEditWindow.xaml.cs
    ├── Properties/
    │   └── AssemblyInfo.cs
    ├── App.config
    ├── App.xaml
    ├── App.xaml.cs
    ├── Categories.cs
    ├── Core.cs
    ├── Customers.cs
    ├── Directory.Build.props
    ├── Manufacturers.cs
    ├── Model.Context.cs
    ├── Model.Context.tt
    ├── Model.cs
    ├── Model.Designer.cs
    ├── Model.edmx
    ├── Model.edmx.diagram
    ├── Model.tt
    ├── OrderItems.cs
    ├── Orders.cs
    ├── OrderStatuses.cs
    ├── PickupPoints.cs
    ├── Products.cs
    ├── Roles.cs
    ├── Suppliers.cs
    ├── sysdiagrams.cs
    ├── Units.cs
    ├── Users.cs
    ├── UP02_Andreev_buildingmaterials.csproj
    └── UP02_Andreev_buildingmaterials.sln
