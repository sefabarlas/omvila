using System.Net;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: a3-guvenlik-ve-yuk.md bulgu 14, sureler-ve-ayarlar.md PublicMaxPerIpPerMinute ve PublicAvailabilityMaxPerIpPerMinute.
// Public yüzeyin her ucu IP başına dakikalık genel sınıra tabidir; müsaitlik uçlarının (hesabı pahalı) ayrıca daha dar sınırı
// vardır. Aşımda 429 rate_limited + Retry-After. Diğer yüzeyler bu sınıra girmez.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class PublicRateLimitTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Days = "/api/v1/public/branches/0193a8f0-0000-7000-8000-000000000014/availability/days";
    private const string Brand = "/api/v1/public/brands/olmayan-marka";

    public ValueTask InitializeAsync() => ValueTask.CompletedTask;

    public ValueTask DisposeAsync() => ValueTask.CompletedTask;

    [Fact]
    public async Task PublicSurface_AbovePerIpLimit_Returns429WithRetryAfter()
    {
        await using var factory = Factory(publicLimit: 3, availabilityLimit: 100);
        var api = new ManageApi(factory, db);
        for (var i = 0; i < 3; i++)
        {
            (await api.SendAsync(HttpMethod.Get, Brand, null)).Status.ShouldNotBe(429);
        }

        var limited = await api.SendAsync(HttpMethod.Get, Brand, null);

        limited.Status.ShouldBe(429);
        limited.Body.GetProperty("code").GetString().ShouldBe("rate_limited");
        int.Parse(limited.Header("Retry-After").ShouldNotBeNull(), System.Globalization.CultureInfo.InvariantCulture).ShouldBeGreaterThan(0);
    }

    [Fact]
    public async Task Availability_AboveOwnLimit_Returns429_BeforePublicLimit()
    {
        await using var factory = Factory(publicLimit: 100, availabilityLimit: 2);
        var api = new ManageApi(factory, db);
        var body = new { from = "2026-12-14", to = "2026-12-20", items = Array.Empty<object>() };
        for (var i = 0; i < 2; i++)
        {
            (await api.SendAsync(HttpMethod.Post, Days, body)).Status.ShouldNotBe(429);
        }

        (await api.SendAsync(HttpMethod.Post, Days, body)).Status.ShouldBe(429);
        // Diğer public uçlar müsaitlik sınırından etkilenmez.
        (await api.SendAsync(HttpMethod.Get, Brand, null)).Status.ShouldNotBe(429);
    }

    [Fact]
    public async Task OtherSurfaces_AreNotCountedByPublicLimit()
    {
        await using var factory = Factory(publicLimit: 1, availabilityLimit: 1);
        var api = new ManageApi(factory, db);

        for (var i = 0; i < 3; i++)
        {
            (await api.SendAsync(HttpMethod.Get, "/api/v1/manage/me", null)).Status.ShouldNotBe(429);
        }

        (await api.SendAsync(HttpMethod.Get, Brand, null)).Status.ShouldNotBe(429);
        (await api.SendAsync(HttpMethod.Get, Brand, null)).Status.ShouldBe(429);
    }

    [Fact]
    public async Task ExemptNetwork_IsNotLimited()
    {
        await using var factory = Factory(publicLimit: 1, availabilityLimit: 1, exempt: "172.31.0.0/24");
        var statuses = await GetBrandFromAsync(factory, "172.31.0.9", times: 3);

        statuses.ShouldNotContain(429);
    }

    [Fact]
    public async Task OutsideExemptNetwork_IsLimited()
    {
        await using var factory = Factory(publicLimit: 1, availabilityLimit: 1, exempt: "172.31.0.0/24");
        var statuses = await GetBrandFromAsync(factory, "203.0.113.7", times: 2);

        statuses[0].ShouldNotBe(429);
        statuses[1].ShouldBe(429);
    }

    /// <summary>TestServer bağlantıya IP koymaz; istemci IP'si ters vekilden sonra gelmiş gibi verilir.</summary>
    private static async Task<int[]> GetBrandFromAsync(OmvilaApiFactory factory, string ip, int times)
    {
        await using var withIp = factory.WithWebHostBuilder(b => b.ConfigureTestServices(s => s.AddSingleton<IStartupFilter>(new RemoteIp(ip))));
        using var client = withIp.CreateClient();
        var statuses = new int[times];
        for (var i = 0; i < times; i++)
        {
            using var response = await client.GetAsync(new Uri(Brand, UriKind.Relative), TestContext.Current.CancellationToken);
            statuses[i] = (int)response.StatusCode;
        }

        return statuses;
    }

    private sealed class RemoteIp(string ip) : IStartupFilter
    {
        public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
        {
            app.Use((context, nextMiddleware) =>
            {
                context.Connection.RemoteIpAddress = IPAddress.Parse(ip);
                return nextMiddleware(context);
            });
            next(app);
        };
    }

    private OmvilaApiFactory Factory(int publicLimit, int availabilityLimit, string? exempt = null)
    {
        var settings = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["RateLimit:PublicMaxPerIpPerMinute"] = publicLimit.ToString(System.Globalization.CultureInfo.InvariantCulture),
            ["RateLimit:PublicAvailabilityMaxPerIpPerMinute"] = availabilityLimit.ToString(System.Globalization.CultureInfo.InvariantCulture),
        };
        if (exempt is not null)
        {
            settings["RateLimit:ExemptNetworks:0"] = exempt;
        }

        return new OmvilaApiFactory(db, settings);
    }
}
