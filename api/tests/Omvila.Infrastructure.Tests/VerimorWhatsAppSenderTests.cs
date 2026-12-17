using System.Net;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.WhatsApp;

namespace Omvila.Infrastructure.Tests;

// Kural: T-176, T-177 Verimor WhatsApp adaptörü — hizmet şablonu /utility, doğrulama kodu /otp; anahtar başlıkta; 422 kalıcı,
// 401, 403, 429, 5xx ve ağ hatası geçici. Telefon, değişken ve anahtar günlüğe yazılmaz. Testler ağa çıkmaz.
public sealed class VerimorWhatsAppSenderTests
{
    private const string ApiKey = "unit-api-key";

    private const string MessageId = "0199a5e0-0000-7000-8000-000000000001";

    private static readonly WhatsAppMessage Utility = new(
        "+905321234567", "kapora_gelmedi_iptal", ["Kuaför Defne", "Sal 25 Kas 14:30", "150"], "Randevunuz iptal edildi.");

    private static readonly WhatsAppMessage Code = new("+905321234567", "giris_kodu", ["482931"], "Doğrulama kodunuz: 482931", IsOneTimeCode: true);

    [Fact]
    public async Task Utility_SendsExpectedRequest_AndReturnsProviderId()
    {
        var handler = new StubHandler(HttpStatusCode.Accepted, $$"""{"id":"{{MessageId}}","status":"pending"}""");

        var (result, logs) = await SendAsync(handler, Utility);

        result.ShouldBe(new WhatsAppSendResult(WhatsAppSendStatus.Accepted, MessageId));
        handler.Request!.RequestUri!.ToString().ShouldBe("https://wapi.verimor.com.tr/v1/messages/utility");
        handler.Request.Method.ShouldBe(HttpMethod.Post);
        handler.ApiKey.ShouldBe(ApiKey);
        handler.ContentType.ShouldBe("application/json; charset=utf-8");
        // Verimor'un önündeki Cloudflare Accept başlığı olmayan isteği HTML 403 ile engeller; HttpClient varsayılan olarak göndermez.
        handler.Accept.ShouldBe("application/json");
        using var json = JsonDocument.Parse(handler.Body!);
        var root = json.RootElement;
        root.GetProperty("to").GetString().ShouldBe("905321234567");
        root.GetProperty("template_name").GetString().ShouldBe("kapora_gelmedi_iptal");
        root.GetProperty("language").GetString().ShouldBe("tr");
        root.GetProperty("parameters").EnumerateArray().Select(p => p.GetString()).ShouldBe(Utility.Parameters);
        logs.ShouldBeEmpty();
    }

    [Fact]
    public async Task OneTimeCode_UsesOtpEndpoint()
    {
        var handler = new StubHandler(HttpStatusCode.Accepted, $$"""{"id":"{{MessageId}}","status":"pending"}""");

        await SendAsync(handler, Code);

        handler.Request!.RequestUri!.ToString().ShouldBe("https://wapi.verimor.com.tr/v1/messages/otp");
        using var json = JsonDocument.Parse(handler.Body!);
        json.RootElement.GetProperty("parameters").EnumerateArray().ShouldHaveSingleItem().GetString().ShouldBe("482931");
    }

    [Fact]
    public async Task AcceptedWithoutReadableId_IsStillAccepted()
    {
        var (result, _) = await SendAsync(new StubHandler(HttpStatusCode.Accepted, "ok"), Utility);

        result.ShouldBe(new WhatsAppSendResult(WhatsAppSendStatus.Accepted));
    }

    [Theory]
    [InlineData(HttpStatusCode.UnprocessableEntity, "{\"detail\":\"[132000] Şablon parametre sayısı uyuşmuyor\"}", WhatsAppSendStatus.Rejected, "whatsapp_422_132000")]
    [InlineData(HttpStatusCode.UnprocessableEntity, "{}", WhatsAppSendStatus.Rejected, "whatsapp_422")]
    [InlineData(HttpStatusCode.Unauthorized, "{\"detail\":\"Invalid or inactive API key\"}", WhatsAppSendStatus.Failed, "whatsapp_401")]
    [InlineData(HttpStatusCode.Forbidden, "{\"detail\":\"Pazarlama şablonları harici API'den gönderilemez.\"}", WhatsAppSendStatus.Failed, "whatsapp_403")]
    [InlineData(HttpStatusCode.TooManyRequests, "{\"error\":\"Rate limit exceeded: 60 per 1 minute\"}", WhatsAppSendStatus.Throttled, "whatsapp_429")]
    [InlineData(HttpStatusCode.BadGateway, "<html></html>", WhatsAppSendStatus.Failed, "whatsapp_502")]
    public async Task ProviderErrors_AreClassified(HttpStatusCode status, string body, WhatsAppSendStatus expected, string reason)
    {
        var (result, logs) = await SendAsync(new StubHandler(status, body), Utility);

        result.ShouldBe(new WhatsAppSendResult(expected, FailureReason: reason));
        logs.ShouldHaveSingleItem();
    }

