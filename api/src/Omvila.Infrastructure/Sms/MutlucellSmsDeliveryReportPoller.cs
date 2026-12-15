using System.Globalization;
using System.Net.Http.Headers;
using System.Text;
using System.Xml;
using System.Xml.Linq;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using NodaTime.Text;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Sms;

/// <summary>
/// Mutlucell teslim raporu (T-03; web kancası yok): gönderim raporu özeti <c>POST /smsgw-ws/gtsummaryex</c>, tek istekte aralıktaki
/// bütün paketler. Mutlucell bekleyen mesaj varken sorguyu en fazla 15 dakikada bir ister (sık sorgu hesabı kilitler); aralık en
/// çok 30 gün, saatler Türkiye saatiyle. Yanıt satır başına sekmeyle ayrılmış: paket kimliği, tarih, durum, başlık, kredi, adet,
/// başarılı, başarısız, zaman aşımı, bekleyen, diğer, iade. Her mesaj kendi paketi olduğundan paket sonucu mesaj sonucudur:
/// bekleyen varsa sonuçlanmamış; adet kadar başarılıysa teslim edildi; geri kalanı başarısız veya zaman aşımıysa teslim
/// edilemedi. Yalnız "diğer" sayılan paket (durumu bilinmiyor) sonuçlanmış sayılmaz. Hata yanıtı (sayısal kod), beklenmeyen
/// biçim, HTTP veya ağ hatası null döner; satırlar değişmez, sonraki çalışma yeniden sorar. Yanıtta telefon yoktur; kimlik
/// günlüğe yazılmaz.
/// </summary>
internal sealed partial class MutlucellSmsDeliveryReportPoller(
    IHttpClientFactory httpFactory, IOptions<MutlucellSmsProviderOptions> options, ILogger<MutlucellSmsDeliveryReportPoller> logger)
    : ISmsDeliveryReportPoller
{
    public const string SummaryUrl = "https://smsgw.mutlucell.com/smsgw-ws/gtsummaryex";

    private static readonly Duration MaxRange = Duration.FromDays(30);

    private static readonly DateTimeZone ProviderZone = DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId];

    private static readonly LocalDateTimePattern RangePattern = LocalDateTimePattern.CreateWithInvariantCulture("uuuu'-'MM'-'dd HH':'mm");

    private static readonly XmlWriterSettings WriterSettings = new() { Encoding = new UTF8Encoding(false), CheckCharacters = true };

    public async Task<IReadOnlyList<SmsDeliveryReport>?> GetSettledReportsAsync(Instant from, Instant to, CancellationToken ct)
    {
        if (to - from > MaxRange)
        {
            from = to - MaxRange;
        }

        try
        {
            var http = httpFactory.CreateClient(MutlucellSmsSender.HttpClientName);
            using var content = new ByteArrayContent(BuildXml(options.Value, from, to));
            content.Headers.ContentType = new MediaTypeHeaderValue("text/xml") { CharSet = "utf-8" };
            using var response = await http.PostAsync(SummaryUrl, content, ct);
            var status = (int)response.StatusCode;
            if (!response.IsSuccessStatusCode)
            {
                LogQueryFailed(logger, status, "-");
                return null;
            }

            var body = (await response.Content.ReadAsStringAsync(ct)).Trim();
            if (Parse(body) is { } reports)
            {
                return reports;
            }

            LogQueryFailed(logger, status, body.Length <= 3 && body.All(char.IsAsciiDigit) ? body : "unexpected");
            return null;
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            LogQueryFailed(logger, 0, "unreachable");
            return null;
        }
    }

    /// <summary>Özet yanıtını sonuçlanmış raporlara çevirir; boş yanıt boş liste, biçimi tutmayan yanıt (hata kodu dahil) null.</summary>
    internal static IReadOnlyList<SmsDeliveryReport>? Parse(string body)
    {
        var reports = new List<SmsDeliveryReport>();
        foreach (var line in body.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        {
            var fields = line.Split('\t');
            if (fields.Length < 11 || !long.TryParse(fields[0], NumberStyles.None, CultureInfo.InvariantCulture, out _)
                || !TryCount(fields[5], out var total) || !TryCount(fields[6], out var delivered) || !TryCount(fields[7], out var failed)
                || !TryCount(fields[8], out var timedOut) || !TryCount(fields[9], out var pending))
            {
                return null;
            }

            if (Settle(fields[0], total, delivered, failed, timedOut, pending) is { } report)
            {
                reports.Add(report);
            }
        }

        return reports;
    }

    private static SmsDeliveryReport? Settle(string packageId, int total, int delivered, int failed, int timedOut, int pending)
    {
        if (total <= 0 || pending > 0)
        {
            return null;
        }

        if (delivered >= total)
        {
            return new SmsDeliveryReport(packageId, Delivered: true, FailureReason: null);
        }

        if (failed + timedOut > 0 && delivered + failed + timedOut >= total)
        {
            return new SmsDeliveryReport(packageId, Delivered: false, FailureReason: timedOut > 0 ? "mutlucell_timeout" : "mutlucell_failed");
        }

        return null;
    }

    private static bool TryCount(string value, out int count) =>
        int.TryParse(value, NumberStyles.None, CultureInfo.InvariantCulture, out count);

    private static byte[] BuildXml(MutlucellSmsProviderOptions mutlucell, Instant from, Instant to)
    {
        // Aralık dakika hassasiyetinde: başlangıç dakikaya aşağı, bitiş bir sonraki dakikaya (son gönderim aralıkta kalır).
        var document = new XDocument(
            new XDeclaration("1.0", "UTF-8", null),
            new XElement(
                "gonrapor",
                new XAttribute("ka", mutlucell.Username),
                new XAttribute("pwd", mutlucell.Password),
                new XAttribute("tarih", RangePattern.Format(from.InZone(ProviderZone).LocalDateTime)),
                new XAttribute("bitis", RangePattern.Format((to + Duration.FromMinutes(1)).InZone(ProviderZone).LocalDateTime))));
        using var stream = new MemoryStream();
        using (var writer = XmlWriter.Create(stream, WriterSettings))
        {
            document.Save(writer);
        }

        return stream.ToArray();
    }

    [LoggerMessage(Level = LogLevel.Warning, Message = "[Mutlucell] teslim raporu sorgulanamadı: HTTP {Status}, kod {Code}")]
    private static partial void LogQueryFailed(ILogger logger, int status, string code);
}
