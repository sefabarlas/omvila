using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.Modules.Tenancy.Domain;
using Omvila.Modules.Tenancy.Features.Onboarding;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Infrastructure;

/// <summary>
/// <see cref="IPlatformBrandDirectory"/>: platform okuma servisi (ADR-0006). Admin isteği platform bağlamındadır (RLS bütün
/// markaları gösterir); başka bağlamda çağrı programlama hatasıdır.
/// </summary>
internal sealed class PlatformBrandDirectory(
    TenancyDbContext db, ITenantContext tenant, PublicBookingQueries booking, OnboardingService onboarding, IClock clock, IIdGenerator idGenerator)
    : IPlatformBrandDirectory
{
    public async Task<IReadOnlyList<PlatformBrandRow>> ListAsync(CancellationToken ct)
    {
        RequirePlatformScope();
        var brands = await db.Brands.AsNoTracking().Where(b => b.Status != BrandStatus.Archived).ToListAsync(ct);
        return await RowsAsync(brands, ct);
    }

    public async Task<PlatformBrandProfile?> GetAsync(Guid brandId, CancellationToken ct)
    {
        RequirePlatformScope();
        var brand = await db.Brands.AsNoTracking().SingleOrDefaultAsync(b => b.Id == brandId, ct);
        if (brand is null)
        {
            return null;
        }

        var row = (await RowsAsync([brand], ct))[0];
        var branches = await db.Branches.AsNoTracking()
            .Where(b => b.BrandId == brandId && b.IsActive)
            .OrderBy(b => b.CreatedUtc)
            .Select(b => new BranchSummary(b.Id, b.Name))
            .ToListAsync(ct);
        var suspension = brand is { SuspendedUtc: { } since, MessageToBrand: { } message } ? new BrandSuspensionInfo(since, message) : null;
        return new PlatformBrandProfile(row, branches, booking.BookingPageUrl(brand.Slug), !string.IsNullOrWhiteSpace(brand.Email), suspension);
    }

    public async Task<IReadOnlyList<OnboardingProgress>> GetOnboardingAsync(Guid brandId, CancellationToken ct)
    {
        RequirePlatformScope();
        return [.. (await onboarding.ReadAsync(brandId, ct)).Select(s => new OnboardingProgress(s.Step, s.Done))];
    }

    // Kural: durum-makinesi.md § 10 (Onboarding / Active → Suspended)
    public async Task<Result> SuspendAsync(Guid brandId, string messageToBrand, CancellationToken ct)
    {
        RequirePlatformScope();
        var brand = await db.Brands.SingleOrDefaultAsync(b => b.Id == brandId, ct);
        if (brand is null)
        {
            return Error.NotFound();
        }

        var now = clock.GetCurrentInstant();
        var suspended = brand.Suspend(messageToBrand, now);
        if (!suspended.IsSuccess)
        {
            return suspended;
        }

        db.Suspensions.Add(BrandSuspension.Start(idGenerator.New(), brandId, now));
        await db.SaveChangesAsync(ct);
        return Result.Success();
    }

    // Kural: durum-makinesi.md § 10 (Suspended → askıdan önceki durum)
    public async Task<Result> ReopenAsync(Guid brandId, CancellationToken ct)
    {
        RequirePlatformScope();
        var brand = await db.Brands.SingleOrDefaultAsync(b => b.Id == brandId, ct);
        if (brand is null)
        {
            return Error.NotFound();
        }

        var reopened = brand.Reopen();
        if (!reopened.IsSuccess)
        {
            return reopened;
        }

        if (await db.Suspensions.SingleOrDefaultAsync(s => s.BrandId == brandId && s.EndedUtc == null, ct) is { } open)
        {
            open.End(clock.GetCurrentInstant());
        }

        await db.SaveChangesAsync(ct);
        return Result.Success();
    }

    private async Task<List<PlatformBrandRow>> RowsAsync(List<Brand> brands, CancellationToken ct)
    {
        var ids = brands.Select(b => b.Id).ToList();
        var branches = (await db.Branches.AsNoTracking()
                .Where(b => ids.Contains(b.BrandId) && b.IsActive)
                .OrderBy(b => b.CreatedUtc)
                .Select(b => new { b.BrandId, b.City })
                .ToListAsync(ct))
            .ToLookup(b => b.BrandId);
        var staff = await db.Staff.AsNoTracking()
            .Where(s => ids.Contains(s.BrandId) && s.IsActive)
            .GroupBy(s => s.BrandId)
            .Select(g => new { BrandId = g.Key, Count = g.Count() })
            .ToDictionaryAsync(g => g.BrandId, g => g.Count, ct);
        var deposit = (await db.BankAccounts.AsNoTracking()
                .Where(a => ids.Contains(a.BrandId) && a.IsActive)
                .Select(a => a.BrandId)
                .ToListAsync(ct))
            .ToHashSet();
        var hours = (await db.BranchHours.AsNoTracking()
                .Where(h => ids.Contains(h.BrandId))
                .Select(h => h.BrandId)
                .Distinct()
                .ToListAsync(ct))
            .ToHashSet();
        return [.. brands.Select(b => new PlatformBrandRow(
            b.Id,
            b.Name,
            b.Slug,
            b.IndustryCode,
            b.Status.ToString(),
            branches[b.Id].Select(x => x.City).FirstOrDefault(c => !string.IsNullOrWhiteSpace(c)),
            b.CreatedUtc,
            branches[b.Id].Count(),
            staff.GetValueOrDefault(b.Id),
            deposit.Contains(b.Id),
            hours.Contains(b.Id),
            b.Version))];
    }

    private void RequirePlatformScope()
    {
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform okuma servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }
    }
}
