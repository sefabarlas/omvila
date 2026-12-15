using System.Net;
using System.Text;
using System.Xml.Linq;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Sms;

namespace Omvila.Infrastructure.Tests;

// Kural: T-03 Mutlucell adaptörü — gönderim XML ile sndblkex'e (kimlik smspack özniteliklerinde, UTF-8); başarılı yanıt
// "$paketId#kredi", paket kimliği sağlayıcı mesaj kimliğidir. Hata yanıtı sayısal koddur: 20 (XML hatalı) kalıcı;
// başlık, kontör, kimlik, eşzamanlı işlem, SMSC durması, hesap kapalı, HTTP ve ağ hatası geçici. Telefon, gövde ve
// parola günlüğe yazılmaz. Testler ağa çıkmaz (sahte işleyici).
public sealed class MutlucellSmsSenderTests
{
    private const string Phone = "+905321234567";

    private const string Body = "Kuaför Defne: Yarın 10:00 randevunuz var. Değişiklik için <bağlantı> & not";

    private const string ApiPassword = "unit-api-password";

    [Fact]
    public async Task Success_SendsExpectedXml_AndReturnsPackageId()
    {
        var handler = new StubHandler(HttpStatusCode.OK, "$34672#1.0");

        var (result, logs) = await SendAsync(handler, new SmsMessage(Phone, "OMVILA", Body));

        result.Succeeded.ShouldBeTrue();
        result.ProviderMessageId.ShouldBe("34672");
        handler.Request!.RequestUri!.ToString().ShouldBe(MutlucellSmsSender.SendUrl);
        handler.Request.Method.ShouldBe(HttpMethod.Post);
        handler.ContentType.ShouldBe("text/xml; charset=utf-8");

        var root = XDocument.Parse(handler.Body!).Root!;
        root.Name.LocalName.ShouldBe("smspack");
        root.Attribute("ka")!.Value.ShouldBe("unit-user");
        root.Attribute("pwd")!.Value.ShouldBe(ApiPassword);
        root.Attribute("org")!.Value.ShouldBe("OMVILA");
        root.Attribute("charset")!.Value.ShouldBe("turkish");
        var message = root.Elements("mesaj").ShouldHaveSingleItem();
        message.Element("metin")!.Value.ShouldBe(Body);
        message.Element("nums")!.Value.ShouldBe("905321234567");
        logs.ShouldBeEmpty();
    }

    [Fact]
    public async Task UnicodeMessage_UsesUnicodeCharset()
    {
        var handler = new StubHandler(HttpStatusCode.OK, "$1#1.0");

        await SendAsync(handler, new SmsMessage(Phone, "OMVILA", "Randevunuz onaylandı ✓", Unicode: true));

        XDocument.Parse(handler.Body!).Root!.Attribute("charset")!.Value.ShouldBe("unicode");
    }

    [Fact]
    public async Task MalformedXmlError_IsPermanent()
    {
        var (result, _) = await SendAsync(new StubHandler(HttpStatusCode.OK, "20"), new SmsMessage(Phone, "OMVILA", Body));

        result.Succeeded.ShouldBeFalse();
        result.IsPermanent.ShouldBeTrue();
        result.FailureReason.ShouldBe("mutlucell_20");
    }

    [Fact]
    public async Task BodyWithCharacterInvalidInXml_IsPermanent_AndNotSent()
    {
        var handler = new StubHandler(HttpStatusCode.OK, "$1#1.0");

        var (result, _) = await SendAsync(handler, new SmsMessage(Phone, "OMVILA", "Kuaför Defne\u0001"));

        result.Succeeded.ShouldBeFalse();
        result.IsPermanent.ShouldBeTrue();
        result.FailureReason.ShouldBe("mutlucell_invalid_text");
        handler.Request.ShouldBeNull();
    }

    [Theory]
    [InlineData(HttpStatusCode.OK, "21", "mutlucell_21")]
    [InlineData(HttpStatusCode.OK, "22\n", "mutlucell_22")]
    [InlineData(HttpStatusCode.OK, "23", "mutlucell_23")]
    [InlineData(HttpStatusCode.OK, "24", "mutlucell_24")]
    [InlineData(HttpStatusCode.OK, "25", "mutlucell_25")]
    [InlineData(HttpStatusCode.OK, "30", "mutlucell_30")]
    [InlineData(HttpStatusCode.OK, "34", "mutlucell_34")]
    [InlineData(HttpStatusCode.OK, "<html>bakım</html>", "mutlucell_unexpected_response")]
    [InlineData(HttpStatusCode.TooManyRequests, "", "mutlucell_429")]
    [InlineData(HttpStatusCode.InternalServerError, "<html>error</html>", "mutlucell_500")]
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
        result.FailureReason.ShouldBe("mutlucell_unreachable");
    }

    [Fact]
    public async Task Logs_ContainNoPhoneBodyOrPassword()
    {
        var (_, logs) = await SendAsync(new StubHandler(HttpStatusCode.OK, "23"), new SmsMessage(Phone, "OMVILA", Body));

        logs.ShouldNotBeEmpty();
        logs.ShouldAllBe(line => !line.Contains("5321234567") && !line.Contains("Kuaför") && !line.Contains(ApiPassword));
    }

    private static async Task<(SmsSendResult Result, List<string> Logs)> SendAsync(HttpMessageHandler handler, SmsMessage message)
    {
        var options = Options.Create(new MutlucellSmsProviderOptions { Username = "unit-user", Password = ApiPassword });
        var logger = new CapturingLogger();
        var sender = new MutlucellSmsSender(new StubHttpClientFactory(handler), options, logger);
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

    private sealed class CapturingLogger : ILogger<MutlucellSmsSender>
    {
        public List<string> Lines { get; } = [];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            Lines.Add(formatter(state, exception));
    }
}
