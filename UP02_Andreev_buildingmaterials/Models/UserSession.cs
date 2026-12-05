namespace UP02_Andreev_buildingmaterials
{
    public class UserSession
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string RoleName { get; set; }
        public bool IsGuest { get; set; }

        public bool IsManager
        {
            get { return RoleName == "Менеджер"; }
        }

        public bool IsAdministrator
        {
            get { return RoleName == "Администратор"; }
        }

        public bool CanUseCatalogTools
        {
            get { return IsManager || IsAdministrator; }
        }

        public bool CanEditProducts
        {
            get { return IsAdministrator; }
        }

        public bool CanViewOrders
        {
            get { return IsManager || IsAdministrator; }
        }

        public bool CanManageOrders
        {
            get { return IsAdministrator; }
        }

        public static UserSession CreateGuest()
        {
            return new UserSession
            {
                UserId = 0,
                FullName = "Гость",
                RoleName = "Гость",
                IsGuest = true
            };
        }
    }
}
