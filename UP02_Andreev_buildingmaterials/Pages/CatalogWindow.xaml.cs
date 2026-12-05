using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Data;
using System.Windows.Input;

namespace UP02_Andreev_buildingmaterials
{
    public partial class CatalogWindow : Window
    {
        private readonly UserSession _session;
        private List<Product> _allProducts;
        private ICollectionView _productsView;
        private string _searchText = string.Empty;
        private string _selectedManufacturer = "Все производители";

        public CatalogWindow(UserSession session)
        {
            InitializeComponent();
            _session = session;
            UserNameText.Text = session.FullName;
            UserRoleText.Text = session.RoleName;

            ToolsPanel.Visibility = session.CanUseCatalogTools
                ? Visibility.Visible
                : Visibility.Collapsed;
            OrdersButton.Visibility = session.CanViewOrders
                ? Visibility.Visible
                : Visibility.Collapsed;
            AddProductButton.Visibility = session.CanEditProducts
                ? Visibility.Visible
                : Visibility.Collapsed;
            AdminHintText.Visibility = session.CanEditProducts
                ? Visibility.Visible
                : Visibility.Collapsed;

            LoadProducts();
        }

        private void LoadProducts()
        {
            try
            {
                string previousManufacturer = ManufacturerComboBox.SelectedItem as string;
                if (!string.IsNullOrWhiteSpace(previousManufacturer))
                {
                    _selectedManufacturer = previousManufacturer;
                }

                _allProducts = (from product in Core.Context.Products
                                join category in Core.Context.Categories
                                    on product.CategoryId equals category.CategoryId
                                join manufacturer in Core.Context.Manufacturers
                                    on product.ManufacturerId equals manufacturer.ManufacturerId
                                join supplier in Core.Context.Suppliers
                                    on product.SupplierId equals supplier.SupplierId
                                join unit in Core.Context.Units
                                    on product.UnitId equals unit.UnitId
                                orderby product.ProductName
                                select new Product
                                {
                                    ProductId = product.ProductId,
                                    Article = product.Article,
                                    ProductName = product.ProductName,
                                    CategoryName = category.CategoryName,
                                    ProductDescription = product.ProductDescription,
                                    ManufacturerName = manufacturer.ManufacturerName,
                                    SupplierName = supplier.SupplierName,
                                    Price = product.Price,
                                    UnitName = unit.UnitName,
                                    StockQuantity = product.StockQuantity,
                                    DiscountPercent = product.DiscountPercent,
                                    ImagePath = product.ImagePath
                                }).ToList();

                foreach (Product product in _allProducts)
                {
                    product.ProductImage = Product.LoadProductImage(product.ImagePath);
                }

                List<string> manufacturers = new List<string> { "Все производители" };
                manufacturers.AddRange(_allProducts.Select(item => item.ManufacturerName)
                    .Where(item => !string.IsNullOrWhiteSpace(item))
                    .Distinct(StringComparer.CurrentCultureIgnoreCase)
                    .OrderBy(item => item, StringComparer.CurrentCultureIgnoreCase));
                ManufacturerComboBox.ItemsSource = manufacturers;
                ManufacturerComboBox.SelectedItem = manufacturers.Contains(_selectedManufacturer)
                    ? _selectedManufacturer
                    : "Все производители";
                _selectedManufacturer = ManufacturerComboBox.SelectedItem as string ?? "Все производители";
                _searchText = SearchTextBox.Text.Trim();

                _productsView = CollectionViewSource.GetDefaultView(_allProducts);
                _productsView.Filter = ProductFilter;
                ApplyCurrentSort();
                ProductsItemsControl.ItemsSource = _productsView;
                ApplyCurrentFilters();
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Не удалось загрузить товары из базы данных.\n\n" + ex.Message +
                    "\n\nПроверьте подключение ADO.NET EDM и выполнение скрипта BD\\UP02_Andreev_BuildingMaterialsDB.sql.",
                    "Ошибка загрузки каталога",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);

                _allProducts = new List<Product>();
                ProductsItemsControl.ItemsSource = _allProducts;
                EmptyStatePanel.Visibility = Visibility.Visible;
            }
        }

