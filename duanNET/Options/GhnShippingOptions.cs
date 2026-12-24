namespace DuanNet.Options;

public sealed class GhnShippingOptions
{
    /// <summary>Mặc định TẮT để không vô tình tạo vận đơn giả ở production. Bật trong appsettings.Development.json khi demo.</summary>
    public bool DemoMode { get; set; } = false;
    public string BaseUrl { get; set; } = "";
    public string CreateOrderPath { get; set; } = "v2/shipping-order/create";
    public string Token { get; set; } = "";
    public string ShopId { get; set; } = "";
}
