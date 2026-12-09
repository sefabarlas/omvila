using System.Buffers.Text;
using System.Globalization;
using System.Text;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Customers.Domain;
using Omvila.Modules.Customers.Infrastructure;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Features.Rebook;

/// <summary>
/// Tekrar zamanı listesi ve "Arandı" (dilim-07-tekrar-randevu.md; sözleşme manageListRebookDueCustomers, manageMarkCustomerCalled).
/// Adaylar kart sütunlarından (olağan aralık, son ziyaret, "Arandı") bellekte süzülür; yaklaşan randevu, son ziyaretin şubesi,
/// hizmetleri ve personeli Scheduling.Contracts'tan toplu okunur. Kapsamı bütün şubeler olmayan çağıran (şube yöneticisi) yalnız
/// son ziyareti kendi şubelerinde olan müşterileri görür. Telefonu olmayan kart (kapıda sıra) aranamayacağı için listede yoktur.
/// </summary>
internal sealed class RebookDueReader(
    CustomersDbContext db, IAppointmentQueries appointments, ITenantQueries tenants, IClock clock)
{
    public const int DefaultLimit = 50;
    public const int MaxLimit = 100;
    private const string CursorPrefix = "o:";

    public async Task<Result<RebookDueList>> ListAsync(Guid brandId, int? limit, string? cursor, BranchScope scope, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(scope);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var take = limit ?? DefaultLimit;
        if (take is < 1 or > MaxLimit)
        {
            errors["limit"] = ["out_of_range"];
        }

        var offset = 0;
        if (cursor is not null && !TryDecode(cursor, out offset))
        {
            errors["cursor"] = ["invalid_format"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        var now = clock.GetCurrentInstant();
        var today = now.InZone(await ZoneAsync(brandId, ct)).Date;
        var due = await DueAsync(brandId, scope, now, today, ct);
        var page = due.Skip(offset).Take(take).ToList();
        var staffIds = page.SelectMany(d => d.Visit.StaffIds).Distinct().ToList();
        var staff = staffIds.Count == 0 ? new Dictionary<Guid, StaffCard>() : await tenants.GetStaffCardsAsync(brandId, staffIds, ct);
        var items = page.Select(d => new RebookDueCustomer(
                d.Card.Id,
                d.Card.FullName,
                d.Card.PhoneE164,
                d.Card.VisitCount,
                d.Card.LastVisitOn,
                d.Card.Interval,
                RebookDue.OverdueDays(d.Card.Interval, d.Card.LastVisitOn, today),
                d.Visit.ServiceNames,
                [.. d.Visit.StaffIds.Where(staff.ContainsKey).Select(id => staff[id].FullName)]))
            .ToList();
        var next = offset + take < due.Count ? Encode(offset + take) : null;
        return new RebookDueList(items, next, due.Count);
    }

    /// <summary>"Arandı": kart markada, etkin ve (kapsamlı çağıranda) son ziyareti kapsamdaki şubede olmalı; yoksa 404.</summary>
    public async Task<Result> MarkCalledAsync(Guid brandId, Guid brandCustomerId, BranchScope scope, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(scope);
        var card = await db.BrandCustomers.SingleOrDefaultAsync(
            b => b.Id == brandCustomerId && b.BrandId == brandId && b.MergedIntoId == null && b.AnonymizedUtc == null, ct);
        if (card is null)
        {
            return Error.NotFound();
        }

        if (!scope.All)
        {
            var visits = await appointments.GetLastVisitsAsync(brandId, [card.Id], ct);
            if (!visits.TryGetValue(card.Id, out var visit) || !scope.Includes(visit.BranchId))
            {
                return Error.NotFound();
            }
        }

        card.MarkRebookCalled(userId, clock.GetCurrentInstant());
        await db.SaveChangesAsync(ct);
        return Result.Success();
    }

    // Kural: dilim-07-tekrar-randevu.md § Tekrar zamanı (giriş koşulları ve sıra)
    private async Task<List<(Candidate Card, CustomerLastVisit Visit)>> DueAsync(
        Guid brandId, BranchScope scope, Instant now, LocalDate today, CancellationToken ct)
    {
        var candidates = (await (
                from b in db.BrandCustomers.AsNoTracking()
                join c in db.Customers.AsNoTracking() on b.CustomerId equals c.Id
                where b.BrandId == brandId && b.MergedIntoId == null && b.AnonymizedUtc == null && !b.IsBlocked
                    && b.UsualVisitIntervalDays != null && b.LastVisitOn != null && c.PhoneE164 != null
                select new { b.Id, Name = b.DisplayName ?? c.FullName, c.PhoneE164, b.VisitCount, b.LastVisitOn, b.UsualVisitIntervalDays, b.RebookCalledUtc })
                .ToListAsync(ct))
            .Where(r => RebookDue.IsOverdue(r.UsualVisitIntervalDays!.Value, r.LastVisitOn!.Value, today) && !RebookDue.IsSnoozed(r.RebookCalledUtc, now))
            .Select(r => new Candidate(r.Id, r.Name, r.PhoneE164!, r.VisitCount, r.LastVisitOn!.Value, r.UsualVisitIntervalDays!.Value))
            .ToList();
        if (candidates.Count == 0)
        {
            return [];
        }

        var ids = candidates.Select(c => c.Id).ToList();
        var upcoming = await appointments.GetNextAppointmentsAsync(brandId, ids, now, ct);
        var visits = await appointments.GetLastVisitsAsync(brandId, ids, ct);
        return [.. candidates
            .Where(c => !upcoming.ContainsKey(c.Id) && visits.TryGetValue(c.Id, out var visit) && scope.Includes(visit.BranchId))
            .Select(c => (Card: c, Visit: visits[c.Id]))
            .OrderByDescending(x => (decimal)Period.DaysBetween(x.Card.LastVisitOn, today) / x.Card.Interval)
            .ThenBy(x => x.Card.LastVisitOn)
            .ThenBy(x => x.Card.Id)];
    }

    private async Task<DateTimeZone> ZoneAsync(Guid brandId, CancellationToken ct)
    {
        var settings = await tenants.GetCustomerSettingsAsync(brandId, ct);
        return DateTimeZoneProviders.Tzdb.GetZoneOrNull(settings?.TimeZoneId ?? PlatformDefaults.DefaultTimeZoneId)
            ?? DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId];
    }

    private static string Encode(int offset) =>
        Base64Url.EncodeToString(Encoding.UTF8.GetBytes(CursorPrefix + offset.ToString(CultureInfo.InvariantCulture)));

    private static bool TryDecode(string text, out int offset)
    {
        offset = 0;
        if (string.IsNullOrEmpty(text) || !Base64Url.IsValid(text))
        {
            return false;
        }

        var decoded = Encoding.UTF8.GetString(Base64Url.DecodeFromChars(text));
        return decoded.StartsWith(CursorPrefix, StringComparison.Ordinal)
            && int.TryParse(decoded.AsSpan(CursorPrefix.Length), NumberStyles.None, CultureInfo.InvariantCulture, out offset);
    }

    private sealed record Candidate(Guid Id, string FullName, string PhoneE164, int VisitCount, LocalDate LastVisitOn, int Interval);
}
