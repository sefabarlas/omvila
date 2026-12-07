using NodaTime;
using Omvila.Modules.Tenancy.Features.PublicBrand;

namespace Omvila.Modules.Tenancy.Tests;

// Kural: sözleşme PublicBrand.branches (openNow, todayClosesAt, nextOpeningUtc); gece yarısını aşan aralık T-163.
// Şube cuma 18:00–02:00 açık; cuma 27 Kasım 2026.
public sealed class BranchOpeningTests
{
    private static readonly DateTimeZone Istanbul = DateTimeZoneProviders.Tzdb["Europe/Istanbul"];
    private static readonly LocalDate Friday = new(2026, 11, 27);

    private static readonly IReadOnlyList<(IsoDayOfWeek, LocalTime, LocalTime)> Weekly =
        [(IsoDayOfWeek.Friday, new LocalTime(18, 0), new LocalTime(2, 0))];

    private static Instant At(LocalDate date, int hour) => Istanbul.AtStrictly(date.At(new LocalTime(hour, 0))).ToInstant();

    private static (bool OpenNow, LocalTime? TodayClosesAt, Instant? NextOpening) Compute(Instant now) =>
        BranchOpening.Compute(now, Istanbul, Weekly, new Dictionary<LocalDate, IReadOnlyList<(LocalTime Start, LocalTime End)>>());

    [Fact]
    public void FridayEvening_IsOpenUntilTwoAtNight() =>
        Compute(At(Friday, 21)).ShouldBe((true, new LocalTime(2, 0), (Instant?)null));

    [Fact]
    public void SaturdayAfterMidnight_IsStillOpenFromFridaysInterval() =>
        Compute(At(Friday.PlusDays(1), 1)).ShouldBe((true, new LocalTime(2, 0), (Instant?)null));

    [Fact]
    public void SaturdayAfterTheNightEnds_IsClosed_AndNextOpeningIsNextFriday() =>
        Compute(At(Friday.PlusDays(1), 3)).ShouldBe((false, (LocalTime?)null, At(Friday.PlusDays(7), 18)));

    [Fact]
    public void FridayMorning_OpensInTheEvening_AndClosesAtTwoAtNight() =>
        Compute(At(Friday, 9)).ShouldBe((false, new LocalTime(2, 0), At(Friday, 18)));
}
