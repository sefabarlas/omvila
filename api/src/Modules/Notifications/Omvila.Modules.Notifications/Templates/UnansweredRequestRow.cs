using NodaTime;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>Yanıtlanmayan talep satırı (brif C10): müşteri "Ad S.", hizmetler ve istenen yerel saat.</summary>
internal sealed record UnansweredRequestRow(string CustomerShortName, string Services, LocalDateTime Start);
