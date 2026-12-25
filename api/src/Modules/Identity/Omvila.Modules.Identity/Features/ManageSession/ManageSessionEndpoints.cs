using Omvila.Infrastructure.WhatsApp;
using System.Security.Claims;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Infrastructure;
using Omvila.Modules.Identity.Security;
using Omvila.Modules.Integrations.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Features.ManageSession;

/// <summary>
/// Panel açılış özeti (sözleşme manageGetSession). Rol, şube kapsamı ve izinler jetondan değil veritabanındaki üyelikten
/// okunur (T-19): panel menüsü her açılışta güncel yetkiyle kurulur. Üyelik etkin değilse 401.
/// </summary>
internal static class ManageSessionEndpoints
{
    public static void Map(IEndpointRouteBuilder app) =>
        app.MapApiGroup("/api/v1/manage/session", Audiences.Manage)
            .MapGet(string.Empty, GetAsync)
            .WithName("manageGetSession")
            .RequireAuthenticated(Audiences.Manage)
            .AllowWhileSuspended();

    private static async Task<IResult> GetAsync(
        ClaimsPrincipal principal, IdentityDbContext db, ITenantQueries tenants, ISubscriptionQueries subscriptions, ICreditLedger credits, MessageChannels channels,
        ICalendarAvailability calendar, CancellationToken ct)
    {
        if (!Guid.TryParse(principal.FindFirst(OmvilaClaims.Subject)?.Value, out var userId)
            || !Guid.TryParse(principal.FindFirst(OmvilaClaims.MembershipId)?.Value, out var membershipId))
        {
            return Error.Unauthorized().ToProblem();
        }

        var user = await db.Users.AsNoTracking().SingleOrDefaultAsync(u => u.Id == userId && u.IsActive, ct);
        var membership = await db.Memberships.AsNoTracking()
            .SingleOrDefaultAsync(m => m.Id == membershipId && m.UserId == userId && m.Status == MembershipStatus.Active, ct);
        if (user is null || membership is null)
        {
            return Error.Unauthorized().ToProblem();
        }

        // Owner ve boş kapsam = bütün şubeler (sözleşme: boş dizi).
        var allBranches = string.Equals(membership.Role, Roles.Owner, StringComparison.Ordinal) || membership.BranchIds.Length == 0;
        var tenant = await tenants.GetSummaryAsync(membership.BrandId, allBranches ? null : membership.BranchIds, ct);
        var subscription = await subscriptions.GetBannerAsync(membership.BrandId, ct);
        if (tenant is null || subscription is null)
        {
            return Error.Unauthorized().ToProblem();
        }

        var permissions = RolePermissions.ByRole.TryGetValue(membership.Role, out var granted)
            ? granted.Keys.Order(StringComparer.Ordinal).ToArray()
            : [];
        // Kural: roller-yetkiler.md K* (T-162) — personelin iptal ve kapora izni markanın anahtarı açıkken listede.
        if (permissions.Any(p => RolePermissions.IsBrandToggled(membership.Role, p)))
        {
            var toggles = await tenants.GetStaffPermissionsAsync(membership.BrandId, ct);
            permissions = [.. RolePermissions.WithBrandToggles(membership.Role, permissions, toggles)];
        }
        // Kural: sözleşme ManageSession.smsCredits — yalnız settings.manage izni olana; eşik LowCreditThreshold.
        SessionSmsCredits? smsCredits = null;
        if (permissions.Contains(Permissions.Settings.Manage, StringComparer.Ordinal))
        {
            var balance = Math.Max(0, await credits.GetBalanceAsync(membership.BrandId, ct));
            smsCredits = new SessionSmsCredits(balance, balance < PlatformDefaults.LowCreditThreshold);
        }

        var phone = PhoneNumber.TryParse(user.PhoneE164, out var parsed) ? parsed.Masked : string.Empty;

        return TypedResults.Ok(new ManageSessionResponse(
            new SessionUser(user.Id, user.FullName ?? string.Empty, phone, user.SeenHints),
            new SessionBrand(tenant.BrandId, tenant.Name, tenant.Slug, tenant.LogoUrl, tenant.Status),
            new SessionMembership(membership.Role, allBranches ? [] : membership.BranchIds, membership.StaffId),
            permissions,
            [.. tenant.Branches.Select(b => new SessionBranch(b.Id, b.Name))],
            new SessionSubscription(subscription.Status, subscription.TrialEndsOn, subscription.PastDueSince, subscription.ReadOnlyOn),
            smsCredits,
            channels.ForBrand(await tenants.AllowsCustomerWhatsAppAsync(tenant.BrandId, ct)),
            calendar.IsGoogleCalendarEnabled,
            Suspension(tenant.Suspension, membership.Role)));
    }

    // Kural: sözleşme ManageSuspension — "OMVILA'nın notu" yalnız Owner'a döner (K2).
    private static SessionSuspension? Suspension(BrandSuspensionInfo? suspension, string role) =>
        suspension is null
            ? null
            : new SessionSuspension(suspension.SuspendedUtc, string.Equals(role, Roles.Owner, StringComparison.Ordinal) ? suspension.MessageToBrand : null);
}
