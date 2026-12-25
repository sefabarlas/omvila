using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Infrastructure;

/// <summary><see cref="IPlatformAppointmentStats"/>: platform okuma servisi (ADR-0006); başka bağlamda çağrı programlama hatasıdır.</summary>
internal sealed class PlatformAppointmentStats(SchedulingDbContext db, ITenantContext tenant, ITenantQueries tenants) : IPlatformAppointmentStats
{
    public async Task<IReadOnlyDictionary<Guid, PlatformAppointmentCount>> CountAsync(
        Instant from, Instant to, IReadOnlyCollection<Guid>? brandIds, CancellationToken ct)
    {
        RequirePlatformScope();
        var query = db.Appointments.AsNoTracking()
            .Where(a => a.StartUtc >= from && a.StartUtc < to && a.Status != AppointmentStatus.Draft && a.Status != AppointmentStatus.Cancelled);
        if (brandIds is not null)
        {
            query = query.Where(a => brandIds.Contains(a.BrandId));
        }

        return await query
            .GroupBy(a => a.BrandId)
            .Select(g => new { BrandId = g.Key, Total = g.Count(), Online = g.Count(a => a.Channel == AppointmentChannel.Online) })
            .ToDictionaryAsync(g => g.BrandId, g => new PlatformAppointmentCount(g.Total, g.Online), ct);
    }

    public async Task<IReadOnlySet<Guid>> GetBrandsWithOnlineAppointmentAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct)
    {
        RequirePlatformScope();
        return (await db.Appointments.AsNoTracking()
                .Where(a => brandIds.Contains(a.BrandId) && a.Channel == AppointmentChannel.Online && a.Status != AppointmentStatus.Draft)
                .Select(a => a.BrandId)
                .Distinct()
                .ToListAsync(ct))
            .ToHashSet();
    }

    public async Task<IReadOnlySet<Guid>> GetBrandsWithAppointmentAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct)
    {
        RequirePlatformScope();
        return (await db.Appointments.AsNoTracking()
                .Where(a => brandIds.Contains(a.BrandId) && a.Status != AppointmentStatus.Draft)
                .Select(a => a.BrandId)
                .Distinct()
                .ToListAsync(ct))
            .ToHashSet();
    }

    public async Task<PlatformFirstAppointments> GetFirstAppointmentsAsync(Guid brandId, CancellationToken ct)
    {
        RequirePlatformScope();
        var created = db.Appointments.AsNoTracking().Where(a => a.BrandId == brandId && a.Status != AppointmentStatus.Draft);
        var first = await created.MinAsync(a => (Instant?)a.CreatedUtc, ct);
        var online = first is null
            ? null
            : await created.Where(a => a.Channel == AppointmentChannel.Online).MinAsync(a => (Instant?)a.CreatedUtc, ct);
        return new PlatformFirstAppointments(first, online);
    }

    public async Task<PlatformOpenAppointments> CountOpenAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        RequirePlatformScope();
        var upcoming = await db.Appointments.CountAsync(a => a.BrandId == brandId && a.Status == AppointmentStatus.Confirmed && a.StartUtc > now, ct);
        var pending = await db.Appointments.CountAsync(a => a.BrandId == brandId && a.Status == AppointmentStatus.PendingApproval, ct);
        return new PlatformOpenAppointments(upcoming, pending);
    }

    public async Task<int> CountUnmarkedSinceAsync(Guid brandId, Instant suspendedUtc, Instant now, CancellationToken ct)
    {
        RequirePlatformScope();
        if (await tenants.GetAppointmentSettingsAsync(brandId, ct) is not { } settings)
        {
            return 0;
        }

        var from = suspendedUtc - Duration.FromMinutes(settings.NoShowAfterMinutes);
        return await db.Appointments.CountAsync(
            a => a.BrandId == brandId && a.Status == AppointmentStatus.Confirmed && a.CheckedInUtc == null && a.StartUtc >= from && a.StartUtc <= now, ct);
    }

    private void RequirePlatformScope()
    {
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform okuma servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }
    }
}
