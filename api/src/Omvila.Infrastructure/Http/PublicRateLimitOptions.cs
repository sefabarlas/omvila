namespace Omvila.Infrastructure.Http;

/// <summary>appsettings "RateLimit" bölümü (sureler-ve-ayarlar.md: PublicMaxPerIpPerMinute, PublicAvailabilityMaxPerIpPerMinute).</summary>
public sealed class PublicRateLimitOptions
{
    public const string Section = "RateLimit";

    /// <summary>Public yüzeyin bütün uçları için IP başına dakikalık genel sınır.</summary>
    public int PublicMaxPerIpPerMinute { get; set; }

    /// <summary>Müsaitlik uçları (gün şeridi, saat ızgarası) için IP başına dakikalık ek sınır.</summary>
    public int PublicAvailabilityMaxPerIpPerMinute { get; set; }

    /// <summary>
    /// Sınıra girmeyen iç ağlar, CIDR. Rezervasyon sayfasının sunucu tarafı (Next.js) salon kartını API'den okur; bu istekler
    /// bütün ziyaretçiler için aynı iç adresten gelir. Canlıda kapsayıcı ağı ortam değişkeniyle verilir
    /// (<c>RateLimit__ExemptNetworks__0=172.31.0.0/24</c>).
    /// </summary>
    public IList<string> ExemptNetworks { get; } = [];

    public bool IsValid() =>
        PublicMaxPerIpPerMinute > 0 && PublicAvailabilityMaxPerIpPerMinute > 0
        && ExemptNetworks.All(n => n.Contains('/', StringComparison.Ordinal) && System.Net.IPNetwork.TryParse(n, out _));

    public bool IsExempt(System.Net.IPAddress? address)
    {
        if (address is null || ExemptNetworks.Count == 0)
        {
            return false;
        }

        var ip = address.IsIPv4MappedToIPv6 ? address.MapToIPv4() : address;
        return ExemptNetworks.Any(n => System.Net.IPNetwork.Parse(n).Contains(ip));
    }
}
