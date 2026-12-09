using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Npgsql;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Scheduling.Infrastructure;
using Omvila.SharedKernel;
using Omvila.TestKit;
using static Omvila.Modules.Scheduling.IntegrationTests.AvailabilityData;

namespace Omvila.Modules.Scheduling.IntegrationTests;

// Kural: dilim-07-tekrar-randevu.md § Olağan aralık (ziyaret = Completed randevunun şube yerel günü; aynı gündeki birden çok
// randevu tek ziyarettir), kabul kriteri 2.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class VisitDaysTests(PostgresFixture db) : IAsyncLifetime
{
    private ServiceProvider _services = null!;
    private AvailabilityData _data = null!;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        _services = CreateServices(db);
        _data = await SeedAsync(db, _services, Ct);
    }

    public async ValueTask DisposeAsync() => await _services.DisposeAsync();

    [Fact]
    public async Task CompletedVisits_AreDistinctLocalDays_NewestFirst_LimitedToCount()
    {
        var burcu = Guid.Parse("0193a8f0-0000-7000-8000-00000000cd01");
        var can = Guid.Parse("0193a8f0-0000-7000-8000-00000000cd02");
        var days = new[] { new LocalDate(2026, 9, 1), new LocalDate(2026, 9, 29), new LocalDate(2026, 10, 27), new LocalDate(2026, 11, 24) };
        foreach (var day in days)
        {
            await AddAsync(burcu, At(day, 11, 0), AppointmentStatus.Completed);
        }

        // Aynı gün ikinci tamamlanan randevu tek ziyarettir; 00:30 İstanbul UTC'de önceki gündür, şube günü sayılır.
        await AddAsync(burcu, At(days[3], 15, 0), AppointmentStatus.Completed);
        await AddAsync(burcu, At(new LocalDate(2026, 11, 25), 0, 30), AppointmentStatus.Completed);

        // Tamamlanmamış randevular ziyaret değildir.
        await AddAsync(burcu, At(new LocalDate(2026, 8, 4), 11, 0), AppointmentStatus.NoShow);
        await AddAsync(burcu, At(new LocalDate(2026, 8, 11), 11, 0), AppointmentStatus.Cancelled);
        await AddAsync(burcu, At(new LocalDate(2026, 12, 1), 11, 0), AppointmentStatus.Confirmed);
        await AddAsync(can, At(new LocalDate(2026, 10, 6), 11, 0), AppointmentStatus.Completed);

        var result = await QueryAsync([burcu, can, Guid.Parse("0193a8f0-0000-7000-8000-00000000cd03")], count: 4);

        result.Keys.ShouldBe([burcu, can], ignoreOrder: true, "ziyareti olmayan kart sonuçta yer almaz");
        result[burcu].ShouldBe([new LocalDate(2026, 11, 25), days[3], days[2], days[1]]);
        result[can].ShouldBe([new LocalDate(2026, 10, 6)]);
    }

    [Fact]
    public async Task OtherBrandsAppointments_AreNotReturned()
    {
        var card = Guid.Parse("0193a8f0-0000-7000-8000-00000000cd11");
        await AddAsync(card, At(new LocalDate(2026, 10, 6), 11, 0), AppointmentStatus.Completed);

        var otherBrand = Guid.Parse("0193a8f0-0000-7000-8000-00000000cd99");
        var result = await _data.InBrandAsync(
            sp => sp.GetRequiredService<IAppointmentQueries>().GetRecentVisitDaysAsync(otherBrand, [card], 5, Ct), Ct);

        result.ShouldBeEmpty();
    }

    [Fact]
    public async Task LastVisit_IsNewestCompleted_WithServicesAndStaff()
    {
        var card = Guid.Parse("0193a8f0-0000-7000-8000-00000000cd21");
        await AddAsync(card, At(new LocalDate(2026, 9, 1), 11, 0), AppointmentStatus.Completed);
        var last = await AddAsync(card, At(new LocalDate(2026, 10, 6), 11, 0), AppointmentStatus.Completed);
        await AddAsync(card, At(new LocalDate(2026, 11, 10), 11, 0), AppointmentStatus.NoShow);

        var visits = await _data.InBrandAsync(
            sp => sp.GetRequiredService<IAppointmentQueries>().GetLastVisitsAsync(_data.BrandId, [card, Guid.Parse("0193a8f0-0000-7000-8000-00000000cd22")], Ct), Ct);

        var visit = visits.ShouldHaveSingleItem().Value;
        visit.AppointmentId.ShouldBe(last);
        visit.BranchId.ShouldBe(_data.Merkez);
        visit.ServiceNames.ShouldBe(["Saç kesimi"]);
        visit.StaffIds.ShouldBe([_data.Defne]);
    }

    private Task<IReadOnlyDictionary<Guid, IReadOnlyList<LocalDate>>> QueryAsync(IReadOnlyCollection<Guid> cards, int count) =>
        _data.InBrandAsync(sp => sp.GetRequiredService<IAppointmentQueries>().GetRecentVisitDaysAsync(_data.BrandId, cards, count, Ct), Ct);

    private async Task<Guid> AddAsync(Guid brandCustomerId, Instant start, AppointmentStatus status)
    {
        var id = await _data.InBrandAsync(
            async sp =>
            {
                var context = sp.GetRequiredService<SchedulingDbContext>();
                var ids = sp.GetRequiredService<IIdGenerator>();
                var offer = new ItemOffer(
                    _data.Haircut, _data.Defne, "Saç kesimi", Money.Try(45_000), Money.Zero(Currency.TRY), 0, 0, [new PlannedStage("Saç kesimi", 45, true)]);
                var appointment = Appointment.Create(
                    new NewAppointment(_data.BrandId, _data.Merkez, ids.New(), brandCustomerId, AppointmentChannel.Phone, null, null, null, null, null),
                    AppointmentPlanner.Plan(start, [offer]).Value,
                    ids,
                    start - Duration.FromDays(3));
                context.Appointments.Add(appointment);
                await context.SaveChangesAsync(Ct);
                return appointment.Id;
            },
            Ct,
            commit: true);

        if (status != AppointmentStatus.Confirmed)
        {
            // Durum geçişlerinin kendisi alan testlerinde; burada yalnız okuma sınanır.
            await using var connection = await db.OpenMigratorConnectionAsync(Ct);
            await using var command = new NpgsqlCommand(status == AppointmentStatus.Cancelled
                    ? $"UPDATE scheduling.appointments SET status = 'Cancelled', cancelled_utc = now(), cancelled_by = 'Salon', cancellation_reason = 'CustomerRequested' WHERE id = '{id}'"
                    : $"UPDATE scheduling.appointments SET status = '{status}' WHERE id = '{id}'", connection);
            await command.ExecuteNonQueryAsync(Ct);
        }

        return id;
    }
}
