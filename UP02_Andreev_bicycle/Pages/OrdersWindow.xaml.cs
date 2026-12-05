using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace UP02_Andreev_bicycle
{
    public partial class OrdersWindow : Window
    {
        private readonly UserSession _session;
        private bool _orderEditorIsOpen;

        public OrdersWindow(UserSession session)
        {
            InitializeComponent();
            _session = session;
            UserNameText.Text = session.FullName;
            UserRoleText.Text = session.RoleName;

            if (session.CanManageOrders)
            {
                AddOrderButton.Visibility = Visibility.Visible;
                EditOrderButton.Visibility = Visibility.Visible;
                DeleteOrderButton.Visibility = Visibility.Visible;
            }

            OrdersGrid.SelectionChanged += OrdersGrid_SelectionChanged;
            LoadOrders();
        }

        private void LoadOrders()
        {
            try
            {
                List<OrderSummary> orders = (from order in Core.Context.Orders
                                             join customer in Core.Context.Customers
                                                 on order.CustomerId equals customer.CustomerId
                                             join pickupPoint in Core.Context.PickupPoints
                                                 on order.PickupPointId equals pickupPoint.PickupPointId
                                             join status in Core.Context.OrderStatuses
                                                 on order.StatusId equals status.StatusId
                                             orderby order.OrderDate descending, order.OrderId descending
                                             select new OrderSummary
                                             {
                                                 OrderId = order.OrderId,
                                                 SourceOrderNumber = order.SourceOrderNumber,
                                                 Articles = string.Empty,
                                                 CustomerName = customer.FullName,
                                                 OrderDate = order.OrderDate,
                                                 OrderDateSource = order.OrderDateSource,
                                                 DeliveryDate = order.DeliveryDate,
                                                 PickupPointAddress = pickupPoint.Address,
                                                 PickupCode = order.PickupCode,
                                                 StatusName = status.StatusName
                                             }).ToList();

                foreach (OrderSummary order in orders)
                {
                    var items = (from orderItem in Core.Context.OrderItems
                                 join product in Core.Context.Products
                                     on orderItem.ProductId equals product.ProductId
                                 where orderItem.OrderId == order.OrderId
                                 orderby orderItem.OrderItemId
                                 select new
                                 {
                                     product.Article,
                                     orderItem.Quantity
                                 }).ToList();

                    order.Articles = string.Join(", ", items.Select(item =>
                        item.Article + " x" + item.Quantity));
                }

                OrdersGrid.ItemsSource = orders;
                OrdersCountText.Text = "Всего заказов: " + orders.Count;
                UpdateActionButtons();
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Не удалось загрузить список заказов.\n\n" + ex.Message,
                    "Ошибка загрузки заказов",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
                OrdersCountText.Text = "Заказы не загружены.";
            }
        }

        private void OrdersGrid_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
        {
            UpdateActionButtons();
        }

        private void UpdateActionButtons()
        {
            bool selected = OrdersGrid.SelectedItem is OrderSummary;
            bool canManage = _session != null && _session.CanManageOrders;
            EditOrderButton.IsEnabled = canManage && selected;
            DeleteOrderButton.IsEnabled = canManage && selected;
        }

        private void AddOrderButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_session.CanManageOrders)
            {
                return;
            }

            OpenOrderEditor(null);
        }

        private void EditOrderButton_Click(object sender, RoutedEventArgs e)
        {
            OpenSelectedOrderEditor();
        }

        private void OrdersGrid_MouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            if (_session.CanManageOrders && OrdersGrid.SelectedItem is OrderSummary)
            {
                OpenSelectedOrderEditor();
            }
        }

        private void OpenSelectedOrderEditor()
        {
            if (!_session.CanManageOrders)
            {
                return;
            }

            OrderSummary selected = OrdersGrid.SelectedItem as OrderSummary;
            if (selected == null)
            {
                MessageBox.Show("Сначала выберите заказ в таблице.", "Заказ не выбран",
                    MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            OpenOrderEditor(selected.OrderId);
        }

        private void OpenOrderEditor(int? orderId)
        {
            if (_orderEditorIsOpen)
            {
                return;
            }

            _orderEditorIsOpen = true;
            try
            {
                OrderEditWindow editor = new OrderEditWindow(orderId);
                editor.Owner = this;
                if (editor.ShowDialog() == true)
                {
                    LoadOrders();
                }
            }
            finally
            {
                _orderEditorIsOpen = false;
            }
        }

        private void DeleteOrderButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_session.CanManageOrders)
            {
                return;
            }

            OrderSummary selected = OrdersGrid.SelectedItem as OrderSummary;
            if (selected == null)
            {
                MessageBox.Show("Сначала выберите заказ в таблице.", "Заказ не выбран",
                    MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            MessageBoxResult answer = MessageBox.Show(
                "Удалить заказ №" + selected.SourceOrderNumber + "? Все его товарные позиции также будут удалены. Это действие нельзя отменить.",
                "Подтверждение удаления", MessageBoxButton.YesNo, MessageBoxImage.Warning);
            if (answer != MessageBoxResult.Yes)
            {
                return;
            }

            try
            {
                using (var transaction = Core.Context.Database.BeginTransaction())
                {
                    var orderItems = Core.Context.OrderItems
                        .Where(item => item.OrderId == selected.OrderId).ToList();
                    foreach (var item in orderItems)
                    {
                        Core.Context.OrderItems.Remove(item);
                    }

                    var order = Core.Context.Orders.FirstOrDefault(item => item.OrderId == selected.OrderId);
                    if (order != null)
                    {
                        Core.Context.Orders.Remove(order);
                    }

                    Core.Context.SaveChanges();
                    transaction.Commit();
                }

                MessageBox.Show("Заказ удалён.", "Готово", MessageBoxButton.OK, MessageBoxImage.Information);
                LoadOrders();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось удалить заказ.\n\n" + ex.Message,
                    "Ошибка удаления", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void CloseButton_Click(object sender, RoutedEventArgs e)
        {
            Close();
        }
    }
}
