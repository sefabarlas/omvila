using System.Net;
using System.Text;
using System.Xml.Linq;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Sms;

namespace Omvila.Infrastructure.Tests;

// Kural: T-03 Mutlucell teslim raporu — web kancası yok; gönderim raporu özeti gtsummaryex'e tek XML istekle sorulur (aralık
// Türkiye saatiyle, dakika hassasiyetinde, en çok 30 gün). Satır: paket, tarih, durum, başlık, kredi, adet, başarılı, başarısız,
// zaman aşımı, bekleyen, diğer, iade. Bekleyen ve yalnız "diğer" paket sonuçlanmamıştır. Hata kodu, beklenmeyen biçim, HTTP ve ağ
// hatası null (satırlar değişmez). Kimlik günlüğe yazılmaz. Testler ağa çıkmaz.
public sealed class MutlucellSmsDeliveryReportPollerTests
{
    private const string ApiPassword = "unit-api-password";

    // Gerçek hesaptan alınmış biçim (15.12.2026; paket kimlikleri uydurma).
    private const string DeliveredLine = "600000001\t15.12.2026 , 17:07\t3\tOMVILA\t1.0\t1\t1\t0\t0\t0\t0\t0.0";

    private static readonly Instant From = Instant.FromUtc(2026, 12, 15, 14, 7, 30);

    private static readonly Instant To = Instant.FromUtc(2026, 12, 15, 14, 20, 10);

    [Fact]
    public async Task Query_PostsSummaryXml_InTurkeyTime()
    {
        var handler = new StubHandler(HttpStatusCode.OK, DeliveredLine + "\n");

        var (reports, logs) = await PollAsync(handler, From, To);

        handler.Request!.RequestUri!.ToString().ShouldBe(MutlucellSmsDeliveryReportPoller.SummaryUrl);
        handler.Request.Method.ShouldBe(HttpMethod.Post);
        handler.ContentType.ShouldBe("text/xml; charset=utf-8");
        var root = XDocument.Parse(handler.Body!).Root!;
        root.Name.LocalName.ShouldBe("gonrapor");
        root.Attribute("ka")!.Value.ShouldBe("unit-user");
        root.Attribute("pwd")!.Value.ShouldBe(ApiPassword);
        root.Attribute("tarih")!.Value.ShouldBe("2026-12-15 17:07");
        root.Attribute("bitis")!.Value.ShouldBe("2026-12-15 17:21");
        reports.ShouldNotBeNull().ShouldHaveSingleItem().ShouldBe(new SmsDeliveryReport("600000001", Delivered: true, FailureReason: null));
        logs.ShouldBeEmpty();
    }

    [Fact]
    public async Task Range_IsCappedAtThirtyDays()
    {
        var handler = new StubHandler(HttpStatusCode.OK, string.Empty);

        var (reports, _) = await PollAsync(handler, To - Duration.FromDays(45), To);

        XDocument.Parse(handler.Body!).Root!.Attribute("tarih")!.Value.ShouldBe("2026-11-15 17:20");
        reports.ShouldNotBeNull().ShouldBeEmpty();
    }

    [Theory]
    [InlineData("1\t0\t1\t0\t0\t0", false, "mutlucell_failed")]
    [InlineData("1\t0\t0\t1\t0\t0", false, "mutlucell_timeout")]
    [InlineData("1\t1\t0\t0\t0\t0", true, null)]
    [InlineData("2\t1\t1\t0\t0\t0", false, "mutlucell_failed")]
    public void SettledPackage_BecomesReport(string counts, bool delivered, string? reason)
    {
        var reports = MutlucellSmsDeliveryReportPoller.Parse(Line("700", counts));

        reports.ShouldNotBeNull().ShouldHaveSingleItem().ShouldBe(new SmsDeliveryReport("700", delivered, reason));
    }

    [Theory]
    [InlineData("1\t0\t0\t0\t1\t0")] // bekleyen
    [InlineData("1\t0\t0\t0\t0\t1")] // yalnız diğer: durumu bilinmiyor
    [InlineData("2\t1\t0\t0\t1\t0")] // biri bekliyor
    [InlineData("0\t0\t0\t0\t0\t0")]
    public void UnsettledPackage_IsLeftOut(string counts) =>
        MutlucellSmsDeliveryReportPoller.Parse(Line("701", counts)).ShouldNotBeNull().ShouldBeEmpty();

    [Fact]
    public void SeveralPackages_AreReadLineByLine() =>
        MutlucellSmsDeliveryReportPoller.Parse($"{Line("1", "1\t1\t0\t0\t0\t0")}\r\n{Line("2", "1\t0\t0\t0\t1\t0")}\n{Line("3", "1\t0\t1\t0\t0\t0")}\n")
            .ShouldNotBeNull().Select(r => r.ProviderMessageId).ShouldBe(["1", "3"]);

    [Theory]
    [InlineData("600000001\t15.12.2026 , 17:07\t3\tOMVILA")]
    [InlineData("abc\t15.12.2026 , 17:07\t3\tOMVILA\t1.0\t1\t1\t0\t0\t0\t0\t0.0")]
    [InlineData("600000001\t15.12.2026 , 17:07\t3\tOMVILA\t1.0\tx\t1\t0\t0\t0\t0\t0.0")]
    public void UnexpectedFormat_IsNull(string body) => MutlucellSmsDeliveryReportPoller.Parse(body).ShouldBeNull();

    [Theory]
    [InlineData(HttpStatusCode.OK, "23", "kod 23")]
    [InlineData(HttpStatusCode.OK, "<html>bakım</html>", "kod unexpected")]
    [InlineData(HttpStatusCode.InternalServerError, "", "HTTP 500")]
    public async Task FailedQuery_IsNull_AndLogsWithoutSecrets(HttpStatusCode status, string body, string expectedLog)
    {
        var (reports, logs) = await PollAsync(new StubHandler(status, body), From, To);

        reports.ShouldBeNull();
        logs.ShouldHaveSingleItem().ShouldContain(expectedLog);
        logs.ShouldAllBe(line => !line.Contains(ApiPassword, StringComparison.Ordinal) && !line.Contains("unit-user", StringComparison.Ordinal));
    }

    [Fact]
    public async Task NetworkError_IsNull()
    {
        var (reports, logs) = await PollAsync(new ThrowingHandler(), From, To);

        reports.ShouldBeNull();
        logs.ShouldHaveSingleItem().ShouldContain("unreachable");
    }

    private static string Line(string packageId, string counts) =>
        $"{packageId}\t15.12.2026 , 17:07\t3\tOMVILA\t1.0\t{counts}\t0.0";

    private static async Task<(IReadOnlyList<SmsDeliveryReport>? Reports, List<string> Logs)> PollAsync(
        HttpMessageHandler handler, Instant from, Instant to)
    {
        var options = Options.Create(new MutlucellSmsProviderOptions { Username = "unit-user", Password = ApiPassword });
        var logger = new CapturingLogger();
        var poller = new MutlucellSmsDeliveryReportPoller(new StubHttpClientFactory(handler), options, logger);
        var reports = await poller.GetSettledReportsAsync(from, to, TestContext.Current.CancellationToken);
        return (reports, logger.Lines);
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

    private sealed class CapturingLogger : ILogger<MutlucellSmsDeliveryReportPoller>
    {
        public List<string> Lines { get; } = [];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            Lines.Add(formatter(state, exception));
    }
}