    [Fact]
    public async Task NetworkError_IsRetryable()
    {
        var (result, _) = await SendAsync(new ThrowingHandler(), Utility);

        result.ShouldBe(new WhatsAppSendResult(WhatsAppSendStatus.Failed, FailureReason: "whatsapp_unreachable"));
    }

    [Fact]
    public async Task Logs_ContainNoPhoneCodeOrKey()
    {
        var (_, logs) = await SendAsync(new StubHandler(HttpStatusCode.UnprocessableEntity, "{\"detail\":\"905321234567 için 482931\"}"), Code);

        logs.ShouldHaveSingleItem();
        logs.ShouldAllBe(line => !line.Contains("5321234567") && !line.Contains("482931") && !line.Contains(ApiKey));
    }

    [Fact]
    public async Task Deliveries_AreReadFromOneListRequest()
    {
        var handler = new PagedHandler(_ => """
            {"data":[
              {"id":"a","status":"read","delivered_at":"2026-12-14T10:00:00Z"},
              {"id":"b","status":"failed","error_message":"[131026] 905321234567 numarasında WhatsApp yok"},
              {"id":"c","status":"sent"},
              {"id":"other","status":"failed"}],"total":4,"limit":100,"offset":0}
            """);

        var (result, logs) = await DeliveriesAsync(handler, ["a", "b", "c", "missing"]);

        result.Count.ShouldBe(3);
        result["a"].ShouldBe(new WhatsAppDelivery(WhatsAppDeliveryStatus.Delivered, Instant.FromUtc(2026, 12, 14, 10, 0)));
        result["b"].ShouldBe(new WhatsAppDelivery(WhatsAppDeliveryStatus.Failed, FailureReason: "whatsapp_undelivered_131026"));
        result["c"].ShouldBe(new WhatsAppDelivery(WhatsAppDeliveryStatus.Pending));
        handler.Urls.ShouldBe(["https://wapi.verimor.com.tr/v1/messages?since=2026-12-14T08%3A55%3A00Z&limit=100&offset=0"], "saat farkı payı 5 dk");
        logs.ShouldBeEmpty();
    }

    [Fact]
    public async Task Deliveries_ReadFurtherPagesOnlyUntilEverythingIsFound()
    {
        var handler = new PagedHandler(page => page == 1 ? FullPage("wanted") : FullPage("x"));

        var (result, _) = await DeliveriesAsync(handler, ["wanted"]);

        result.ShouldContainKey("wanted");
        handler.Urls.Count.ShouldBe(2);
    }

    [Fact]
    public async Task Deliveries_StopAtThePageLimit()
    {
        var handler = new PagedHandler(_ => FullPage("x"));

        var (result, _) = await DeliveriesAsync(handler, ["wanted"]);

        result.ShouldBeEmpty();
        handler.Urls.Count.ShouldBe(VerimorWhatsAppSender.MaxStatusPages, "hız sınırı gönderimle ortak");
    }

    [Fact]
    public async Task Deliveries_OnError_ReturnWhatWasFound()
    {
        var (result, logs) = await DeliveriesAsync(new PagedHandler(_ => null), ["a"]);

        result.ShouldBeEmpty();
        logs.ShouldHaveSingleItem();
    }

    // Kural: bütçe doluysa istek Verimor'a gitmez; gönderim Throttled döner (dağıtıcı mesajı erteler), teslim sorgusu o turu bırakır.
    [Fact]
    public async Task Send_WhenTheBudgetIsSpent_IsThrottledWithoutARequest()
    {
        var budget = WhatsAppRequestBudgetTests.Budget(new WhatsAppRequestBudgetTests.SettableClock(Instant.FromUtc(2026, 12, 17, 9, 0)), limit: 1);
        var handler = new StubHandler(HttpStatusCode.Accepted, $$"""{"id":"{{MessageId}}","status":"pending"}""");

        (await SendAsync(handler, Utility, budget)).Result.Status.ShouldBe(WhatsAppSendStatus.Accepted);
        handler.Request = null;
        var (result, logs) = await SendAsync(handler, Utility, budget);

        result.ShouldBe(new WhatsAppSendResult(WhatsAppSendStatus.Throttled, FailureReason: VerimorWhatsAppSender.ThrottledReason));
        handler.Request.ShouldBeNull();
        logs.ShouldBeEmpty();
    }

