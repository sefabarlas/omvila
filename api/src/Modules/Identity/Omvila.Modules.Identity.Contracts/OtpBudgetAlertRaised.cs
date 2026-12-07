using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>
/// SMS'i giden bir OTP kodu platform geneli bütçenin uyarı eşiğine veya sınırına ulaştırdı (T-167). Pencere ve düzey başına,
/// pencere süresi içinde en çok bir kez yazılır. Telefon numarası taşımaz; markaya ait değildir.
/// </summary>
/// <param name="Window">Pencere.</param>
/// <param name="Level">Düzey.</param>
/// <param name="Count">Penceredeki gönderilmiş kod sayısı (bu kod dahil).</param>
/// <param name="Limit">Pencerenin sınırı.</param>
/// <param name="OccurredUtc">Alarm anı.</param>
public sealed record OtpBudgetAlertRaised(OtpBudgetWindow Window, OtpBudgetLevel Level, int Count, int Limit, Instant OccurredUtc) : IIntegrationEvent;
