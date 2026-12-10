using System.Net;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Sms;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Tests;

// Kural: T-03 Verimor adaptörü — gönderim /v2/send.json (kimlik gövdede, UTF-8 JSON); mesaj kimliğini biz verip
// messages[].id ile göndeririz (yanıt yalnız kampanya kimliği döner); alıcıya ait hatalar kalıcı, yapılandırma, bakiye,
// 429, 5xx ve ağ hatası geçici. Telefon, gövde ve parola günlüğe yazılmaz. Testler ağa çıkmaz (sahte işleyici).
public sealed class VerimorSmsSenderTests
{
    private const string Phone = "+905321234567";

    private const string Body = "Kuaför Defne: Yarın 10:00 randevunuz var. Değişiklik için bağlantı";

    private const string ApiPassword = "unit-api-password";

    [Fact]
    public async Task Success_SendsExpectedRequest_AndReturnsOwnMessageId()
    {
        var handler = new StubHandler(HttpStatusCode.OK, "98765432");

        var (result, logs) = await SendAsync(handler, new SmsMessage(Phone, "OMVILA", Body));

        result.Succeeded.ShouldBeTrue();
        result.ProviderMessageId.ShouldNotBeNullOrEmpty();
        handler.Request!.RequestUri!.ToString().ShouldBe(VerimorSmsSender.SendUrl);
        handler.Request.Method.ShouldBe(HttpMethod.Post);
        handler.ContentType.ShouldBe("application/json; charset=utf-8");

        using var json = JsonDocument.Parse(handler.Body!);
        var root = json.RootElement;
        root.GetProperty("username").GetString().ShouldBe("unit-user");
        root.GetProperty("password").GetString().ShouldBe(ApiPassword);
        root.GetProperty("source_addr").GetString().ShouldBe("OMVILA");
        root.GetProperty("datacoding").GetInt32().ShouldBe(1);
        root.GetProperty("is_commercial").GetBoolean().ShouldBeFalse();
        var message = root.GetProperty("messages").EnumerateArray().ShouldHaveSingleItem();
        message.GetProperty("dest").GetString().ShouldBe("905321234567");
        message.GetProperty("msg").GetString().ShouldBe(Body);
        message.GetProperty("id").GetString().ShouldBe(result.ProviderMessageId);
        logs.ShouldBeEmpty();
    }

    [Fact]
    public async Task UnicodeMessage_UsesUnicodeDataCoding()
    {
        var handler = new StubHandler(HttpStatusCode.OK, "1");

        await SendAsync(handler, new SmsMessage(Phone, "OMVILA", "Randevunuz onaylandı ✓", Unicode: true));

        using var json = JsonDocument.Parse(handler.Body!);
        json.RootElement.GetProperty("datacoding").GetInt32().ShouldBe(2);
    }

    [Fact]
    public async Task EachAttempt_GetsNewMessageId()
    {
        var first = await SendAsync(new StubHandler(HttpStatusCode.OK, "1"), new SmsMessage(Phone, "OMVILA", Body));
        var second = await SendAsync(new StubHandler(HttpStatusCode.OK, "1"), new SmsMessage(Phone, "OMVILA", Body));

        string.Equals(first.Result.ProviderMessageId, second.Result.ProviderMessageId, StringComparison.Ordinal).ShouldBeFalse();
    }

    [Theory]
    [InlineData("INVALID_DESTINATION_ADDRESS", "verimor_invalid_destination_address")]
    [InlineData("MESSAGE_TOO_LONG", "verimor_message_too_long")]
    [InlineData("FORBIDDEN_MESSAGE", "verimor_forbidden_message")]
    public async Task RecipientOrContentError_IsPermanent(string code, string reason)
    {
        var (result, _) = await SendAsync(new StubHandler(HttpStatusCode.BadRequest, code + "\n"), new SmsMessage(Phone, "OMVILA", Body));

        result.Succeeded.ShouldBeFalse();
        result.IsPermanent.ShouldBeTrue();
        result.FailureReason.ShouldBe(reason);
    }

    [Theory]
    [InlineData(HttpStatusCode.BadRequest, "INSUFFICIENT_CREDITS", "verimor_insufficient_credits")]
    [InlineData(HttpStatusCode.BadRequest, "INVALID_SOURCE_ADDRESS", "verimor_invalid_source_address")]
    [InlineData(HttpStatusCode.Unauthorized, "Geçersiz kullanıcı adı/şifre", "verimor_401")]
    [InlineData(HttpStatusCode.Forbidden, "İzinsiz DNS veya İzinsiz IP: 203.0.113.7", "verimor_403")]
    [InlineData(HttpStatusCode.TooManyRequests, "", "verimor_429")]
    [InlineData(HttpStatusCode.InternalServerError, "<html>error</html>", "verimor_500")]
    public async Task ConfigurationBalanceOrServerError_IsRetryable(HttpStatusCode status, string body, string reason)
    {
        var (result, logs) = await SendAsync(new StubHandler(status, body), new SmsMessage(Phone, "OMVILA", Body));

        result.Succeeded.ShouldBeFalse();
        result.IsPermanent.ShouldBeFalse();
        result.FailureReason.ShouldBe(reason);
        logs.ShouldHaveSingleItem();
    }

    [Fact]
    public async Task NetworkError_IsRetryable()
    {
        var (result, _) = await SendAsync(new ThrowingHandler(), new SmsMessage(Phone, "OMVILA", Body));

        result.Succeeded.ShouldBeFalse();
        result.IsPermanent.ShouldBeFalse();
        result.FailureReason.ShouldBe("verimor_unreachable");
    }

    [Fact]
    public async Task Logs_ContainNoPhoneBodyOrPassword()
    {
        var (_, logs) = await SendAsync(new StubHandler(HttpStatusCode.BadRequest, "INVALID_DESTINATION_ADDRESS"), new SmsMessage(Phone, "OMVILA", Body));

        logs.ShouldAllBe(line => !line.Contains("5321234567") && !line.Contains("Kuaför") && !line.Contains(ApiPassword));
    }

    private static async Task<(SmsSendResult Result, List<string> Logs)> SendAsync(HttpMessageHandler handler, SmsMessage message)
    {
        var options = Options.Create(new VerimorSmsProviderOptions { Username = "unit-user", Password = ApiPassword, WebhookSecret = "unit-secret" });
        var logger = new CapturingLogger();
        var sender = new VerimorSmsSender(new StubHttpClientFactory(handler), options, new UuidV7IdGenerator(SystemClock.Instance), logger);
        var result = await sender.SendAsync(message, TestContext.Current.CancellationToken);
        return (result, logger.Lines);
    }

    private sealed class StubHandler(HttpStatusCode status, string body) : HttpMessageHandler
    {
        public HttpRequestMessage? Request { get; private set; }

        public string? Body { get; private set; }

        public string? ContentType { get; private set; }

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Request = request;
            Body = await request.Content!.ReadAsStringAsync(cancellationToken);
            ContentType = request.Content.Headers.ContentType?.ToString();
            return new HttpResponseMessage(status) { Content = new StringContent(body, Encoding.UTF8, "text/plain") };
        }
    }

    private sealed class ThrowingHandler : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken) =>
            throw new HttpRequestException("connection refused");
    }

    private sealed class StubHttpClientFactory(HttpMessageHandler handler) : IHttpClientFactory
    {
        public HttpClient CreateClient(string name) => new(handler, disposeHandler: false);
    }

    private sealed class CapturingLogger : ILogger<VerimorSmsSender>
    {
        public List<string> Lines { get; } = [];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            Lines.Add(formatter(state, exception));
    }
}
