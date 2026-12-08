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
}