        private bool ProductFilter(object item)
        {
            Product product = item as Product;
            if (product == null)
            {
                return false;
            }

            if (!string.IsNullOrWhiteSpace(_selectedManufacturer) &&
                _selectedManufacturer != "Все производители" &&
                !string.Equals(product.ManufacturerName, _selectedManufacturer, StringComparison.CurrentCultureIgnoreCase))
            {
                return false;
            }

            if (string.IsNullOrWhiteSpace(_searchText))
            {
                return true;
            }

            return ContainsText(product.Article) ||
                   ContainsText(product.ProductName) ||
                   ContainsText(product.CategoryName) ||
                   ContainsText(product.ProductDescription) ||
                   ContainsText(product.ManufacturerName) ||
                   ContainsText(product.SupplierName) ||
                   ContainsText(product.UnitName) ||
                   ContainsText(product.ImagePath);
        }

        private bool ContainsText(string value)
        {
            return !string.IsNullOrEmpty(value) &&
                   value.IndexOf(_searchText, StringComparison.CurrentCultureIgnoreCase) >= 0;
        }


        private void ApplyCurrentFilters()
        {
            if (_productsView == null)
            {
                return;
            }

            _productsView.Refresh();
            UpdateProductsCount();
        }

        private void UpdateProductsCount()
        {
            int count = _productsView == null ? 0 : _productsView.Cast<object>().Count();
            ProductsCountText.Text = "Найдено: " + count;
            EmptyStatePanel.Visibility = count == 0 ? Visibility.Visible : Visibility.Collapsed;
        }

        private void SearchTextBox_TextChanged(object sender, System.Windows.Controls.TextChangedEventArgs e)
        {
            _searchText = SearchTextBox.Text.Trim();
            ApplyCurrentFilters();
        }

        private void ManufacturerComboBox_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
        {
            _selectedManufacturer = ManufacturerComboBox.SelectedItem as string ?? "Все производители";
            ApplyCurrentFilters();
        }


        private void ApplyCurrentSort()
        {
            if (_productsView == null || SortComboBox == null)
            {
                return;
            }

            _productsView.SortDescriptions.Clear();

            switch (SortComboBox.SelectedIndex)
            {
                case 1:
                    _productsView.SortDescriptions.Add(new SortDescription("StockQuantity", ListSortDirection.Ascending));
                    break;
                case 2:
                    _productsView.SortDescriptions.Add(new SortDescription("StockQuantity", ListSortDirection.Descending));
                    break;
                case 3:
                    _productsView.SortDescriptions.Add(new SortDescription("Price", ListSortDirection.Ascending));
                    break;
                case 4:
                    _productsView.SortDescriptions.Add(new SortDescription("Price", ListSortDirection.Descending));
                    break;
                case 5:
                    _productsView.SortDescriptions.Add(new SortDescription("DiscountPercent", ListSortDirection.Ascending));
                    break;
                case 6:
                    _productsView.SortDescriptions.Add(new SortDescription("DiscountPercent", ListSortDirection.Descending));
                    break;
            }
        }

        private void SortComboBox_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
        {
            ApplyCurrentSort();
            ApplyCurrentFilters();
        }

        private bool _productEditorIsOpen;

        private void AddProductButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_session.IsAdministrator)
            {
                return;
            }

            OpenProductEditor(null);
        }

        private void ProductCard_MouseLeftButtonUp(object sender, MouseButtonEventArgs e)
        {
            if (!_session.IsAdministrator)
            {
                return;
            }

            FrameworkElement card = sender as FrameworkElement;
            Product product = card == null ? null : card.DataContext as Product;
            if (product == null)
            {
                return;
            }

            e.Handled = true;
            OpenProductEditor(product.ProductId);
        }

        private void OpenProductEditor(int? productId)
        {
            if (_productEditorIsOpen)
            {
                return;
            }

            _productEditorIsOpen = true;
            try
            {
                ProductEditWindow editor = new ProductEditWindow(productId);
                editor.Owner = this;
                bool? result = editor.ShowDialog();
                if (result == true)
                {
                    LoadProducts();
                }
            }
            finally
            {
                _productEditorIsOpen = false;
            }
        }

        private void OrdersButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_session.CanViewOrders)
            {
                return;
            }

            OrdersWindow ordersWindow = new OrdersWindow(_session);
            ordersWindow.Owner = this;
            ordersWindow.ShowDialog();
        }

        private void LogoutButton_Click(object sender, RoutedEventArgs e)
        {
            LoginWindow loginWindow = new LoginWindow();
            Application.Current.MainWindow = loginWindow;
            loginWindow.Show();
            Close();
        }
    }
}
