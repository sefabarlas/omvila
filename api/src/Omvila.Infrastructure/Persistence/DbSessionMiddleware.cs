using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Persistence;

/// <summary>
/// İşaretli API uçlarında oturumu (bağlantı + transaction + kiracı bağlamı) parametre bağlamadan önce açar:
/// uç parametreleri (DbContext ve onu kullanan servisler) endpoint filtrelerinden önce çözülür.
/// Commit TransactionEndpointFilter'da yanıt yazılmadan yapılır; buraya açık dönen oturum (bağlama hatası,
/// istisna, filtreye ulaşmayan yanıt) geri alınır. Marka askıdaysa salon ucu burada, bağlamadan önce kapanır (T-189). Kimlik doğrulamadan sonra çalışır.
/// </summary>
internal sealed class DbSessionMiddleware(RequestDelegate next)
{
    public async Task InvokeAsync(HttpContext context, IDbSession session)
    {
        if (context.GetEndpoint()?.Metadata.GetMetadata<TransactionalEndpointMetadata>() is null)
        {
            await next(context);
            return;
        }

        var ct = context.RequestAborted;
        if (TenantResolution.FromUser(context.User) is { } tenant)
        {
            await session.SetTenantAsync(tenant, ct);
        }

        await session.BeginAsync(ct);
        try
        {
            if (await IsClosedBySuspensionAsync(context, session.Scope, ct))
            {
                await Error.Forbidden(ErrorCodes.BrandSuspended).ToProblem().ExecuteAsync(context);
                return;
            }

            await next(context);
        }
        finally
        {
            if (session.IsActive)
            {
                await session.RollbackAsync(CancellationToken.None);
            }
        }
    }

    // Kural: api-kurallari.md § Askıdaki marka — salon jetonuyla gelen her istek; işaretli uçlar açık kalır.
    private static async Task<bool> IsClosedBySuspensionAsync(HttpContext context, TenantScope scope, CancellationToken ct)
    {
        if (scope.BrandId is not { } brandId || context.GetEndpoint()?.Metadata.GetMetadata<AllowedWhileSuspendedMetadata>() is not null
            || !string.Equals(context.User.FindFirst("aud")?.Value, Audiences.Manage, StringComparison.Ordinal))
        {
            return false;
        }

        return await context.RequestServices.GetRequiredService<IBrandSuspensionGate>().IsSuspendedAsync(brandId, ct);
    }
}
