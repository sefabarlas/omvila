using NodaTime;
using Omvila.Modules.Tenancy.Domain;

namespace Omvila.Modules.Tenancy.Tests;

// Kural: T-165 (salon galerisi; sözleşme manageAddBrandGalleryPhoto, manageReorderBrandGallery, manageDeleteBrandGalleryPhoto),
// sureler-ve-ayarlar.md GalleryMaxPhotos.
public sealed class BrandGalleryTests
{
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 6, 9, 0);

    [Fact]
    public void AddGalleryPhoto_AppendsInOrder()
    {
        var brand = NewBrand();

        brand.AddGalleryPhoto(Id(1), Url(1), maxPhotos: 3).IsSuccess.ShouldBeTrue();
        brand.AddGalleryPhoto(Id(2), Url(2), maxPhotos: 3).IsSuccess.ShouldBeTrue();

        brand.Gallery.Select(p => p.Id).ShouldBe([Id(1), Id(2)]);
        brand.Gallery[1].Url.ShouldBe(Url(2).AbsoluteUri);
    }

    [Fact]
    public void GalleryHasRoom_AndAdd_RespectLimit()
    {
        var brand = NewBrand();
        brand.AddGalleryPhoto(Id(1), Url(1), maxPhotos: 2);
        brand.GalleryHasRoom(2).ShouldBeTrue();
        brand.AddGalleryPhoto(Id(2), Url(2), maxPhotos: 2);

        brand.GalleryHasRoom(2).ShouldBeFalse();
        var result = brand.AddGalleryPhoto(Id(3), Url(3), maxPhotos: 2);

        result.IsSuccess.ShouldBeFalse();
        result.Error!.FieldErrors["photo"].ShouldBe(["limit_reached"]);
        brand.Gallery.Count.ShouldBe(2);
    }

    [Fact]
    public void AddGalleryPhoto_WithRelativeOrTooLongUrl_Throws()
    {
        var brand = NewBrand();

        Should.Throw<ArgumentException>(() => brand.AddGalleryPhoto(Id(1), new Uri("/gallery-photos/a.jpg", UriKind.Relative), 10));
        Should.Throw<ArgumentException>(() => brand.AddGalleryPhoto(Id(1), new Uri("https://api.omvila.com/" + new string('a', Brand.LogoUrlMaxLength)), 10));
        brand.Gallery.ShouldBeEmpty();
    }

    [Fact]
    public void RemoveGalleryPhoto_ReturnsUrl_UnknownReturnsNull()
    {
        var brand = WithPhotos(3);

        brand.RemoveGalleryPhoto(Id(2)).ShouldBe(Url(2).AbsoluteUri);
        brand.Gallery.Select(p => p.Id).ShouldBe([Id(1), Id(3)]);
        brand.RemoveGalleryPhoto(Id(2)).ShouldBeNull();
    }

    [Fact]
    public void ReorderGallery_AppliesNewOrder()
    {
        var brand = WithPhotos(3);

        brand.ReorderGallery([Id(3), Id(1), Id(2)]).IsSuccess.ShouldBeTrue();

        brand.Gallery.Select(p => p.Id).ShouldBe([Id(3), Id(1), Id(2)]);
        brand.Gallery[0].Url.ShouldBe(Url(3).AbsoluteUri);
    }

    public static TheoryData<Guid[]> InvalidOrders() => new()
    {
        { [Id(1), Id(2)] },
        { [Id(1), Id(2), Id(3), Id(4)] },
        { [Id(1), Id(1), Id(2)] },
        { [Id(1), Id(2), Id(9)] },
    };

    [Theory]
    [MemberData(nameof(InvalidOrders))]
    public void ReorderGallery_NotAPermutation_IsInvalid_AndLeavesOrder(Guid[] ids)
    {
        var brand = WithPhotos(3);

        var result = brand.ReorderGallery(ids);

        result.IsSuccess.ShouldBeFalse();
        result.Error!.FieldErrors["photoIds"].ShouldBe(["invalid"]);
        brand.Gallery.Select(p => p.Id).ShouldBe([Id(1), Id(2), Id(3)]);
    }

    private static Brand WithPhotos(int count)
    {
        var brand = NewBrand();
        for (var i = 1; i <= count; i++)
        {
            brand.AddGalleryPhoto(Id(i), Url(i), maxPhotos: 10);
        }

        return brand;
    }

    private static Guid Id(int n) => Guid.Parse($"0193a8f0-0000-7000-8000-{n:D12}");

    private static Uri Url(int n) => new($"https://api.omvila.com/api/v1/public/gallery-photos/{Id(n):N}.jpg");

    private static Brand NewBrand() =>
        Brand.Register(Guid.Parse("0193a8f0-0000-7000-8000-00000000000a"), "Kuaför Defne", Slug.Create("kuafor-defne").Value, "hair_salon", "TRY", Now);
}
