using System.Globalization;

namespace Omvila.Modules.Platform.Domain;

/// <summary>
/// Mobil uygulama sürümü (sözleşme AppVersion, T-182): noktayla ayrılmış üç sayı, her biri 0–9999, baştaki sıfır yok. Karşılaştırma sayısaldır
/// (1.10.0 &gt; 1.9.0).
/// </summary>
internal readonly record struct AppVersion(int Major, int Minor, int Patch) : IComparable<AppVersion>
{
    private const int MaxPart = 9999;

    public static bool operator <(AppVersion left, AppVersion right) => left.CompareTo(right) < 0;

    public static bool operator >(AppVersion left, AppVersion right) => left.CompareTo(right) > 0;

    public static bool operator <=(AppVersion left, AppVersion right) => left.CompareTo(right) <= 0;

    public static bool operator >=(AppVersion left, AppVersion right) => left.CompareTo(right) >= 0;

    /// <summary>Sözleşmedeki biçim (panelden girilen ve saklanan sürüm).</summary>
    public static bool TryParse(string? text, out AppVersion version)
    {
        version = default;
        var parts = text?.Split('.');
        if (parts is not { Length: 3 })
        {
            return false;
        }

        Span<int> values = stackalloc int[3];
        for (var i = 0; i < 3; i++)
        {
            if (!TryPart(parts[i], out values[i]))
            {
                return false;
            }
        }

        version = new AppVersion(values[0], values[1], values[2]);
        return true;
    }

    /// <summary>Uygulamanın gönderdiği X-App-Version: sözleşme biçimi, ardından isteğe bağlı derleme numarası (1.0.3+12).</summary>
    public static bool TryParseInstalled(string? header, out AppVersion version)
    {
        var plus = header?.IndexOf('+', StringComparison.Ordinal) ?? -1;
        return TryParse(plus > 0 ? header![..plus] : header, out version);
    }

    public int CompareTo(AppVersion other) =>
        Major != other.Major ? Major.CompareTo(other.Major) : Minor != other.Minor ? Minor.CompareTo(other.Minor) : Patch.CompareTo(other.Patch);

    public override string ToString() => string.Create(CultureInfo.InvariantCulture, $"{Major}.{Minor}.{Patch}");

    private static bool TryPart(string text, out int value)
    {
        value = 0;
        if (text.Length is 0 or > 4 || (text.Length > 1 && text[0] == '0'))
        {
            return false;
        }

        foreach (var c in text)
        {
            if (c is < '0' or > '9')
            {
                return false;
            }

            value = (value * 10) + (c - '0');
        }

        return value <= MaxPart;
    }
}