    [Fact]
    public async Task Deliveries_ShareTheBudget_AndStopWhenItIsSpent()
    {
        var budget = WhatsAppRequestBudgetTests.Budget(new WhatsAppRequestBudgetTests.SettableClock(Instant.FromUtc(2026, 12, 17, 9, 0)), limit: 2);
        var handler = new PagedHandler(_ => FullPage("x"));

        var (result, _) = await DeliveriesAsync(handler, ["wanted"], budget);

        result.ShouldBeEmpty();
        handler.Urls.Count.ShouldBe(2, "üçüncü sayfa bütçeyi aşardı");
    }

    private static WhatsAppRequestBudget OpenBudget() =>
        WhatsAppRequestBudgetTests.Budget(new WhatsAppRequestBudgetTests.SettableClock(Instant.FromUtc(2026, 12, 17, 9, 0)), limit: 1000);

    private static string FullPage(string firstId) =>
        $$"""{"data":[{"id":"{{firstId}}","status":"delivered"}{{string.Concat(Enumerable.Repeat(""",{"id":"y","status":"sent"}""", 99))}}]}""";

    private static async Task<(IReadOnlyDictionary<string, WhatsAppDelivery> Result, List<string> Logs)> DeliveriesAsync(
        PagedHandler handler, string[] ids, WhatsAppRequestBudget? budget = null)
    {
        var logger = new CapturingLogger();
        var sender = new VerimorWhatsAppSender(
            new StubHttpClientFactory(handler), Options.Create(new VerimorWhatsAppProviderOptions { ApiKey = ApiKey }), budget ?? OpenBudget(), logger);
        return (await sender.GetDeliveriesAsync(ids, Instant.FromUtc(2026, 12, 14, 9, 0), TestContext.Current.CancellationToken), logger.Lines);
    }

    /// <summary>Sayfa numarasına göre yanıt; null ise 429.</summary>
    private sealed class PagedHandler(Func<int, string?> page) : HttpMessageHandler
    {
        public List<string> Urls { get; } = [];

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            request.Headers.GetValues(VerimorWhatsAppSender.ApiKeyHeader).ShouldHaveSingleItem().ShouldBe(ApiKey);
            request.Headers.Accept.ToString().ShouldBe("application/json");
            Urls.Add(request.RequestUri!.AbsoluteUri);
            var body = page(Urls.Count - 1);
            return Task.FromResult(new HttpResponseMessage(body is null ? HttpStatusCode.TooManyRequests : HttpStatusCode.OK)
            {
                Content = new StringContent(body ?? "{}", Encoding.UTF8, "application/json"),
            });
        }
    }

    private static async Task<(WhatsAppSendResult Result, List<string> Logs)> SendAsync(
        HttpMessageHandler handler, WhatsAppMessage message, WhatsAppRequestBudget? budget = null)
    {
        var logger = new CapturingLogger();
        var sender = new VerimorWhatsAppSender(
            new StubHttpClientFactory(handler), Options.Create(new VerimorWhatsAppProviderOptions { ApiKey = ApiKey }), budget ?? OpenBudget(), logger);
        return (await sender.SendAsync(message, TestContext.Current.CancellationToken), logger.Lines);
    }

    private sealed class StubHandler(HttpStatusCode status, string body) : HttpMessageHandler
    {
        public HttpRequestMessage? Request { get; set; }

        public string? Body { get; private set; }

        public string? ApiKey { get; private set; }

        public string? ContentType { get; private set; }

        public string? Accept { get; private set; }

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Request = request;
            ApiKey = request.Headers.TryGetValues(VerimorWhatsAppSender.ApiKeyHeader, out var keys) ? keys.Single() : null;
            Body = await request.Content!.ReadAsStringAsync(cancellationToken);
            ContentType = request.Content.Headers.ContentType?.ToString();
            Accept = request.Headers.Accept.ToString();
            return new HttpResponseMessage(status) { Content = new StringContent(body, Encoding.UTF8, "application/json") };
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

    private sealed class CapturingLogger : ILogger<VerimorWhatsAppSender>
    {
        public List<string> Lines { get; } = [];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            Lines.Add(formatter(state, exception));
    }
}
