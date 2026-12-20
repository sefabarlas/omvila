using System.Security.Claims;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Features.Hints;

/// <summary>
/// İlk giriş ipucunun ✕ düğmesi (sözleşme manageMarkHintSeen, T-184). Kayıt oturumdaki kullanıcıya bağlıdır, izin gerekmez; okuma
/// <c>manageGetSession</c> user.seenHints'ten. Tekrar çağrı değişiklik yapmadan 204 döner.
/// </summary>
internal static class HintEndpoints
{
    public static void Map(IEndpointRouteBuilder app) =>
        app.MapApiGroup("/api/v1/manage/me/hints", Audiences.Manage)
            .MapPut("/{hint}", MarkSeenAsync)
            .WithName("manageMarkHintSeen")
            .RequireAuthenticated(Audiences.Manage);

    private static async Task<IResult> MarkSeenAsync(string hint, ClaimsPrincipal principal, IdentityDbContext db, CancellationToken ct)
    {
        if (!Guid.TryParse(principal.FindFirst(OmvilaClaims.Subject)?.Value, out var userId))
        {
            return Error.Unauthorized().ToProblem();
        }

        // Yalnız sözleşmedeki adlar: sayı ("0") ve küçük harf kabul edilmez.
        if (!Enum.TryParse<HintKey>(hint, ignoreCase: false, out var key) || !string.Equals(key.ToString(), hint, StringComparison.Ordinal))
        {
            return Error.Validation("hint", "invalid").ToProblem();
        }

        var user = await db.Users.SingleOrDefaultAsync(u => u.Id == userId && u.IsActive, ct);
        if (user is null)
        {
            return Error.Unauthorized().ToProblem();
        }

        if (user.MarkHintSeen(key))
        {
            await db.SaveChangesAsync(ct);
        }

        return TypedResults.NoContent();
    }
}
