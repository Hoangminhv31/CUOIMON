namespace DuanNet.Services;

/// <summary>Chuẩn hóa số điện thoại để lưu và tra cứu đơn khớp nhau ("0900 000 001", "+84900000001" → "0900000001").</summary>
public static class PhoneNumber
{
    public static string Normalize(string? value)
    {
        if (string.IsNullOrWhiteSpace(value)) return "";
        var chars = value.Trim().Where(c => char.IsDigit(c) || c == '+').ToArray();
        var text = new string(chars);
        if (text.StartsWith("+84")) text = "0" + text[3..];
        else if (text.StartsWith("84") && text.Length == 11) text = "0" + text[2..];
        return text.Replace("+", "");
    }
}
