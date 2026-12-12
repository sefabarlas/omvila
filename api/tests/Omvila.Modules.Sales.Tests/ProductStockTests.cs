using NodaTime;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Tests;

// Kural: dilim-11 kabul kriteri 1, 2, 6, 7, 8, 10; alan-modeli.md § Product, ProductStockMovement, StockCount; sureler-ve-ayarlar.md
// § Ürün satışı ve stok (ProductDefaultLowStockThreshold, ProductMaxMovementQuantity).
public sealed class ProductStockTests
{
    private static readonly Guid Brand = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b1");
    private static readonly Guid Kadikoy = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b2");
    private static readonly Guid User = Guid.Parse("0193a8f0-0000-7000-8000-0000000000a1");
    private static readonly Guid ProductId = Guid.Parse("0193a8f0-0000-7000-8000-0000000000e1");
    private static readonly Guid OtherProductId = Guid.Parse("0193a8f0-0000-7000-8000-0000000000e2");
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 12, 9, 15);

    [Fact]
    public void Criterion1_Create_TrimsFields_DefaultThreshold_Active()
    {
        var product = Create(new ProductDraft(HasName: true, Name: "  Onarıcı şampuan 250 ml ", HasManufacturer: true, Manufacturer: " ",
            HasBarcode: true, Barcode: "8690000000011", HasPrice: true, Price: Money.Try(42000)));

        product.Name.ShouldBe("Onarıcı şampuan 250 ml");
        product.Manufacturer.ShouldBeNull();
        product.Barcode.ShouldBe("8690000000011");
        product.Price.ShouldBe(Money.Try(42000));
        product.LowStockThreshold.ShouldBe(PlatformDefaults.ProductDefaultLowStockThreshold);
        product.SaleCommissionPercentOverride.ShouldBeNull();
        product.IsActive.ShouldBeTrue();
    }

    [Theory]
    [InlineData("", 42000, null, 3, "name")]
    [InlineData("Şampuan", 0, null, 3, "price")]
    [InlineData("Şampuan", 42000, 101, 3, "saleCommissionPercent")]
    [InlineData("Şampuan", 42000, null, -1, "lowStockThreshold")]
    public void Criterion1_InvalidFields_Are400(string name, long priceMinor, int? percent, int threshold, string field)
    {
        var created = Product.Create(new Ids(), Brand, new ProductDraft(
            HasName: true, Name: name, HasPrice: true, Price: Money.Try(priceMinor), HasSaleCommissionPercent: true, SaleCommissionPercent: percent,
            LowStockThreshold: threshold), Now);

        created.IsSuccess.ShouldBeFalse();
        created.Error!.Code.ShouldBe(ErrorCodes.ValidationFailed);
        created.Error.FieldErrors.Keys.ShouldBe([field]);
    }

    [Fact]
    public void Update_OnlyGivenFields_NullClears_ArchiveAndRestore()
    {
        var product = Create(new ProductDraft(HasName: true, Name: "Saç maskesi", HasManufacturer: true, Manufacturer: "Kerasil",
            HasPrice: true, Price: Money.Try(38000), HasSaleCommissionPercent: true, SaleCommissionPercent: 10m));

        product.Update(new ProductDraft(HasManufacturer: true, Manufacturer: null, HasPrice: true, Price: Money.Try(40000))).IsSuccess.ShouldBeTrue();

        product.Name.ShouldBe("Saç maskesi");
        product.Manufacturer.ShouldBeNull();
        product.PriceMinor.ShouldBe(40000);
        product.SaleCommissionPercentOverride.ShouldBe(10m);
        product.SetActive(false);
        product.IsActive.ShouldBeFalse();
        product.SetActive(true);
        product.IsActive.ShouldBeTrue();
    }

    [Theory]
    [InlineData("Received", 6, 6)]
    [InlineData("Consumed", 1, -1)]
    [InlineData("Damaged", 2, -2)]
    public void Criterion2_ManualMovement_Sign(string kindName, int quantity, int delta)
    {
        var kind = Enum.Parse<ProductStockMovementKind>(kindName);
        var movement = ProductStockMovement.Manual(new Ids(), Brand, ProductId, Kadikoy, kind, quantity, " Salonda kullanıldı ", User, Now);

        movement.IsSuccess.ShouldBeTrue();
        movement.Value.Delta.ShouldBe(delta);
        movement.Value.Kind.ShouldBe(kind);
        movement.Value.Note.ShouldBe("Salonda kullanıldı");
    }

    [Theory]
    [InlineData("Received", 0, "quantity")]
    [InlineData("Received", PlatformDefaults.ProductMaxMovementQuantity + 1, "quantity")]
    [InlineData("Sold", 1, "kind")]
    [InlineData("Counted", 1, "kind")]
    public void Criterion2_ManualMovement_Invalid_Is400(string kindName, int quantity, string field)
    {
        var kind = Enum.Parse<ProductStockMovementKind>(kindName);
        var movement = ProductStockMovement.Manual(new Ids(), Brand, ProductId, Kadikoy, kind, quantity, null, User, Now);

        movement.IsSuccess.ShouldBeFalse();
        movement.Error!.FieldErrors.Keys.ShouldBe([field]);
    }

    [Theory]
    [InlineData(10, 3, "InStock")]
    [InlineData(3, 3, "Low")]
    [InlineData(1, 3, "Low")]
    [InlineData(0, 3, "Out")]
    [InlineData(-1, 3, "Out")]
    [InlineData(1, 0, "InStock")]
    public void Criterion6And7_StockStatus(int stock, int threshold, string expected) =>
        Product.StatusFor(stock, threshold).ToString().ShouldBe(expected);

    [Fact]
    public void Criterion8_Count_LinesKeepExpectedAndCounted()
    {
        var first = ProductId;
        var second = OtherProductId;

        var count = StockCount.Record(new Ids(), Brand, Kadikoy, [(first, 15, 14), (second, 4, 4)], " Ay sonu ", User, Now);

        count.IsSuccess.ShouldBeTrue();
        count.Value.Note.ShouldBe("Ay sonu");
        count.Value.Lines.Select(l => l.Delta).ShouldBe([-1, 0]);
        count.Value.Lines.Select(l => l.ExpectedQuantity).ShouldBe([15, 4]);
    }

    [Fact]
    public void Criterion8_Count_DuplicateOrNegative_Is400()
    {
        var product = ProductId;

        StockCount.Record(new Ids(), Brand, Kadikoy, [(product, 1, 1), (product, 1, 2)], null, User, Now).Error!.FieldErrors.Keys.ShouldBe(["lines"]);
        StockCount.Record(new Ids(), Brand, Kadikoy, [(product, 1, -1)], null, User, Now).Error!.FieldErrors.Keys.ShouldBe(["lines.countedQuantity"]);
        StockCount.Record(new Ids(), Brand, Kadikoy, [], null, User, Now).Error!.FieldErrors.Keys.ShouldBe(["lines"]);
    }

    private static Product Create(ProductDraft draft)
    {
        var created = Product.Create(new Ids(), Brand, draft, Now);
        created.IsSuccess.ShouldBeTrue();
        return created.Value;
    }

    private sealed class Ids : IIdGenerator
    {
        private int _next;

        public Guid New() => Guid.Parse($"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _next):D12}");
    }
}
