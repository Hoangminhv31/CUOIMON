namespace DuanNet.Services;

public sealed class DeliveryAreaService
{
    private readonly double _storeLat = 10.9574;   // mặc định: Biên Hòa, Đồng Nai
    private readonly double _storeLng = 106.8427;
    private readonly double _maxKm = 20;

    public DeliveryAreaService() { }

    public DeliveryAreaService(Microsoft.Extensions.Configuration.IConfiguration configuration)
    {
        _storeLat = configuration.GetValue<double?>("Delivery:StoreLat") ?? _storeLat;
        _storeLng = configuration.GetValue<double?>("Delivery:StoreLng") ?? _storeLng;
        _maxKm = configuration.GetValue<double?>("Delivery:MaxRadiusKm") ?? _maxKm;
    }

    public double MaxRadiusKm => _maxKm;

    /// <summary>Khoảng cách đường chim bay (km) từ cửa hàng tới điểm giao (công thức Haversine).</summary>
    public double DistanceKm(double lat, double lng)
    {
        const double R = 6371;
        static double Rad(double d) => d * Math.PI / 180;
        double dLat = Rad(lat - _storeLat), dLng = Rad(lng - _storeLng);
        double a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2)
                 + Math.Cos(Rad(_storeLat)) * Math.Cos(Rad(lat)) * Math.Sin(dLng / 2) * Math.Sin(dLng / 2);
        return R * 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));
    }

    public bool IsWithinRadius(double lat, double lng) =>
        lat is >= -90 and <= 90 && lng is >= -180 and <= 180 && DistanceKm(lat, lng) <= _maxKm;

    public string GetOutOfRadiusMessage(double lat, double lng) =>
        $"Rất tiếc, quán chỉ giao trong bán kính {_maxKm:0.#}km quanh cửa hàng. Địa chỉ của bạn cách quán khoảng {DistanceKm(lat, lng):0.#}km.";

    private static readonly HashSet<string> DeliverableCities = new(StringComparer.OrdinalIgnoreCase)
    {
        "Đồng Nai",
        "TP.HCM",
        "TP. Hồ Chí Minh",
        "Bình Dương"
    };

    // Danh sách rút gọn để demo; có thể bổ sung các tỉnh/thành khác tại đây.
    public static IReadOnlyList<string> DemoCityOptions { get; } = Array.AsReadOnly(
    [
        "TP.HCM",
        "Đồng Nai",
        "Bình Dương",
        "Hà Nội",
        "Đà Nẵng"
    ]);

    public const string DefaultRadiusLabel = "20km quanh cửa hàng";
    public const string SupportedAreasLabel = "Đồng Nai, TP.HCM và Bình Dương";

    public bool IsDeliverable(string city) =>
        !string.IsNullOrWhiteSpace(city) && DeliverableCities.Contains(city.Trim());

    public string GetUnavailableMessage(string city) =>
        $"Rất tiếc, quán chỉ giao trong khu vực {SupportedAreasLabel} để đảm bảo đồ ăn/nước không bị hỏng. Khu vực bạn chọn ({city}) hiện chưa hỗ trợ.";
}
