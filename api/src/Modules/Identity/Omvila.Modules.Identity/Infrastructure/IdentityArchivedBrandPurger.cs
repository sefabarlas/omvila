using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Security;

namespace Omvila.Modules.Identity.Infrastructure;

/// <summary>
/// Arşivlenen markada Identity'nin payı (kisisel-veri-envanteri.md § 7 E5, O1; ürün sahibi kararı 2026-12-19): markadaki üyelikler
/// (sahip dahil) devre dışı kalır. Başka markada devre dışı olmayan üyeliği ve platform rolü olmayan kullanıcının hesabı "Hesabı sil"
/// yolundan anonimleşir (<see cref="User.Anonymize"/>: ad ve telefon silinir) ve salon oturumları kapanır. Başka markadaki üyelikler
/// markanın bağlamında görünmediği için (RLS) o denetim platform bağlamında yapılır, sonra markanın bağlamına dönülür.
/// Denetim kayıtları kalır.
/// </summary>
internal sealed class IdentityArchivedBrandPurger(IdentityDbContext db, IDbSession session, RefreshTokenService refreshTokens) : IArchivedBrandPurger
{
    public string Name => "Identity";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var memberships = await db.Memberships.Where(m => m.BrandId == brandId).ToListAsync(ct);
        foreach (var membership in memberships.Where(m => m.Status != MembershipStatus.Disabled))
        {
            // Active ve Invited → Disabled geçişi tanımlıdır (MembershipTransitions); başka durum yok.
            if (!membership.Disable().IsSuccess)
            {
                throw new SharedKernel.DomainException("Üyelik devre dışı bırakılamadı.");
            }
        }

        await db.SaveChangesAsync(ct);
        var userIds = memberships.Select(m => m.UserId).Distinct().ToList();

        await session.SetTenantAsync(TenantScope.Platform, ct);
        var users = await db.Users
            .Where(u => userIds.Contains(u.Id) && u.PlatformRole == null && u.IsActive
                && !db.Memberships.Any(m => m.UserId == u.Id && m.BrandId != brandId && m.Status != MembershipStatus.Disabled))
            .ToListAsync(ct);
        foreach (var user in users)
        {
            user.Anonymize();
        }

        await db.SaveChangesAsync(ct);
        foreach (var user in users)
        {
            await refreshTokens.RevokeManageSessionsAsync(user.Id, ct);
        }

        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        return memberships.Count + users.Count;
    }
}
