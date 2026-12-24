using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Security;

/// <summary>
/// <see cref="IBrandSessionDirectory"/>: oturum = yenileme jetonu ailesi. Giriş anı ailenin UUID v7 damgasıdır; ailenin ilk jetonu
/// silinmiş olsa da (ExpiredCredentialRetentionDays) doğru kalır. Son etkinlik ailenin en yeni jetonunun anıdır.
/// </summary>
internal sealed class BrandSessions(IdentityDbContext db, ITenantContext tenant, IClock clock) : IBrandSessionDirectory
{
    public async Task<IReadOnlyList<BrandSessionInfo>> ListAsync(Guid brandId, Instant activeSinceUtc, Guid? before, int limit, CancellationToken ct)
    {
        RequirePlatformScope();

        var rows = await db.Database.SqlQuery<SessionRow>($"""
            SELECT t.family_id, u.full_name, m.role, bool_or(t.client_type = 'Mobile') AS is_mobile,
                   max(t.created_utc) AS last_active_utc, max(t.expires_utc) AS expires_utc, min(t.revoked_utc) AS revoked_utc
            FROM identity.user_memberships m
            JOIN identity.refresh_tokens t ON t.membership_id = m.id
            JOIN identity.users u ON u.id = m.user_id
            WHERE m.brand_id = {brandId} AND t.audience = {RefreshToken.ManageAudience} AND t.created_utc >= {activeSinceUtc}
              AND ({before}::uuid IS NULL OR t.family_id < {before}::uuid)
            GROUP BY t.family_id, u.full_name, m.role
            ORDER BY t.family_id DESC
            LIMIT {limit}
            """).ToListAsync(ct);
        var now = clock.GetCurrentInstant();
        return [.. rows.Select(r => new BrandSessionInfo(
            r.FamilyId, r.FullName ?? string.Empty, r.Role, r.IsMobile, SignedInAt(r.FamilyId), r.LastActiveUtc,
            r.RevokedUtc ?? (r.ExpiresUtc <= now ? r.ExpiresUtc : null)))];
    }

    public async Task<IReadOnlyDictionary<Guid, Instant>> GetLastActivityAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct)
    {
        RequirePlatformScope();
        return await (from m in db.Memberships.AsNoTracking()
                      join t in db.RefreshTokens.AsNoTracking() on m.Id equals t.MembershipId
                      where brandIds.Contains(m.BrandId) && t.Audience == RefreshToken.ManageAudience
                      group t.CreatedUtc by m.BrandId into g
                      select new { BrandId = g.Key, Last = g.Max() }).ToDictionaryAsync(g => g.BrandId, g => g.Last, ct);
    }

    private void RequirePlatformScope()
    {
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform okuma servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }
    }

    // UUID v7: ilk 48 bit Unix milisaniyesidir (UuidV7IdGenerator).
    private static Instant SignedInAt(Guid familyId)
    {
        Span<byte> bytes = stackalloc byte[16];
        familyId.TryWriteBytes(bytes, bigEndian: true, out _);
        return Instant.FromUnixTimeMilliseconds((long)(System.Buffers.Binary.BinaryPrimitives.ReadUInt64BigEndian(bytes) >> 16));
    }

    private sealed record SessionRow(
        Guid FamilyId, string? FullName, string Role, bool IsMobile, Instant LastActiveUtc, Instant ExpiresUtc, Instant? RevokedUtc);
}
