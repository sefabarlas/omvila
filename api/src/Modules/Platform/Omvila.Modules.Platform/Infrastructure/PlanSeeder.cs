using Microsoft.Extensions.Options;
using Npgsql;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Infrastructure;

/// <summary>
/// Plan ve kontör paketi kümesi (S-14, T-25). Yalnız Platform:SeedPlans veya Platform:SeedCreditPackages doluysa çalışır
/// (geliştirme, test sunucusu ve canlı compose). Fiyatsız ekler ve var olan koda dokunmaz; fiyat ve sınırlar platform
/// panelinden girilir (panel satır eklemez).
/// </summary>
public sealed class PlanSeeder(IOptions<PlatformOptions> options, IIdGenerator ids)
{
    public async Task SeedAsync(string migratorConnectionString, CancellationToken ct)
    {
        if (options.Value.SeedPlans.Count == 0 && options.Value.SeedCreditPackages.Count == 0)
        {
            return;
        }

        await using var connection = new NpgsqlConnection(migratorConnectionString);
        await connection.OpenAsync(ct);
        foreach (var seed in options.Value.SeedPlans)
        {
            await using var command = new NpgsqlCommand(
                "INSERT INTO platform.plans (id, code, name, is_public, is_active) VALUES ($1, $2, $3, false, true) ON CONFLICT (code) DO NOTHING",
                connection);
            command.Parameters.Add(new NpgsqlParameter { Value = ids.New() });
            command.Parameters.Add(new NpgsqlParameter { Value = seed.Code });
            command.Parameters.Add(new NpgsqlParameter { Value = seed.Name });
            await command.ExecuteNonQueryAsync(ct);
        }

        foreach (var seed in options.Value.SeedCreditPackages)
        {
            await using var command = new NpgsqlCommand(
                "INSERT INTO platform.credit_packages (id, code, name, credits, is_active) VALUES ($1, $2, $3, $4, true) ON CONFLICT (code) DO NOTHING",
                connection);
            command.Parameters.Add(new NpgsqlParameter { Value = ids.New() });
            command.Parameters.Add(new NpgsqlParameter { Value = seed.Code });
            command.Parameters.Add(new NpgsqlParameter { Value = seed.Name });
            command.Parameters.Add(new NpgsqlParameter { Value = seed.Credits });
            await command.ExecuteNonQueryAsync(ct);
        }
    }
}
