using NodaTime;
using Omvila.Modules.Tenancy.Domain;

namespace Omvila.Modules.Tenancy.Tests;

// Kural: T-158 (marka logosu; sözleşme manageUploadBrandLogo, manageDeleteBrandLogo), alan-modeli.md § Brand.LogoUrl.
public sealed class BrandLogoTests
{
    private static readonly Instant Now = Instant.FromUtc(2026, 11, 25, 9, 0);

    [Fact]
    public void SetLogo_StoresAbsoluteUrl_AndReturnsPrevious()
    {
        var brand = NewBrand();
        var first = new Uri("https://api.omvila.com/api/v1/public/brand-logos/0193a8f0000070008000000000000001.png");
        var second = new Uri("https://api.omvila.com/api/v1/public/brand-logos/0193a8f0000070008000000000000002.jpg");

        brand.SetLogo(first).ShouldBeNull();
        brand.LogoUrl.ShouldBe(first.AbsoluteUri);

        brand.SetLogo(second).ShouldBe(first.AbsoluteUri);
        brand.LogoUrl.ShouldBe(second.AbsoluteUri);
    }

    [Fact]
    public void SetLogo_WithRelativeOrTooLongUrl_Throws()
    {
        var brand = NewBrand();

        Should.Throw<ArgumentException>(() => brand.SetLogo(new Uri("/brand-logos/a.png", UriKind.Relative)));
        Should.Throw<ArgumentException>(() => brand.SetLogo(new Uri("https://api.omvila.com/" + new string('a', Brand.LogoUrlMaxLength))));
        brand.LogoUrl.ShouldBeNull();
    }

    [Fact]
    public void RemoveLogo_ClearsUrl_AndReturnsPrevious_WhenNoLogo_ReturnsNull()
    {
        var brand = NewBrand();
        brand.SetLogo(new Uri("https://api.omvila.com/api/v1/public/brand-logos/0193a8f0000070008000000000000001.png"));

        brand.RemoveLogo().ShouldBe("https://api.omvila.com/api/v1/public/brand-logos/0193a8f0000070008000000000000001.png");
        brand.LogoUrl.ShouldBeNull();
        brand.RemoveLogo().ShouldBeNull();
    }

    private static Brand NewBrand() =>
        Brand.Register(Guid.Parse("0193a8f0-0000-7000-8000-00000000000a"), "Kuaför Defne", Slug.Create("kuafor-defne").Value, "hair_salon", "TRY", Now);
}
