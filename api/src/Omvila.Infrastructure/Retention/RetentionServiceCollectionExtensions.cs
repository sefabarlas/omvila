using Microsoft.Extensions.DependencyInjection;

namespace Omvila.Infrastructure.Retention;

public static class RetentionServiceCollectionExtensions
{
    /// <summary>Modülün imha katkısını <see cref="PurgeExpiredRecords"/>'a kaydeder.</summary>
    public static IServiceCollection AddExpiredRecordPurger<TPurger>(this IServiceCollection services)
        where TPurger : class, IExpiredRecordPurger
    {
        services.AddScoped<IExpiredRecordPurger, TPurger>();
        return services;
    }

    /// <summary>Modülün arşivlenen marka katkısını <c>PurgeArchivedBrandData</c>'ya kaydeder (E5).</summary>
    public static IServiceCollection AddArchivedBrandPurger<TPurger>(this IServiceCollection services)
        where TPurger : class, IArchivedBrandPurger
    {
        services.AddScoped<IArchivedBrandPurger, TPurger>();
        return services;
    }
}
