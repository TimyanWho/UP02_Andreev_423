using System;
using System.Linq;
using System.Windows;

namespace UP02_Andreev_buildingmaterials
{
    public partial class LoginWindow : Window
    {
        public LoginWindow()
        {
            InitializeComponent();
            LoginTextBox.Focus();
        }

        private void LoginButton_Click(object sender, RoutedEventArgs e)
        {
            string login = LoginTextBox.Text.Trim();
            string password = PasswordInput.Password.Trim();

            if (string.IsNullOrWhiteSpace(login) || string.IsNullOrWhiteSpace(password))
            {
                MessageBox.Show(
                    "Заполните оба поля: логин и пароль.",
                    "Не все данные введены",
                    MessageBoxButton.OK,
                    MessageBoxImage.Warning);
                return;
            }

            try
            {
                var userData = (from user in Core.Context.Users
                                join role in Core.Context.Roles
                                    on user.RoleId equals role.RoleId
                                where user.Login.Trim() == login && user.Password.Trim() == password
                                select new
                                {
                                    user.UserId,
                                    user.FullName,
                                    role.RoleName
                                }).FirstOrDefault();

                if (userData == null)
                {
                    MessageBox.Show(
                        "Пользователь с таким логином и паролем не найден. Проверьте введённые данные.",
                        "Ошибка авторизации",
                        MessageBoxButton.OK,
                        MessageBoxImage.Error);
                    PasswordInput.Clear();
                    PasswordInput.Focus();
                    return;
                }

                UserSession session = new UserSession
                {
                    UserId = userData.UserId,
                    FullName = userData.FullName,
                    RoleName = userData.RoleName.Trim(),
                    IsGuest = false
                };

                OpenCatalog(session);
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Не удалось выполнить авторизацию.\n\n" + ex.Message +
                    "\n\nПроверьте подключение ADO.NET EDM и заполнение таблиц Users и Roles.",
                    "Ошибка авторизации",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }

        private void GuestButton_Click(object sender, RoutedEventArgs e)
        {
            OpenCatalog(UserSession.CreateGuest());
        }

        private void OpenCatalog(UserSession session)
        {
            CatalogWindow catalogWindow = new CatalogWindow(session);
            Application.Current.MainWindow = catalogWindow;
            catalogWindow.Show();
            Close();
        }
    }
}
