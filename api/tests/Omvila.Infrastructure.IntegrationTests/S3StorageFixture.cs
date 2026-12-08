using Amazon.Runtime;
using Amazon.S3;
using Amazon.S3.Model;
using DotNet.Testcontainers.Builders;
using DotNet.Testcontainers.Containers;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Files;

namespace Omvila.Infrastructure.IntegrationTests;

/// <summary>
/// Yerel S3 uyumlu depo (VersityGW; kök docker-compose.yml'daki `s3` ile aynı imaj). Bölge AWS dışı bir ad (<c>tr-ist-1</c>): imza
/// bölgesi yanlışsa depo isteği reddeder. Kova sürümlemeli açılır (canlıdaki <c>omvila-prod-files</c> gibi).
/// </summary>
public sealed class S3StorageFixture : IAsyncLifetime
{
    public const string Region = "tr-ist-1";
    public const string Bucket = "omvila-test-files";
    private const string Image = "versity/versitygw:v1.12.0";
    private const int Port = 7070;

    // Yalnız geçici test kapsayıcısının anahtarları; gerçek bir hesaba ait değil.
    private const string AccessKey = "omvila-test";
    private const string SecretKey = "omvila-test-secret";

    private readonly IContainer _container = new ContainerBuilder(Image)
        .WithEnvironment("ROOT_ACCESS_KEY", AccessKey)
        .WithEnvironment("ROOT_SECRET_KEY", SecretKey)
        .WithEnvironment("VGW_REGION", Region)
        .WithTmpfsMount("/data")
        .WithTmpfsMount("/versions")
        .WithCommand("posix", "--versioning-dir", "/versions", "/data")
        .WithPortBinding(Port, assignRandomHostPort: true)
        .WithWaitStrategy(Wait.ForUnixContainer().UntilMessageIsLogged("service listening"))
        .Build();

    public FileStorageOptions Options(string region = Region) => new()
    {
        Provider = FileStorageOptions.S3Provider,
        S3 = new S3StorageOptions
        {
            ServiceUrl = new Uri($"http://{_container.Hostname}:{_container.GetMappedPublicPort(Port)}"),
            Region = region,
            Bucket = Bucket,
            AccessKey = AccessKey,
            SecretKey = SecretKey,
            ForcePathStyle = true,
        },
    };

    internal S3FileStorage CreateStorage(string region = Region) => new(Microsoft.Extensions.Options.Options.Create(Options(region)));

    /// <summary>Doğrulama için doğrudan istemci (sürümler, meta veri).</summary>
    public AmazonS3Client CreateClient()
    {
        var s3 = Options().S3;
        return new AmazonS3Client(
            new BasicAWSCredentials(s3.AccessKey, s3.SecretKey),
            new AmazonS3Config
            {
                ServiceURL = s3.ServiceUrl!.AbsoluteUri,
                AuthenticationRegion = s3.Region,
                ForcePathStyle = true,
                RequestChecksumCalculation = RequestChecksumCalculation.WHEN_REQUIRED,
                ResponseChecksumValidation = ResponseChecksumValidation.WHEN_REQUIRED,
            });
    }

    public async ValueTask InitializeAsync()
    {
        await _container.StartAsync();
        using var client = CreateClient();
        await client.PutBucketAsync(new PutBucketRequest { BucketName = Bucket, BucketRegionName = Region });
        await client.PutBucketVersioningAsync(new PutBucketVersioningRequest
        {
            BucketName = Bucket,
            VersioningConfig = new S3BucketVersioningConfig { Status = VersionStatus.Enabled },
        });
    }

    public ValueTask DisposeAsync() => _container.DisposeAsync();
}
