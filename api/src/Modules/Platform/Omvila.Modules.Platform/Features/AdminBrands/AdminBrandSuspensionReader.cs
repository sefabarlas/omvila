using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>
/// Marka detayının askı bilgisi (T-189). Askıya alan, bildirim seçimi ve iç neden denetim kaydından okunur (yalnız orada durur);
/// kayıt bulunamazsa null döner. Randevu sayıları Scheduling'den gelir.
/// </summary>
internal sealed class AdminBrandSuspensionReader(PlatformDbContext db, IPlatformAppointmentStats appointments, IUserNameDirectory users)
{
    public async Task<AdminBrandDetail.SuspensionCard> ReadAsync(Guid brandId, BrandSuspensionInfo suspension, Instant now, CancellationToken ct)
    {
        // Askı ve denetim kaydı aynı transaction'da yazılır; süren askının kaydı, askı anından sonraki ilk marka güncellemesidir.
        var entry = await db.AuditLogs.AsNoTracking()
            .Where(l => l.BrandId == brandId && l.EntityType == "Brand" && l.Action == AuditAction.Update && l.OccurredUtc >= suspension.SuspendedUtc
                && l.ActorType == AuditActorType.PlatformUser)
            .OrderBy(l => l.Id)
            .FirstOrDefaultAsync(ct);
        string? name = null;
        if (entry?.ActorId is { } actorId)
        {
            name = (await users.GetAsync([actorId], ct)).GetValueOrDefault(actorId)?.FullName;
        }

        bool? noticeGiven = null;
        string? reason = null;
        if (entry?.Changes is { } json)
        {
            using var changes = JsonDocument.Parse(json);
            if (changes.RootElement.TryGetProperty("noticeGiven", out var notice) && notice.ValueKind is JsonValueKind.True or JsonValueKind.False)
            {
                noticeGiven = notice.GetBoolean();
            }

            reason = changes.RootElement.TryGetProperty("reason", out var text) ? text.GetString() : null;
        }

        return new AdminBrandDetail.SuspensionCard(
            suspension.SuspendedUtc,
            string.IsNullOrEmpty(name) ? null : name,
            noticeGiven,
            suspension.MessageToBrand,
            reason,
            await appointments.CountUnmarkedSinceAsync(brandId, suspension.SuspendedUtc, now, ct));
    }

    public async Task<AdminBrandDetail.SuspensionImpactCard> ImpactAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var open = await appointments.CountOpenAsync(brandId, now, ct);
        return new AdminBrandDetail.SuspensionImpactCard(open.Upcoming, open.Pending);
    }
}
