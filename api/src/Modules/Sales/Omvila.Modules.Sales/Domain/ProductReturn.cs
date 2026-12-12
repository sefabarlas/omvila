using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>Ürün iadesi: tutar, stoka geri eklendi mi, neden; satırları iade edilen adetler.</summary>
internal sealed class ProductReturn
{
    private readonly List<ProductReturnLine> _lines = [];
    private readonly List<ProductReturnRefund> _refunds = [];

    private ProductReturn()
    {
    }

    internal ProductReturn(Guid id, Guid brandId, Guid branchId, Guid productSaleId, bool restock, string reason, Guid? userId, Instant now)
    {
        Id = id;
        BrandId = brandId;
        BranchId = branchId;
        ProductSaleId = productSaleId;
        Restock = restock;
        Reason = reason;
        ByUserId = userId;
        ReturnedUtc = now;
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid BranchId { get; private set; }

    public Guid ProductSaleId { get; private set; }

    public long AmountMinor { get; private set; }

    public bool Restock { get; private set; }

    public string Reason { get; private set; } = string.Empty;

    public Guid? ByUserId { get; private set; }

    public Instant ReturnedUtc { get; private set; }

    public IReadOnlyList<ProductReturnLine> Lines => _lines;

    /// <summary>İadenin tahsilatlara dağılımı (nakit iade o günün beklenen nakdinden düşer).</summary>
    public IReadOnlyList<ProductReturnRefund> Refunds => _refunds;

    /// <summary>
    /// İade tutarını satışın tahsilatlarına sırayla dağıtır: her tahsilattan en çok, ürün satışına tahsis edilen payın henüz iade edilmemiş
    /// kısmı düşülür. Tahsilatlar "Salon iade etti" olarak birikimli işaretlenir.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 9; sözleşme manageReturnProducts
    internal void Refund(IIdGenerator ids, IReadOnlyList<(Payment Payment, long ProductShareMinor)> payments)
    {
        var left = AmountMinor;
        foreach (var (payment, share) in payments)
        {
            var take = Math.Min(left, share - payment.RefundedAmountMinor);
            if (take <= 0)
            {
                continue;
            }

            payment.MarkProductReturn(take);
            _refunds.Add(new ProductReturnRefund(ids.New(), BrandId, Id, payment.Id, payment.Method, take));
            left -= take;
        }

        if (left > 0)
        {
            throw new DomainException("İade tutarı satışın tahsilatlarını aşamaz.");
        }
    }

    internal void AddLine(Guid id, ProductSaleLine line, int quantity)
    {
        _lines.Add(new ProductReturnLine(id, BrandId, Id, line.Id, quantity));
        AmountMinor += line.UnitPriceMinor * quantity;
    }
}
