namespace Omvila.Modules.Sales.Domain;

/// <summary>Ürün iadesinin bir tahsilattan düşülen payı (Kasa'da beklenen nakit ve net tahsilat bu satırlardan, iade anında düşer).</summary>
internal sealed class ProductReturnRefund
{
    private ProductReturnRefund()
    {
    }

    internal ProductReturnRefund(Guid id, Guid brandId, Guid productReturnId, Guid paymentId, PaymentMethod method, long amountMinor)
    {
        Id = id;
        BrandId = brandId;
        ProductReturnId = productReturnId;
        PaymentId = paymentId;
        Method = method;
        AmountMinor = amountMinor;
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid ProductReturnId { get; private set; }

    public Guid PaymentId { get; private set; }

    public PaymentMethod Method { get; private set; }

    public long AmountMinor { get; private set; }
}
