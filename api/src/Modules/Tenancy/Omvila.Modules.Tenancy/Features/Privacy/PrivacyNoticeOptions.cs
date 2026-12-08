using NodaTime;
using NodaTime.Text;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Features.Privacy;

/// <summary>
/// Salon adına gösterilen OMVILA standart aydınlatma metninin yürürlükteki sürümü ("Legal:StandardPrivacyNoticeVersion",
/// sureler-ve-ayarlar.md StandardPrivacyNoticeVersion). OMVILA'nın kendi aydınlatma metni (salon kaydı, "Legal:PrivacyNoticeVersion")
/// ayrı değişir (T-156 (5), T-169). Sürüm yyyy-MM-dd biçimindedir ve "Son güncelleme" günü olarak gösterilir.
/// </summary>
internal sealed class PrivacyNoticeOptions
{
    public const string Section = "Legal";

    public string StandardPrivacyNoticeVersion { get; set; } = string.Empty;

    internal LocalDate? UpdatedOn => LocalDatePattern.Iso.Parse(StandardPrivacyNoticeVersion) is { Success: true } r ? r.Value : null;

    internal bool IsValid() => UpdatedOn is not null;
}
