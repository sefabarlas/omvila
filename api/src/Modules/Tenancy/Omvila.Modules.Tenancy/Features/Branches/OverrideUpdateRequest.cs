using NodaTime;

namespace Omvila.Modules.Tenancy.Features.Branches;

/// <summary>Sözleşme WorkingHoursOverrideUpdate.</summary>
internal sealed record OverrideUpdateRequest(
    LocalDate? FromDate,
    LocalDate? ToDate,
    string? Kind,
    bool? IsClosed,
    IReadOnlyList<TimeIntervalDto>? Intervals,
    string? Note,
    IReadOnlyList<Guid>? ReplaceIds);
