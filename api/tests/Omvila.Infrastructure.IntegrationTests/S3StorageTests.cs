namespace Omvila.Infrastructure.IntegrationTests;

/// <summary>S3 testleri tek depo kapsayıcısını paylaşır; yalnız bu koleksiyondan bir test çalışınca başlar.</summary>
[CollectionDefinition(Name)]
public sealed class S3StorageTests : ICollectionFixture<S3StorageFixture>
{
    public const string Name = "s3";
}
