using System.Security.Claims;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Idempotency;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;

namespace Omvila.Modules.Scheduling.Features.CustomerSms;

/// <summary>
/// Müşteri kartı "SMS gönder" uçları (sözleşme manage-customers: manageGetCustomerSmsOptions, manageSendCustomerSms; T-140).
/// İkisi de customer.view ister; randevu kapsamı şablona göre <see cref="CustomerSmsSender"/>'da uygulanır. Gönderim kontör
/// harcadığından çift tıklamaya karşı Idempotency-Key ister.
/// </summary>
internal static class CustomerSmsEndpoints
{
    public static void Map(IEndpointRouteBuilder app)
    {
        var customers = app.MapApiGroup("/api/v1/manage/customers", Audiences.Manage);
        customers.MapGet("/{brandCustomerId:guid}/sms", GetOptionsAsync).WithName("manageGetCustomerSmsOptions")
            .RequirePermission(Permissions.Customer.View);
        customers.MapPost("/{brandCustomerId:guid}/sms", SendAsync).WithName("manageSendCustomerSms")
            .RequirePermission(Permissions.Customer.View).RequireIdempotencyKey();
    }

    private static async Task<IResult> GetOptionsAsync(
        Guid brandCustomerId, ClaimsPrincipal user, ITenantContext tenant, CustomerSmsSender sender, CancellationToken ct)
    {
        var result = await sender.GetOptionsAsync(tenant.RequireBrandId(), brandCustomerId, user, ct);
        return result.ToHttp(r => TypedResults.Ok(r));
    }

    private static async Task<IResult> SendAsync(
        Guid brandCustomerId,
        CustomerSmsSendRequest body,
        ClaimsPrincipal user,
        ITenantContext tenant,
        CustomerSmsSender sender,
        CancellationToken ct)
    {
        var userId = Guid.TryParse(user.FindFirst(OmvilaClaims.Subject)?.Value, out var id) ? id : (Guid?)null;
        var result = await sender.SendAsync(tenant.RequireBrandId(), brandCustomerId, body, user, userId, ct);
        return result.ToHttp(r => TypedResults.Ok(r));
    }
}
