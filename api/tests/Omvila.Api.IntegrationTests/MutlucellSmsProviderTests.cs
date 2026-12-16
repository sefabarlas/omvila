using System.Net;
using System.Net.Http.Headers;
using System.Text;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Sms;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-03 Mutlucell adaptörü — Sms:Provider=Mutlucell iken kimlik zorunludur (eksikse açılış durur); teslim raporu web
// kancası yoktur, bu yüzden hiçbir sağlayıcının rapor yolu açık değildir; rapor sorguyla alınır (PollSmsDeliveries).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class MutlucellSmsProviderTests(PostgresFixture db)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    [Fact]
    public async Task WithCredentials_StartsAndOpensNoDeliveryReportPath()
    {
        await using var factory = new OmvilaApiFactory(db, Settings(username: "test-user", password: "test-password"));
        using var client = factory.CreateClient();

        (await PostAsync(client, "/api/v1/webhooks/sms/mutlucell")).StatusCode.ShouldBe(HttpStatusCode.NotFound);
        (await PostAsync(client, "/api/v1/webhooks/sms/fake")).StatusCode.ShouldBe(HttpStatusCode.NotFound);
        factory.Services.GetRequiredService<IOptions<SmsOptions>>().Value.Provider.ShouldBe(SmsOptions.MutlucellProvider);
        using var scope = factory.Services.CreateScope();
        scope.ServiceProvider.GetRequiredService<ISmsDeliveryReportPoller>().GetType().Name.ShouldBe("MutlucellSmsDeliveryReportPoller");
    }

    [Fact]
    public async Task WithoutCredentials_FailsAtStartup()
    {
        await using var factory = new OmvilaApiFactory(db, Settings(username: "test-user", password: ""));

        Should.Throw<OptionsValidationException>(() => factory.CreateClient());
    }

    private static Dictionary<string, string?> Settings(string username, string password) => new(StringComparer.Ordinal)
    {
        ["Sms:Provider"] = SmsOptions.MutlucellProvider,
        ["Sms:Providers:mutlucell:Username"] = username,
        ["Sms:Providers:mutlucell:Password"] = password,
    };

    private static async Task<HttpResponseMessage> PostAsync(HttpClient client, string path)
    {
        using var content = new ByteArrayContent(Encoding.UTF8.GetBytes("[]"));
        content.Headers.ContentType = new MediaTypeHeaderValue("application/json");
        return await client.PostAsync(path, content, Ct);
    }
}
