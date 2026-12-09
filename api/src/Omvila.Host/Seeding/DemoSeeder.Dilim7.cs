using NodaTime;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Scheduling.DemoData;
using Omvila.SharedKernel;

namespace Omvila.Host.Seeding;

/// <summary>
/// Dilim 7 demo verisi (C1, tekrar zamanı listesi): <see cref="DemoDataSet.RebookCustomers"/> için geçmiş ziyaretler. Ziyaretler
/// tamamlanmış randevulardır (Kart tahsilatı ve hizmet primiyle; kasa günü etkilenmez), yaklaşan randevu yazılmaz. Olağan aralık
/// sonra marka geneli geri doldurmayla hesaplanır.
/// </summary>
internal sealed partial class DemoSeeder
{
    private async Task<int> AddRebookHistoryAsync(Guid brandId, List<SeededStaff> staff, List<SeededService> services, DateTimeZone zone, CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var today = now.InZone(zone).Date;
        var written = 0;
        for (var i = 0; i < DemoDataSet.RebookCustomers.Count; i++)
        {
            var seed = DemoDataSet.RebookCustomers[i];
            var member = staff.Single(s => string.Equals(s.Name, seed.Staff, StringComparison.Ordinal));
            var service = services.Single(s => string.Equals(s.Name, seed.Service, StringComparison.Ordinal));
            var card = await customers.EnsureBrandCustomerAsync(
                new EnsureBrandCustomerRequest(
                    brandId, DemoDataSet.CustomerPhone(DemoDataSet.Customers.Count + i), seed.Name, CustomerSource.Panel, PhoneVerified: false),
                ct);
            for (var visit = seed.Visits - 1; visit >= 0; visit--)
            {
                var date = WorkingDay(member, today.PlusDays(-(seed.LastVisitDaysAgo + (visit * seed.IntervalDays))));
                var hours = member.Hours.Where(h => h.Day == date.DayOfWeek).OrderBy(h => h.Start).ToList();
                var start = date.At(hours[0].Start.PlusMinutes(FirstSlotOffsetMinutes)).InZoneLeniently(zone).ToInstant();
                var result = await scheduling.AddAsync(
                    new DemoAppointment(brandId, member.BranchId, card.CustomerId, card.BrandCustomerId, start, service.Id, member.Id, DemoAppointmentOutcome.Completed),
                    now,
                    ct);
                List<CompletionPaymentLine> lines = result.CollectedMinor > 0
                    ? [new(CollectedPaymentMethod.Card, new Money(result.CollectedMinor, result.Currency))]
                    : [];
                await sales.RecordCompletionAsync(
                    new AppointmentCompletionRequest(
                        brandId, member.BranchId, card.BrandCustomerId, result.Id, result.Currency, lines,
                        [new CompletedItem(result.ItemId, service.Id, member.Id, result.ItemAmountMinor, null)],
                        result.RetainedDepositMinor, result.LocalDate, CollectedByUserId: null),
                    null,
                    result.EndUtc,
                    ct);
                written++;
            }
        }

        return written;
    }

    /// <summary>Personelin çalışmadığı gün (pazar) bir gün öne alınır.</summary>
    private static LocalDate WorkingDay(SeededStaff member, LocalDate date)
    {
        while (!member.Hours.Any(h => h.Day == date.DayOfWeek))
        {
            date = date.PlusDays(-1);
        }

        return date;
    }
}
