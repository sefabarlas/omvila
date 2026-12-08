using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Customers.Contracts;

namespace Omvila.Modules.Reviews.Infrastructure;

/// <summary>
/// Müşteri birleştirme ve KVKK silmesinde Reviews'ın payı (sözleşme manageMergeCustomers: değerlendirmeler hedefe taşınır; T-92).
/// Silmede ve saklama süresi dolunca değerlendirme anonim karta bağlı kalır; yorum ve salonun yanıtı (metin, zaman, yanıtlayan)
/// boşalır, puan kalır (ürün sahibi kararı 2026-12-08, T-169 E3).
/// </summary>
internal sealed class CustomerReviewsParticipant(ReviewsDbContext db) : ICustomerMergeParticipant, ICustomerErasureParticipant
{
    public async Task MergeAsync(CustomerMerge merge, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(merge);
        await db.Reviews
            .Where(r => r.BrandId == merge.BrandId && r.BrandCustomerId == merge.SourceBrandCustomerId)
            .ExecuteUpdateAsync(s => s.SetProperty(r => r.BrandCustomerId, merge.TargetBrandCustomerId), ct);
    }

    public Task<CustomerErasureFootprint> GetFootprintAsync(Guid brandId, Guid brandCustomerId, Instant now, CancellationToken ct) =>
        Task.FromResult(CustomerErasureFootprint.None);

    // Yanıt metni ile yanıt zamanı birlikte boş olur (ck_reviews_reply); yanıt bütünüyle kalkar.
    public async Task EraseAsync(CustomerErasure erasure, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(erasure);
        await db.Reviews
            .Where(r => r.BrandId == erasure.BrandId && r.BrandCustomerId == erasure.BrandCustomerId)
            .ExecuteUpdateAsync(
                s => s.SetProperty(r => r.Comment, (string?)null)
                    .SetProperty(r => r.ReplyText, (string?)null)
                    .SetProperty(r => r.RepliedUtc, (Instant?)null)
                    .SetProperty(r => r.RepliedByUserId, (Guid?)null)
                    .SetProperty(r => r.RepliedByName, (string?)null),
                ct);
    }
}
