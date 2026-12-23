using System.Text.Json.Serialization;
using NodaTime;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Sözleşme AdminBrandSessionPage ("Etkinlik" sekmesi).</summary>
internal sealed record AdminBrandSessionPage(
    IReadOnlyList<AdminBrandSessionPage.Session> Items,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? NextCursor,
    IReadOnlyList<AdminBrandSessionPage.Device> Devices)
{
    /// <summary>Sözleşme AdminBrandSession.</summary>
    internal sealed record Session(
        Guid Id,
        string FullName,
        string Role,
        string Client,
        Instant SignedInUtc,
        Instant LastActiveUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? ClosedUtc);

    /// <summary>Sözleşme AdminBrandDevice.</summary>
    internal sealed record Device(string FullName, string Platform, string AppVersion, Instant LastSeenUtc);
}
