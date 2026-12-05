using System;

namespace UP02_Andreev_buildingmaterials
{
    public class OrderSummary
    {
        public int OrderId { get; set; }
        public int? SourceOrderNumber { get; set; }
        public string Articles { get; set; }
        public string CustomerName { get; set; }
        public DateTime? OrderDate { get; set; }
        public string OrderDateSource { get; set; }
        public DateTime? DeliveryDate { get; set; }
        public string PickupPointAddress { get; set; }
        public string PickupCode { get; set; }
        public string StatusName { get; set; }

        public string OrderDateDisplay
        {
            get
            {
                if (OrderDate.HasValue)
                {
                    return OrderDate.Value.ToString("dd.MM.yyyy");
                }

                return OrderDateSource ?? string.Empty;
            }
        }
    }
}
