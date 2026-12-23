using NodaTime;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Marka detayı "Etkinlik" sekmesi (sözleşme adminListBrandSessions; dilim-12 KK2): oturumlar Identity'den, cihazlar Notifications'tan.</summary>
internal sealed class AdminBrandActivityReader(
    IBrandSessionDirectory sessions, IPlatformDeviceVersions devices, IUserNameDirectory names, IClock clock)
{
    // Kural: sözleşme adminListBrandSessions — gösterim penceresi (ayar değil, ekran tanımı).
    private const int WindowDays = 30;

    public async Task<Result<AdminBrandSessionPage>> ListAsync(Guid brandId, int? limit, string? cursor, CancellationToken ct)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (limit is < 1 or > 100)
        {
            errors["limit"] = ["out_of_range"];
        }

        Guid? before = null;
        if (cursor is not null)
        {
            if (Guid.TryParseExact(cursor, "N", out var id))
            {
                before = id;
            }
            else
            {
                errors["cursor"] = ["invalid_format"];
            }
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        var since = clock.GetCurrentInstant() - Duration.FromDays(WindowDays);
        var take = limit ?? AdminBrandReader.DefaultLimit;
        var rows = await sessions.ListAsync(brandId, since, before, take + 1, ct);
        var page = rows.Take(take).ToList();
        return new AdminBrandSessionPage(
            [.. page.Select(s => new AdminBrandSessionPage.Session(
                s.Id, s.FullName, s.Role, s.IsMobile ? "BusinessApp" : "Web", s.SignedInUtc, s.LastActiveUtc, s.ClosedUtc))],
            rows.Count > take ? page[^1].Id.ToString("N") : null,
            await DevicesAsync(brandId, since, ct));
    }

    private async Task<IReadOnlyList<AdminBrandSessionPage.Device>> DevicesAsync(Guid brandId, Instant since, CancellationToken ct)
    {
        var rows = await devices.ListBrandDevicesAsync(brandId, since, ct);
        if (rows.Count == 0)
        {
            return [];
        }

        var users = await names.GetAsync([.. rows.Select(d => d.UserId).Distinct()], ct);
        return [.. rows.Select(d => new AdminBrandSessionPage.Device(
            users.GetValueOrDefault(d.UserId)?.FullName ?? string.Empty, d.Platform, d.AppVersion, d.LastSeenUtc))];
    }
}
