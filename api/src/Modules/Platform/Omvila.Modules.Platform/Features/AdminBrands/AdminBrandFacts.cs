using NodaTime;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Marka satırı, aboneliği, planı, kontörü ve bu ayki randevusu (Genel bakış, Markalar ve marka detayının ortak girdisi).</summary>
internal sealed record AdminBrandFacts(
    PlatformBrandRow Brand,
    Subscription Subscription,
    Plan Plan,
    int CreditBalance,
    PlatformAppointmentCount Month,
    int? TrialDaysLeft,
    int? PastDueDays,
    LocalDate? ReadOnlyOn);
