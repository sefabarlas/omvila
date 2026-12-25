using System.Security.Claims;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Infrastructure;
using Omvila.Modules.Identity.Security;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Features.ManageAuth;

/// <summary>
/// OMVILA İşletme "Hesabı sil" (sözleşme manageRequestAccountDeletionOtp, manageDeleteAccount; R1, T-179). Kod oturumdaki kullanıcının
/// kendi numarasına gider (amaç AccountDeletion). Sahip olmayan kullanıcı doğru kodla hesabını siler: üyelik kapanır, salon oturumları
/// ve uygulama cihazları silinir, platform rolü yoksa giriş kaydı anonimleşir. Personel kaydı ve iş kayıtları salona aittir, değişmez.
/// Sahip bu uçla silemez (409 last_owner_required); işletmeyi kapatma talebi gönderir.
/// </summary>
internal static partial class ManageAccountDeletionEndpoints
{
    public static void Map(IEndpointRouteBuilder app)
    {
        var group = app.MapApiGroup("/api/v1/manage/me/account/deletion", Audiences.Manage);

        // Sınırlar giriş koduyla aynıdır: telefon başına OtpService'te, IP başına giriş politikasıyla birlikte sayılır.
        group.MapPost("/otp", RequestOtpAsync).WithName("manageRequestAccountDeletionOtp").RequireAuthenticated(Audiences.Manage)
            .RequireRateLimiting(ManageAuthEndpoints.OtpRateLimitPolicy).AllowWhileSuspended();
        group.MapPost(string.Empty, DeleteAsync).WithName("manageDeleteAccount").RequireAuthenticated(Audiences.Manage).AllowWhileSuspended();
    }

    private static async Task<IResult> RequestOtpAsync(
        ClaimsPrincipal principal, IdentityDbContext db, OtpService otp, MessageChannels channels, CancellationToken ct)
    {
        if (await CurrentAsync(principal, db, ct) is not { } current || !PhoneNumber.TryParse(current.User.PhoneE164, out var phone))
        {
            return Error.Unauthorized().ToProblem();
        }

        var issued = await otp.RequestAsync(phone, OtpPurpose.AccountDeletion, ct);
        return issued.ToHttp(i => TypedResults.Json(
            new OtpChallengeResponse(i.OtpId, i.ExpiresInSeconds, i.ResendAfterSeconds, i.PhoneMasked, channels.CodeChannel, channels.CodeSmsFallback),
            statusCode: StatusCodes.Status202Accepted));
    }

    // Kural: guvenlik-kvkk.md § Haklar ve işleyiş (Silme, salon kullanıcısı); sözleşme manageDeleteAccount
    private static async Task<IResult> DeleteAsync(
        AccountDeletionConfirm body,
        HttpContext http,
        IdentityDbContext db,
        OtpService otp,
        IUserAppDataEraser appData,
        RefreshTokenService refreshTokens,
        IAuditLog audit,
        IClock clock,
        CancellationToken ct)
    {
        if (await CurrentAsync(http.User, db, ct) is not { } current)
        {
            return Error.Unauthorized().ToProblem();
        }

        if (body.OtpId is null)
        {
            return Error.Validation("otpId", "required").ToProblem();
        }

        if (body.Code is null || !SixDigits().IsMatch(body.Code))
        {
            return Error.Validation("code", "invalid_format").ToProblem();
        }

        var verified = await otp.VerifyAsync(body.OtpId.Value, body.Code, OtpPurpose.AccountDeletion, ct);
        if (!verified.IsSuccess)
        {
            return verified.Error.ToProblem();
        }

        // Kod başka bir numaraya gönderilmişse (başka kullanıcının kodu) bu hesabı silmez.
        if (!string.Equals(verified.Value.PhoneE164, current.User.PhoneE164, StringComparison.Ordinal))
        {
            return Error.Unprocessable(ErrorCodes.OtpInvalid).ToProblem();
        }

        var (user, membership) = current;
        if (string.Equals(membership.Role, Roles.Owner, StringComparison.Ordinal))
        {
            return Error.Conflict(ErrorCodes.LastOwnerRequired).ToProblem();
        }

        var disabled = membership.Disable();
        if (!disabled.IsSuccess)
        {
            return disabled.Error.ToProblem();
        }

        var anonymized = user.PlatformRole is null;
        if (anonymized)
        {
            user.Anonymize();
        }

        await db.SaveChangesAsync(ct);
        await appData.EraseAsync(membership.BrandId, user.Id, ct);
        await refreshTokens.RevokeManageSessionsAsync(user.Id, ct);
        await audit.WriteAsync(AuditOf(membership, user.Id, anonymized, http), ct);
        return TypedResults.Ok(new ManageAccountDeletionResult(clock.GetCurrentInstant()));
    }

    private static AuditEntry AuditOf(UserMembership membership, Guid userId, bool anonymized, HttpContext http) => new(
        membership.BrandId,
        AuditActorType.User,
        userId,
        AuditAction.Delete,
        nameof(UserMembership),
        membership.Id,
        new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["reason"] = "AccountDeletion",
            ["role"] = membership.Role,
            ["staffId"] = membership.StaffId,
            ["anonymized"] = anonymized,
        },
        http.Connection.RemoteIpAddress?.ToString(),
        http.Request.Headers.UserAgent.ToString() is { Length: > 0 } ua ? ua : null);

    private static async Task<(User User, UserMembership Membership)?> CurrentAsync(ClaimsPrincipal principal, IdentityDbContext db, CancellationToken ct)
    {
        if (!Guid.TryParse(principal.FindFirst(OmvilaClaims.Subject)?.Value, out var userId)
            || !Guid.TryParse(principal.FindFirst(OmvilaClaims.MembershipId)?.Value, out var membershipId))
        {
            return null;
        }

        var user = await db.Users.SingleOrDefaultAsync(u => u.Id == userId && u.IsActive, ct);
        var membership = await db.Memberships
            .SingleOrDefaultAsync(m => m.Id == membershipId && m.UserId == userId && m.Status == MembershipStatus.Active, ct);
        return user is null || membership is null ? null : (user, membership);
    }

    [GeneratedRegex(@"^\d{6}$", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex SixDigits();
}
