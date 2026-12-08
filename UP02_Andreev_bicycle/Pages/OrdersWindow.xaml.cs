using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace UP02_Andreev_bicycle
{
    /// <summary>
    /// Отображает список заказов и предоставляет доступные текущей роли операции с ними.
    /// </summary>
    public partial class OrdersWindow : Window
    {
        private readonly UserSession _session;
        private bool _orderEditorIsOpen;

        /// <summary>
        /// Создаёт окно списка заказов и настраивает доступные операции согласно роли пользователя.
        /// </summary>
        /// <param name="session">Текущая пользовательская сессия.</param>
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

        /// <summary>
        /// Загружает заказы из базы данных вместе со сведениями о покупателях, товарах, пунктах выдачи и статусах.
        /// </summary>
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

        /// <summary>
        /// Обрабатывает изменение выбранного заказа в таблице.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события изменения выбора.</param>
        private void OrdersGrid_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
        {
            UpdateActionButtons();
        }

        /// <summary>
        /// Устанавливает доступность операций с заказами с учётом роли и наличия выбранной записи.
        /// </summary>
        private void UpdateActionButtons()
        {
            bool selected = OrdersGrid.SelectedItem is OrderSummary;
            bool canManage = _session != null && _session.CanManageOrders;
            EditOrderButton.IsEnabled = canManage && selected;
            DeleteOrderButton.IsEnabled = canManage && selected;
        }

        /// <summary>
        /// Открывает форму создания нового заказа для пользователя с соответствующими правами.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void AddOrderButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_session.CanManageOrders)
            {
                return;
            }

            OpenOrderEditor(null);
        }

        /// <summary>
        /// Открывает форму редактирования выбранного заказа.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void EditOrderButton_Click(object sender, RoutedEventArgs e)
        {
            OpenSelectedOrderEditor();
        }

        /// <summary>
        /// Обрабатывает двойное нажатие по строке таблицы заказов.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события двойного нажатия.</param>
        private void OrdersGrid_MouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            if (_session.CanManageOrders && OrdersGrid.SelectedItem is OrderSummary)
            {
                OpenSelectedOrderEditor();
            }
        }

        /// <summary>
        /// Проверяет выбор строки и открывает редактор соответствующего заказа.
        /// </summary>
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

        /// <summary>
        /// Открывает форму добавления или редактирования заказа и обновляет список после закрытия формы.
        /// </summary>
        /// <param name="orderId">Идентификатор редактируемого заказа; null означает создание нового заказа.</param>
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

        /// <summary>
        /// Удаляет выбранный заказ и связанные товарные позиции после подтверждения пользователя.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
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

        /// <summary>
        /// Закрывает окно списка заказов и возвращает пользователя в каталог.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void CloseButton_Click(object sender, RoutedEventArgs e)
        {
            Close();
        }
    }
}
