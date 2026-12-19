using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Identity.Domain;

namespace Omvila.Modules.Identity.Infrastructure;

/// <summary>
/// Arşivlenen markada Identity'nin payı (kisisel-veri-envanteri.md § 7 E5): markadaki üyelikler (sahip dahil) devre dışı kalır.
/// Kullanıcının kendi giriş hesabı OMVILA'nın veri sorumluluğundadır (aydınlatma metni) ve burada silinmez.
/// </summary>
internal sealed class IdentityArchivedBrandPurger(IdentityDbContext db) : IArchivedBrandPurger
{
    public string Name => "Identity";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var memberships = await db.Memberships.Where(m => m.BrandId == brandId && m.Status != MembershipStatus.Disabled).ToListAsync(ct);
        foreach (var membership in memberships)
        {
            // Active ve Invited → Disabled geçişi tanımlıdır (MembershipTransitions); başka durum yok.
            if (!membership.Disable().IsSuccess)
            {
                throw new SharedKernel.DomainException("Üyelik devre dışı bırakılamadı.");
            }
        }

        await db.SaveChangesAsync(ct);
        return memberships.Count;
    }
}
