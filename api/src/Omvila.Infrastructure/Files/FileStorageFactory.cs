using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;

namespace Omvila.Infrastructure.Files;

/// <summary>Depoyu <c>FileStorage:Provider</c> ayarına göre kurar (canli-ortam.md § Kod değişiklikleri).</summary>
internal static class FileStorageFactory
{
    public static IFileStorage Create(IServiceProvider services) =>
        string.Equals(services.GetRequiredService<IOptions<FileStorageOptions>>().Value.Provider, FileStorageOptions.S3Provider, StringComparison.Ordinal)
            ? ActivatorUtilities.CreateInstance<S3FileStorage>(services)
            : ActivatorUtilities.CreateInstance<DiskFileStorage>(services);
}
