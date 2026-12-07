using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Features.Branches;

/// <summary>Sözleşme WeeklyHours.</summary>
internal sealed record WeeklyHoursDto(IReadOnlyList<WeeklyHoursDayDto>? Days, string? Version = null)
{
    /// <summary>Salt okunur: gece yarısını aşan aralığın ertesi gün en geç bitişi (T-163); istekte okunmaz.</summary>
    public string LatestNextDayEnd { get; } = TimeText.Format(PlatformDefaults.OvernightLatestEnd);
}
