using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Idempotency;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.SharedKernel;
using static Omvila.Modules.Platform.Features.TrialCampaigns.TrialCampaignViews;

namespace Omvila.Modules.Platform.Features.TrialCampaigns;

/// <summary>
/// Deneme kampanyaları (sözleşme admin-plans, public-trial; T-188). Görme platform.plans.view, kaydetme ve bitirme platform.plans.manage
/// (Yönetici, Finans; Destek 403). Her değişiklik denetime yazılır (TrialCampaign).
/// </summary>
internal static class TrialCampaignEndpoints
{
    private const string Entity = "TrialCampaign";

    public static void Map(IEndpointRouteBuilder app)
    {
        // Üyeliksiz: tanıtım sitesi okur; kişisel veri yok, kötüye kullanım public yüzeyin IP başına sınırıyla kesilir.
        app.MapApiGroup("/api/v1/public").MapGet("/trial-offer", GetOfferAsync).WithName("publicGetTrialOffer").AllowAnonymous();

        var admin = app.MapApiGroup("/api/v1/admin/trial-campaigns", Audiences.Admin);
        admin.MapGet("/", ListAsync).WithName("adminListTrialCampaigns").RequireAdminPermission(AdminPermissions.PlansView);
        admin.MapPost("/", CreateAsync).WithName("adminCreateTrialCampaign").RequireAdminPermission(AdminPermissions.PlansManage).RequireIdempotencyKey();
        admin.MapPut("/{campaignId:guid}", UpdateAsync).WithName("adminUpdateTrialCampaign").RequireAdminPermission(AdminPermissions.PlansManage).RequireIfMatch();
        admin.MapPost("/{campaignId:guid}/end", EndAsync).WithName("adminEndTrialCampaign").RequireAdminPermission(AdminPermissions.PlansManage).RequireIfMatch();
    }

    private static async Task<IResult> GetOfferAsync(HttpContext http, TrialCampaignBook book, IOptions<PlatformOptions> options, CancellationToken ct)
    {
        http.Response.Headers.CacheControl = $"public, max-age={options.Value.TrialOfferCacheSeconds}";
        return TypedResults.Ok(await book.GetOfferAsync(ct));
    }

    private static async Task<IResult> ListAsync(TrialCampaignBook book, CancellationToken ct) => TypedResults.Ok(await book.ListAsync(ct));

    private static async Task<IResult> CreateAsync(
        AdminTrialCampaignInput body, HttpContext http, TrialCampaignBook book, IAuditLog audit, CancellationToken ct)
    {
        var created = await book.CreateAsync(body, ct);
        if (!created.IsSuccess)
        {
            return created.Error.ToProblem();
        }

        var (view, version, changes) = created.Value;
        await audit.WriteAsync(AdminActor.Entry(http, null, AuditAction.Create, Entity, view.Id, changes), ct);
        http.Response.Headers.ETag = ETagVersion.Format(version);
        return TypedResults.Created((string?)null, view);
    }

    private static async Task<IResult> UpdateAsync(
        Guid campaignId, AdminTrialCampaignInput body, HttpContext http, TrialCampaignBook book, IAuditLog audit, CancellationToken ct) =>
        await SaveAsync(await book.UpdateAsync(campaignId, body, http.GetIfMatchVersion(), ct), http, audit, ct);

    private static async Task<IResult> EndAsync(Guid campaignId, HttpContext http, TrialCampaignBook book, IAuditLog audit, CancellationToken ct) =>
        await SaveAsync(await book.EndAsync(campaignId, http.GetIfMatchVersion(), ct), http, audit, ct);

    private static async Task<IResult> SaveAsync(Result<TrialCampaignBook.Change> saved, HttpContext http, IAuditLog audit, CancellationToken ct)
    {
        if (!saved.IsSuccess)
        {
            return saved.Error.ToProblem();
        }

        var (view, version, changes) = saved.Value;
        await audit.WriteAsync(AdminActor.Entry(http, null, AuditAction.Update, Entity, view.Id, changes), ct);
        return VersionedResults.Versioned(http, version, view);
    }
}
