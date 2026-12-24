using NodaTime;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Dikkat işaretlerinin girdisi (dilim-12 § Dikkat işaretleri); günler Europe/Istanbul'dadır.</summary>
internal sealed record AdminBrandSignals
{
    public required string BrandStatus { get; init; }

    public required SubscriptionStatus SubscriptionStatus { get; init; }

    public required LocalDate SignedUpOn { get; init; }

    public int? PastDueDays { get; init; }

    public int? TrialDaysLeft { get; init; }

    public int CreditBalance { get; init; }

    public bool HasAppointments { get; init; }

    public bool HasWorkingHours { get; init; }

    public bool HasServices { get; init; }

    /// <summary>Son oturum etkinliğinin günü; kayıtlı oturum yoksa null.</summary>
    public LocalDate? LastActiveOn { get; init; }

    /// <summary>Son 7 günün randevusu.</summary>
    public int RecentAppointments { get; init; }

    /// <summary>Ondan önceki 4 haftanın toplam randevusu.</summary>
    public int PriorAppointments { get; init; }

    /// <summary>Son 7 günde denenen mesaj (kontör yetersizliği hariç).</summary>
    public int AttemptedMessages { get; init; }

    /// <summary>Son 7 günde iletilemeyen mesaj (kontör yetersizliği hariç).</summary>
    public int FailedMessages { get; init; }
}
