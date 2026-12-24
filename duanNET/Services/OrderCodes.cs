namespace DuanNet.Services;

public static class OrderCodes
{
    /// <summary>Mã đơn ngẫu nhiên 30 ký tự (DN + 28 hex), dùng chung cho đơn QR và phiếu tại quầy.</summary>
    public static string New() => $"DN{Guid.NewGuid():N}"[..30].ToUpperInvariant();
}
