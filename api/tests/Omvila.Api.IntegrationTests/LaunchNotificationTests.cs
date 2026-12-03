using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: sözleşme publicCreateLaunchNotification (204; aynı adres yine 204 ve tek satır; consent true değilse 400 consent required;
// email required / invalid_format; onay anı, consentVersion ve istek IP'si saklanır, ilk onay korunur; IP başına LaunchNotificationMaxPerIpPerHour aşımında 429 rate_limited), T-153.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class LaunchNotificationTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Path = "/api/v1/public/launch-notifications";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private static int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Create_StoresNormalizedEmail_AndConsentTime()
    {
        (await PostAsync(new { email = "  Defne.Kaya@Ornek.com ", consent = true })).Status.ShouldBe(204);

        (await _api.ScalarAsync<string>("SELECT email FROM platform.launch_notifications")).ShouldBe("defne.kaya@ornek.com");
        (await _api.ScalarAsync<DateTime>("SELECT consented_utc FROM platform.launch_notifications"))
            .ShouldBe(_factory.Clock.GetCurrentInstant().ToDateTimeUtc());
    }

    [Fact]
    public async Task Create_StoresConsentVersion_AndRequestIp()
    {
        // TestServer bağlantıya IP koymaz; istemci IP'si ters vekilden sonra gelmiş gibi verilir.
        await using var withIp = _factory.WithWebHostBuilder(b => b.ConfigureTestServices(s => s.AddSingleton<IStartupFilter>(new RemoteIp())));
        using var client = withIp.CreateClient();
        using var request = new HttpRequestMessage(HttpMethod.Post, Path)
        {
            Content = JsonContent.Create(new { email = "defne@ornek.com", consent = true, consentVersion = "2026-12-03" }),
        };
        request.Headers.Add("Idempotency-Key", Key()["Idempotency-Key"]);

        (await client.SendAsync(request, TestContext.Current.CancellationToken)).StatusCode.ShouldBe(HttpStatusCode.NoContent);

        (await _api.ScalarAsync<string>("SELECT consent_version FROM platform.launch_notifications")).ShouldBe("2026-12-03");
        (await _api.ScalarAsync<string>("SELECT consent_ip FROM platform.launch_notifications")).ShouldBe("203.0.113.7");
    }

    [Fact]
    public async Task Create_InvalidConsentVersion_Returns400()
    {
        var result = await PostAsync(new { email = "defne@ornek.com", consent = true, consentVersion = "03.12.2026" });

        result.Status.ShouldBe(400);
        result.Body.GetProperty("errors").GetProperty("consentVersion")[0].GetString().ShouldBe("invalid_format");
    }

    [Fact]
    public async Task Create_SameAddressAgain_Returns204_KeepsSingleRow()
    {
        (await PostAsync(new { email = "defne@ornek.com", consent = true })).Status.ShouldBe(204);
        (await PostAsync(new { email = "DEFNE@ornek.com", consent = true })).Status.ShouldBe(204);

        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.launch_notifications")).ShouldBe(1);
    }

    [Theory]
    [InlineData("", "email", "required")]
    [InlineData("defne", "email", "invalid_format")]
    public async Task Create_InvalidEmail_Returns400(string email, string field, string code)
    {
        var result = await PostAsync(new { email, consent = true });

        result.Status.ShouldBe(400);
        result.Body.GetProperty("code").GetString().ShouldBe("validation_failed");
        result.Body.GetProperty("errors").GetProperty(field)[0].GetString().ShouldBe(code);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.launch_notifications")).ShouldBe(0);
    }

    [Fact]
    public async Task Create_WithoutConsent_Returns400ConsentRequired()
    {
        var result = await PostAsync(new { email = "defne@ornek.com", consent = false });

        result.Status.ShouldBe(400);
        result.Body.GetProperty("errors").GetProperty("consent")[0].GetString().ShouldBe("required");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.launch_notifications")).ShouldBe(0);
    }

    [Fact]
    public async Task Create_WithoutIdempotencyKey_Returns400()
    {
        var result = await _api.SendAsync(HttpMethod.Post, Path, new { email = "defne@ornek.com", consent = true });

        result.Status.ShouldBe(400);
    }

    [Fact]
    public async Task Create_AboveIpLimit_Returns429RateLimited()
    {
        await using var limited = new OmvilaApiFactory(
            db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Platform:LaunchNotificationMaxPerIpPerHour"] = "2" });
        var api = new ManageApi(limited, db);
        for (var i = 0; i < 2; i++)
        {
            (await api.SendAsync(HttpMethod.Post, Path, new { email = $"kayit{i}@ornek.com", consent = true }, headers: Key())).Status.ShouldBe(204);
        }

        var third = await api.SendAsync(HttpMethod.Post, Path, new { email = "kayit9@ornek.com", consent = true }, headers: Key());

        third.Status.ShouldBe(429);
        third.Body.GetProperty("code").GetString().ShouldBe("rate_limited");
    }

    private Task<ManageApi.Response> PostAsync(object body) => _api.SendAsync(HttpMethod.Post, Path, body, headers: Key());

    private static Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8153-{Interlocked.Increment(ref _requests):D12}" };

    private sealed class RemoteIp : IStartupFilter
    {
        public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
        {
            app.Use((context, nextMiddleware) =>
            {
                context.Connection.RemoteIpAddress = IPAddress.Parse("203.0.113.7");
                return nextMiddleware(context);
            });
            next(app);
        };
    }
}
