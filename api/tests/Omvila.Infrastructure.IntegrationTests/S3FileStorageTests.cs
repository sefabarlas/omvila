using Amazon.S3;
using Amazon.S3.Model;

namespace Omvila.Infrastructure.IntegrationTests;

[Collection(S3StorageTests.Name)]
[Trait("Category", "Integration")]
public sealed class S3FileStorageTests(S3StorageFixture s3)
{
    private static readonly byte[] Png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3, 4];

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Kaydedilen_dosya_ayni_anahtar_ve_icerikle_okunur()
    {
        using var storage = s3.CreateStorage();
        var id = Guid.Parse("01938a4e-7c1d-7000-8000-000000000001");

        var key = await storage.SaveAsync("brand-logos", id, ".png", new MemoryStream(Png), Ct);

        key.ShouldBe($"brand-logos/{id:N}.png");
        (await ReadAllAsync(storage, key)).ShouldBe(Png);
        using var client = s3.CreateClient();
        var metadata = await client.GetObjectMetadataAsync(S3StorageFixture.Bucket, key, Ct);
        metadata.Headers.ContentType.ShouldBe("image/png");
    }

    [Fact]
    public async Task Geri_sarilamayan_akis_da_kaydedilir()
    {
        using var storage = s3.CreateStorage();
        var content = new byte[200_000];
        content.AsSpan().Fill(7);

        var key = await storage.SaveAsync("payment-notices", Guid.Parse("01938a4e-7c1d-7000-8000-000000000002"), ".pdf", new ForwardOnlyStream(content), Ct);

        (await ReadAllAsync(storage, key)).ShouldBe(content);
    }

    [Fact]
    public async Task Olmayan_veya_gecersiz_anahtar_null_doner()
    {
        using var storage = s3.CreateStorage();

        (await storage.OpenReadAsync($"brand-logos/{Guid.Parse("01938a4e-7c1d-7000-8000-0000000000ff"):N}.png", Ct)).ShouldBeNull();
        (await storage.OpenReadAsync("../brand-logos/x.png", Ct)).ShouldBeNull();
        (await storage.OpenReadAsync("brand-logos/a/b.png", Ct)).ShouldBeNull();
        (await storage.OpenReadAsync("brand-logos/noext", Ct)).ShouldBeNull();
    }

    [Fact]
    public async Task Gecersiz_alan_veya_uzanti_reddedilir()
    {
        using var storage = s3.CreateStorage();
        var id = Guid.Parse("01938a4e-7c1d-7000-8000-000000000003");

        await Should.ThrowAsync<ArgumentException>(() => storage.SaveAsync("../x", id, ".png", new MemoryStream(Png), Ct));
        await Should.ThrowAsync<ArgumentException>(() => storage.SaveAsync("brand-logos", id, "png", new MemoryStream(Png), Ct));
    }

    [Fact]
    public async Task Silme_guncel_nesneyi_kaldirir_ve_tekrar_silme_hata_vermez()
    {
        using var storage = s3.CreateStorage();
        var key = await storage.SaveAsync("gallery-photos", Guid.Parse("01938a4e-7c1d-7000-8000-000000000004"), ".jpg", new MemoryStream(Png), Ct);

        await storage.DeleteAsync(key, Ct);
        await storage.DeleteAsync(key, Ct);
        await storage.DeleteAsync("../gallery-photos/x.jpg", Ct);

        (await storage.OpenReadAsync(key, Ct)).ShouldBeNull();
        using var client = s3.CreateClient();
        var listed = await client.ListObjectsV2Async(new ListObjectsV2Request { BucketName = S3StorageFixture.Bucket, Prefix = key }, Ct);
        (listed.S3Objects ?? []).ShouldBeEmpty();

        // Sürümlemeli kovada silme işareti kalır; eski sürümü sağlayıcının yaşam döngüsü kuralı temizler (canli-ortam.md § 1).
        var versions = await client.ListVersionsAsync(new ListVersionsRequest { BucketName = S3StorageFixture.Bucket, Prefix = key }, Ct);
        versions.Versions.ShouldContain(v => v.IsDeleteMarker == true && v.IsLatest == true);
    }

    [Fact]
    public async Task Imza_bolgesi_yanlissa_depo_istegi_reddeder()
    {
        using var storage = s3.CreateStorage(region: "us-east-1");

        await Should.ThrowAsync<AmazonS3Exception>(
            () => storage.SaveAsync("brand-logos", Guid.Parse("01938a4e-7c1d-7000-8000-000000000005"), ".png", new MemoryStream(Png), Ct));
    }

    private static async Task<byte[]> ReadAllAsync(Omvila.Infrastructure.Files.S3FileStorage storage, string key)
    {
        await using var stream = await storage.OpenReadAsync(key, Ct);
        stream.ShouldNotBeNull();
        using var buffer = new MemoryStream();
        await stream.CopyToAsync(buffer, Ct);
        return buffer.ToArray();
    }

    /// <summary>Boyu bilinmeyen, geri sarılamayan akış (çok parçalı form akışı gibi).</summary>
    private sealed class ForwardOnlyStream(byte[] data) : MemoryStream(data, writable: false)
    {
        public override bool CanSeek => false;
    }
}
