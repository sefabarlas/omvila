using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Push;

namespace Omvila.Infrastructure.Tests;

// Kural: FCM HTTP v1 hata yanıtları — jetonun artık geçerli olmadığını söyleyenler InvalidToken (cihaz devre dışı kalır),
// geri kalanı Failed. Başka Firebase projesine ait jeton 403 + SENDER_ID_MISMATCH döner (2026-12-08 proje taşıması);
// izin/rol eksikliğinden gelen 403 jetonun suçu değildir. Yanıt gövdesi jeton içerebileceği için günlüğe yazılmaz.
public sealed class FcmPushSenderTests
{
    private const string DeviceToken = "device-token-secret-123";

    [Fact]
    public async Task Forbidden_WithSenderIdMismatch_IsInvalidToken()
    {
        var (result, logs) = await SendAsync(HttpStatusCode.Forbidden, """
            {"error":{"code":403,"message":"SenderId mismatch","status":"PERMISSION_DENIED","details":[
              {"@type":"type.googleapis.com/google.firebase.fcm.v1.FcmError","errorCode":"SENDER_ID_MISMATCH"}]}}
            """);

        result.Status.ShouldBe(PushSendStatus.InvalidToken);
        result.FailureReason.ShouldBe("fcm_403");
        logs.ShouldAllBe(line => !line.Contains("SENDER_ID_MISMATCH") && !line.Contains(DeviceToken));
    }

    [Fact]
    public async Task Forbidden_WithoutSenderIdMismatch_IsFailed()
    {
        var (result, _) = await SendAsync(HttpStatusCode.Forbidden, """
            {"error":{"code":403,"message":"Permission 'cloudmessaging.messages.create' denied on resource","status":"PERMISSION_DENIED"}}
            """);

        result.Status.ShouldBe(PushSendStatus.Failed);
        result.FailureReason.ShouldBe("fcm_403");
    }

    [Fact]
    public async Task NotFound_Unregistered_IsInvalidToken()
    {
        var (result, _) = await SendAsync(HttpStatusCode.NotFound, """
            {"error":{"code":404,"status":"NOT_FOUND","details":[
              {"@type":"type.googleapis.com/google.firebase.fcm.v1.FcmError","errorCode":"UNREGISTERED"}]}}
            """);

        result.Status.ShouldBe(PushSendStatus.InvalidToken);
    }

    [Fact]
    public async Task ServiceUnavailable_IsFailed()
    {
        var (result, _) = await SendAsync(HttpStatusCode.ServiceUnavailable, """{"error":{"code":503,"status":"UNAVAILABLE"}}""");

        result.Status.ShouldBe(PushSendStatus.Failed);
    }

    private static async Task<(PushSendResult Result, List<string> Logs)> SendAsync(HttpStatusCode status, string body)
    {
        using var rsa = RSA.Create(2048);
        var credentials = JsonSerializer.Serialize(new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["client_email"] = "push@unit-test.iam.gserviceaccount.com",
            ["private_key"] = rsa.ExportPkcs8PrivateKeyPem(),
            ["token_uri"] = "https://oauth2.unit.test/token",
        });
        var options = Options.Create(new PushOptions
        {
            Provider = PushOptions.FcmProvider,
            Fcm = new FcmOptions { ProjectId = "unit-test", CredentialsJson = credentials },
        });
        var logger = new CapturingLogger();
        var sender = new FcmPushSender(new StubHttpClientFactory(new StubHandler(status, body)), options, SystemClock.Instance, logger);

        var result = await sender.SendAsync(
            new PushMessage(DeviceToken, "Başlık", "Gövde", new Dictionary<string, string>(StringComparer.Ordinal)),
            TestContext.Current.CancellationToken);
        return (result, logger.Lines);
    }

    private sealed class StubHandler(HttpStatusCode status, string body) : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var response = string.Equals(request.RequestUri!.Host, "oauth2.unit.test", StringComparison.Ordinal)
                ? new HttpResponseMessage(HttpStatusCode.OK)
                {
                    Content = new StringContent("""{"access_token":"unit-access-token","expires_in":3600}""", Encoding.UTF8, "application/json"),
                }
                : new HttpResponseMessage(status) { Content = new StringContent(body, Encoding.UTF8, "application/json") };
            return Task.FromResult(response);
        }
    }

    private sealed class StubHttpClientFactory(HttpMessageHandler handler) : IHttpClientFactory
    {
        public HttpClient CreateClient(string name) => new(handler, disposeHandler: false);
    }

    private sealed class CapturingLogger : ILogger<FcmPushSender>
    {
        public List<string> Lines { get; } = [];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            Lines.Add(formatter(state, exception));
    }
}
