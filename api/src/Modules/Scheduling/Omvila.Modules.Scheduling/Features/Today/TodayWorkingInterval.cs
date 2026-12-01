using NodaTime;

namespace Omvila.Modules.Scheduling.Features.Today;

/// <summary>Sözleşme TodayWorkingInterval ("ÇALIŞMA 10–20"); UTC, gösterim şubenin saat diliminde.</summary>
internal sealed record TodayWorkingInterval(Instant StartUtc, Instant EndUtc);
