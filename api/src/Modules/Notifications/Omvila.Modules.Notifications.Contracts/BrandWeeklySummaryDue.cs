using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Markanın haftalık özet e-postası zamanı geldi (pazartesi 09:00, markanın saat dilimi; brif C9, T-146). Sayılar gönderimde
/// hesaplanır; işleyici aynı hafta için bir kez gönderir.
/// </summary>
/// <param name="BrandId">Marka.</param>
/// <param name="WeekStart">Özetlenen haftanın pazartesisi (yerel gün).</param>
/// <param name="TimeZoneId">Markanın saat dilimi.</param>
public sealed record BrandWeeklySummaryDue(Guid BrandId, LocalDate WeekStart, string TimeZoneId) : IIntegrationEvent;
