using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Files;

namespace Omvila.Infrastructure.Tests;

// Kural: depo ayarla seçilir (FileStorage:Provider = Disk | S3; varsayılan Disk); canli-ortam.md § Kod değişiklikleri.
public sealed class FileStorageOptionsTests
{
    [Fact]
    public void Provider_DefaultsToDisk_AndNeedsRootPath()
    {
        var options = new FileStorageOptions();

        options.Provider.ShouldBe(FileStorageOptions.DiskProvider);
        options.IsValid().ShouldBeFalse();
        options.RootPath = "App_Data/files";
        options.IsValid().ShouldBeTrue();
    }

    [Fact]
    public void IsValid_S3WithCustomRegion_IsAcceptedWithoutRootPath()
    {
        S3().IsValid().ShouldBeTrue();
    }

    [Theory]
    [InlineData("ServiceUrl")]
    [InlineData("Region")]
    [InlineData("Bucket")]
    [InlineData("AccessKey")]
    [InlineData("SecretKey")]
    public void IsValid_S3MissingSetting_IsRejected(string missing)
    {
        var options = S3();
        switch (missing)
        {
            case "ServiceUrl": options.S3.ServiceUrl = null; break;
            case "Region": options.S3.Region = string.Empty; break;
            case "Bucket": options.S3.Bucket = " "; break;
            case "AccessKey": options.S3.AccessKey = string.Empty; break;
            default: options.S3.SecretKey = string.Empty; break;
        }

        options.IsValid().ShouldBeFalse();
    }

    [Fact]
    public void IsValid_S3NonHttpEndpoint_IsRejected()
    {
        var options = S3();
        options.S3.ServiceUrl = new Uri("ftp://depo.example.test/");

        options.IsValid().ShouldBeFalse();
    }

    [Fact]
    public void IsValid_UnknownProvider_IsRejected()
    {
        var options = S3();
        options.Provider = "s3";

        options.IsValid().ShouldBeFalse();
    }

    [Theory]
    [InlineData(FileStorageOptions.DiskProvider, typeof(DiskFileStorage))]
    [InlineData(FileStorageOptions.S3Provider, typeof(S3FileStorage))]
    public void Factory_PicksStorageByProvider(string provider, Type expected)
    {
        var options = S3();
        options.Provider = provider;
        options.RootPath = "App_Data/files";
        using var services = new ServiceCollection().AddSingleton(Options.Create(options)).BuildServiceProvider();

        var storage = FileStorageFactory.Create(services);

        storage.ShouldBeOfType(expected);
        (storage as IDisposable)?.Dispose();
    }

    private static FileStorageOptions S3() => new()
    {
        Provider = FileStorageOptions.S3Provider,
        S3 = new S3StorageOptions
        {
            ServiceUrl = new Uri("https://depo.example.test/"),
            Region = "tr-ist-1",
            Bucket = "omvila-prod-files",
            AccessKey = "anahtar",
            SecretKey = "gizli",
        },
    };
}
