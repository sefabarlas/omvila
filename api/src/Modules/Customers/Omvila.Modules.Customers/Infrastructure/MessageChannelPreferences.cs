using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Customers.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Infrastructure;

/// <summary>Kanal tercihi defteri (K3; <see cref="IMessageChannelPreferences"/>).</summary>
internal sealed class MessageChannelPreferences(CustomersDbContext db, IIdGenerator ids) : IMessageChannelPreferences
{
    public async Task<bool> PrefersSmsAsync(Guid brandId, string phoneE164, CancellationToken ct)
    {
        var latest = await (from r in db.ConsentRecords.AsNoTracking()
                            join c in db.Customers.AsNoTracking() on r.CustomerId equals c.Id
                            where r.BrandId == brandId && c.PhoneE164 == phoneE164 && r.ConsentType == ConsentKind.WhatsAppMessages
                            orderby r.OccurredUtc descending, r.Id descending
                            select (bool?)r.IsGranted).FirstOrDefaultAsync(ct);
        return latest == false;
    }

    public async Task<IReadOnlyDictionary<Guid, bool>> LatestAsync(Guid customerId, IReadOnlyCollection<Guid> brandIds, CancellationToken ct)
    {
        var rows = await db.ConsentRecords.AsNoTracking()
            .Where(c => c.CustomerId == customerId && c.BrandId != null && brandIds.Contains(c.BrandId.Value) && c.ConsentType == ConsentKind.WhatsAppMessages)
            .Select(c => new { BrandId = c.BrandId!.Value, c.IsGranted, c.OccurredUtc, c.Id })
            .ToListAsync(ct);
        return rows.GroupBy(r => r.BrandId).ToDictionary(
            g => g.Key, g => g.OrderByDescending(r => r.OccurredUtc).ThenByDescending(r => r.Id).First().IsGranted);
    }

    // Kural: alan-modeli.md § ConsentRecord (yalnız eklenir); sözleşme meUpdateMessageChannel, PublicAppointmentCreate.messageChannel
    public async Task RecordAsync(MessageChannelChoice choice, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(choice);
        var records = await db.ConsentRecords.AsNoTracking()
            .Where(c => c.CustomerId == choice.CustomerId && c.BrandId == choice.BrandId
                && (c.ConsentType == ConsentKind.WhatsAppMessages || c.ConsentType == ConsentKind.PrivacyNoticeAcknowledged))
            .OrderByDescending(c => c.OccurredUtc).ThenByDescending(c => c.Id)
            .Select(c => new { c.ConsentType, c.IsGranted, c.DocumentVersion })
            .ToListAsync(ct);
        var current = records.FirstOrDefault(c => c.ConsentType == ConsentKind.WhatsAppMessages);
        if (current is not null && current.IsGranted == choice.WhatsApp)
        {
            return;
        }

        var version = string.IsNullOrWhiteSpace(choice.DocumentVersion)
            ? records.FirstOrDefault(c => c.ConsentType == ConsentKind.PrivacyNoticeAcknowledged)?.DocumentVersion ?? string.Empty
            : choice.DocumentVersion.Trim();
        db.ConsentRecords.Add(ConsentRecord.Create(
            ids.New(), choice.CustomerId, choice.BrandId, ConsentKind.WhatsAppMessages, choice.WhatsApp, version,
            Enum.Parse<ConsentSource>(choice.Channel.ToString()), choice.IpAddress, choice.OccurredUtc));
        await db.SaveChangesAsync(ct);
    }
}
