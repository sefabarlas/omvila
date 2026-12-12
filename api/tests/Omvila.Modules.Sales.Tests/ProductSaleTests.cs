using NodaTime;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Tests;

// Kural: dilim-11 kabul kriteri 3, 4, 9, 10; T-175 (5, 7, 8); alan-modeli.md § ProductSale, ProductReturn.
public sealed class ProductSaleTests
{
    private static readonly Guid Brand = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b1");
    private static readonly Guid Kadikoy = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b2");
    private static readonly Guid User = Guid.Parse("0193a8f0-0000-7000-8000-0000000000a1");
    private static readonly Guid Staff = Guid.Parse("0193a8f0-0000-7000-8000-0000000000c1");
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 12, 9, 15);
    private static readonly LocalDate Today = new(2026, 12, 12);

    [Fact]
    public void Criterion3_Record_PricesFromProduct_TotalAndLines()
    {
        var ids = new Ids();
        var shampoo = Product(ids, "Onarıcı şampuan", 42000);
        var mask = Product(ids, "Saç maskesi", 38000);

        var sale = ProductSale.Record(ids, Brand, Kadikoy, null, null, Staff, [(shampoo, 2), (mask, 1)], User, Now).Value;

        sale.Status.ShouldBe(ProductSaleStatus.Recorded);
        sale.TotalMinor.ShouldBe(122000);
        sale.Lines.Select(l => (l.NameSnapshot, l.UnitPriceMinor, l.Quantity)).ShouldBe([("Onarıcı şampuan", 42000L, 2), ("Saç maskesi", 38000L, 1)]);
    }

    [Fact]
    public void Criterion8_PriceChangeAfterSale_DoesNotChangeSale()
    {
        var ids = new Ids();
        var shampoo = Product(ids, "Onarıcı şampuan", 42000);
        var sale = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(shampoo, 1)], User, Now).Value;

        shampoo.Update(new ProductDraft(HasPrice: true, Price: Money.Try(45000))).IsSuccess.ShouldBeTrue();

        sale.Lines[0].UnitPriceMinor.ShouldBe(42000);
        sale.TotalMinor.ShouldBe(42000);
    }

    [Fact]
    public void Criterion4_ArchivedProduct_Is409ProductUnavailable()
    {
        var ids = new Ids();
        var shampoo = Product(ids, "Onarıcı şampuan", 42000);
        shampoo.SetActive(false);

        var recorded = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(shampoo, 1)], User, Now);

        recorded.Error!.Code.ShouldBe(ErrorCodes.ProductUnavailable);
        recorded.Error.Meta!["productId"].ShouldBe(shampoo.Id);
    }

    [Theory]
    [InlineData(0, "lines.quantity")]
    [InlineData(100, "lines.quantity")]
    public void Record_QuantityOutOfRange_Is400(int quantity, string field)
    {
        var ids = new Ids();
        var recorded = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(Product(ids, "Şampuan", 1000), quantity)], User, Now);

        recorded.Error!.Code.ShouldBe(ErrorCodes.ValidationFailed);
        recorded.Error.FieldErrors.Keys.ShouldBe([field]);
    }

    [Fact]
    public void Record_SameProductTwice_Is400()
    {
        var ids = new Ids();
        var shampoo = Product(ids, "Şampuan", 1000);

        ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(shampoo, 1), (shampoo, 2)], User, Now)
            .Error!.FieldErrors.Keys.ShouldBe(["lines"]);
    }

    [Fact]
    public void Criterion10_SoldMovement_NegativeQuantity_ReturnedPositive()
    {
        var ids = new Ids();
        var sale = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(Product(ids, "Şampuan", 1000), 3)], User, Now).Value;

        ProductStockMovement.Sold(ids, Brand, sale, sale.Lines[0], User, Now).Delta.ShouldBe(-3);
        ProductStockMovement.Returned(ids, Brand, sale, sale.Lines[0], 2, User, Now).Delta.ShouldBe(2);
    }

    [Fact]
    public void Criterion9_PartialThenFullReturn_ChangesStatus_AmountIsQuantityTimesUnitPrice()
    {
        var ids = new Ids();
        var sale = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(Product(ids, "Şampuan", 42000), 2)], User, Now).Value;
        var line = sale.Lines[0].Id;

        var first = sale.Return(ids, [(line, 1)], true, " Alerji yaptı ", User, Now).Value;
        first.AmountMinor.ShouldBe(42000);
        first.Reason.ShouldBe("Alerji yaptı");
        sale.Status.ShouldBe(ProductSaleStatus.PartiallyReturned);

        sale.Return(ids, [(line, 1)], false, "Kutusu açılmamış", User, Now).IsSuccess.ShouldBeTrue();
        sale.Status.ShouldBe(ProductSaleStatus.Returned);
        sale.ReturnedMinor.ShouldBe(84000);
    }

    [Fact]
    public void Criterion9_MoreThanRemaining_Is409_MissingReason_Is400()
    {
        var ids = new Ids();
        var sale = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(Product(ids, "Şampuan", 42000), 1)], User, Now).Value;
        var line = sale.Lines[0].Id;

        sale.Return(ids, [(line, 2)], true, "Fazla", User, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        sale.Return(ids, [(line, 1)], true, "  ", User, Now).Error!.FieldErrors.Keys.ShouldBe(["reason"]);
        sale.Return(ids, [], true, "Neden", User, Now).Error!.FieldErrors.Keys.ShouldBe(["lines"]);
        sale.Return(ids, [(Guid.Empty, 1)], true, "Neden", User, Now).Error!.FieldErrors.Keys.ShouldBe(["lines"]);
        sale.Status.ShouldBe(ProductSaleStatus.Recorded);
    }

    [Fact]
    public void Criterion9_Refund_SpreadsOverPayments_InOrder_Cumulative()
    {
        var ids = new Ids();
        var sale = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(Product(ids, "Şampuan", 30000), 2)], User, Now).Value;
        var cash = Payment.RecordProductSale(ids, Brand, Kadikoy, null, sale.Id, PaymentMethod.Cash, new Money(20000, Currency.TRY), User, Now);
        var card = Payment.RecordProductSale(ids, Brand, Kadikoy, null, sale.Id, PaymentMethod.Card, new Money(40000, Currency.TRY), User, Now);
        var line = sale.Lines[0].Id;

        var first = sale.Return(ids, [(line, 1)], true, "Alerji", User, Now).Value;
        first.Refund(ids, [(cash, 20000), (card, 40000)]);

        first.Refunds.Select(r => (r.Method, r.AmountMinor)).ShouldBe([(PaymentMethod.Cash, 20000L), (PaymentMethod.Card, 10000L)]);
        cash.Status.ShouldBe(PaymentStatus.Refunded);
        card.Status.ShouldBe(PaymentStatus.PartiallyRefunded);
        card.RefundedUtc.ShouldBeNull();

        var second = sale.Return(ids, [(line, 1)], true, "Alerji", User, Now).Value;
        second.Refund(ids, [(cash, 20000), (card, 40000)]);

        second.Refunds.Select(r => (r.Method, r.AmountMinor)).ShouldBe([(PaymentMethod.Card, 30000L)]);
        card.Status.ShouldBe(PaymentStatus.Refunded);
        card.RefundedAmountMinor.ShouldBe(40000);
    }

    [Fact]
    public void Criterion9_Refund_CappedAtProductShare_OfCombinedPayment()
    {
        var ids = new Ids();
        var sale = ProductSale.Record(ids, Brand, Kadikoy, null, null, null, [(Product(ids, "Şampuan", 30000), 1)], User, Now).Value;
        var combined = Payment.RecordProductSale(ids, Brand, Kadikoy, null, sale.Id, PaymentMethod.Card, new Money(80000, Currency.TRY), User, Now);
        var returned = sale.Return(ids, [(sale.Lines[0].Id, 1)], true, "Alerji", User, Now).Value;

        returned.Refund(ids, [(combined, 30000)]);

        combined.RefundedAmountMinor.ShouldBe(30000);
        combined.Status.ShouldBe(PaymentStatus.PartiallyRefunded);
    }

    [Fact]
    public void MarkProductReturn_AfterOneShotRefund_Throws()
    {
        var ids = new Ids();
        var payment = Payment.RecordProductSale(ids, Brand, Kadikoy, null, Guid.Empty, PaymentMethod.Cash, new Money(10000, Currency.TRY), User, Now);
        payment.MarkRefunded(new Money(10000, Currency.TRY), Now);

        Should.Throw<DomainException>(() => payment.MarkProductReturn(100));
    }

    [Fact]
    public void Criterion3_ProductSaleCommission_PercentAndReverseOnReturn()
    {
        var ids = new Ids();
        var entry = CommissionEntry.AccrueProductSale(ids, Brand, Kadikoy, Staff, Guid.Empty, new Money(84000, Currency.TRY), 10m, Today, Now);

        entry.Type.ShouldBe(CommissionType.Sale);
        entry.AmountMinor.ShouldBe(8400);
        entry.CustomerPackageId.ShouldBeNull();
        CommissionEntry.SalePercent(null, 5m).ShouldBe(5m);
        CommissionEntry.SalePercent(12m, 5m).ShouldBe(12m);

        var reversed = entry.Reverse(ids, 42000, Today, Now);
        reversed.AmountMinor.ShouldBe(-4200);
        reversed.ProductSaleLineId.ShouldBe(entry.ProductSaleLineId);
    }

    private static Product Product(Ids ids, string name, long priceMinor) =>
        Domain.Product.Create(ids, Brand, new ProductDraft(HasName: true, Name: name, HasPrice: true, Price: Money.Try(priceMinor)), Now).Value;

    private sealed class Ids : IIdGenerator
    {
        private int _next;

        public Guid New() => Guid.Parse($"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _next):D12}");
    }
}
