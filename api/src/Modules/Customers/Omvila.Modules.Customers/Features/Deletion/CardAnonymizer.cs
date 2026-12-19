using NodaTime;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Customers.Domain;
using Omvila.Modules.Customers.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Features.Deletion;

/// <summary>
/// Sistemin kart anonimleştirmesi (guvenlik-kvkk.md § Anonimleştirme): kart yeni anonim global kişiye bağlanır, katılımcı modüller
/// (<see cref="ICustomerErasureParticipant"/>) yaklaşan kayıtları kapatır ve serbest metinleri boşaltır. <c>ApplyRetention</c> ve
/// arşivlenen marka (<see cref="Infrastructure.CustomersArchivedBrandPurger"/>) kullanır; denetim kaydını çağıran yazar.
/// </summary>
internal sealed class CardAnonymizer(CustomersDbContext db, IEnumerable<ICustomerErasureParticipant> participants, IIdGenerator ids)
{
    public async Task<CustomerErasureFootprint> FootprintAsync(Guid brandId, Guid brandCustomerId, Instant now, CancellationToken ct)
    {
        var total = CustomerErasureFootprint.None;
        foreach (var participant in participants)
        {
            total = total.Add(await participant.GetFootprintAsync(brandId, brandCustomerId, now, ct));
        }

        return total;
    }

    // Kural: guvenlik-kvkk.md § Anonimleştirme
    public async Task AnonymizeAsync(BrandCustomer card, Instant now, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(card);
        var anonymous = Customer.CreateAnonymous(ids.New(), now);
        db.Customers.Add(anonymous);
        var merged = card.MergedIntoId is not null;
        var result = merged ? card.AnonymizeMergedSource(anonymous.Id, now) : card.Anonymize(anonymous.Id, now);
        if (!result.IsSuccess)
        {
            throw new DomainException("Kart anonimleştirilemedi.");
        }

        await db.SaveChangesAsync(ct);
        if (merged)
        {
            // Birleştirmede işlem satırları hedef karta taşındı; katılımcıların bu kartta işi yok.
            return;
        }

        var erasure = new CustomerErasure(card.BrandId, card.Id, anonymous.Id, UserId: null, now);
        foreach (var participant in participants)
        {
            await participant.EraseAsync(erasure, ct);
        }
    }
}
