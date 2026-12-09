using System.Security.Claims;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;

namespace Omvila.Modules.Customers.Features.Rebook;

/// <summary>
/// Tekrar zamanı uçları (sözleşme manageListRebookDueCustomers, manageMarkCustomerCalled; dilim 7). İkisi de customer.phone.view
/// ister (Owner, BranchManager; Personel 403). Mesaj veya bildirim üretilmez.
/// </summary>
internal static class RebookEndpoints
{
    public static void Map(IEndpointRouteBuilder app)
    {
        var customers = app.MapApiGroup("/api/v1/manage/customers", Audiences.Manage);
        customers.MapGet("/rebook-due", ListAsync).WithName("manageListRebookDueCustomers").RequirePermission(Permissions.Customer.PhoneView);
        customers.MapPost("/{brandCustomerId:guid}/rebook-call", MarkCalledAsync).WithName("manageMarkCustomerCalled")
            .RequirePermission(Permissions.Customer.PhoneView);
    }

    private static async Task<IResult> ListAsync(
        int? limit, string? cursor, ClaimsPrincipal user, ITenantContext tenant, RebookDueReader reader, CancellationToken ct)
    {
        var result = await reader.ListAsync(tenant.RequireBrandId(), limit, cursor, BranchScope.From(user), ct);
        return result.ToHttp(r => TypedResults.Ok(r));
    }

    private static async Task<IResult> MarkCalledAsync(
        Guid brandCustomerId, ClaimsPrincipal user, ITenantContext tenant, RebookDueReader reader, CancellationToken ct)
    {
        var userId = Guid.TryParse(user.FindFirst(OmvilaClaims.Subject)?.Value, out var id) ? id : (Guid?)null;
        var result = await reader.MarkCalledAsync(tenant.RequireBrandId(), brandCustomerId, BranchScope.From(user), userId, ct);
        return result.ToHttp(() => TypedResults.NoContent());
    }
}
