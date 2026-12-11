using System.Text.RegularExpressions;
using Serilog.Events;
using Serilog.Parsing;

namespace Omvila.Host.Observability;

/// <summary>
/// Günlük olayından kişisel veriyi ve gizli değeri çıkarır (ADR-0012; guvenlik-kvkk.md: telefon, ad, IBAN, not içeriği,
/// OTP kodu, jeton günlüğe yazılmaz). Bütün Serilog hedeflerinin (konsol, OTLP) önünde <see cref="RedactingSink"/> ile
/// çalışır. İki kural:
/// <list type="bullet">
/// <item>Adı hassas olan özellik (iç içe yapılar dahil) değerinden bağımsız <see cref="Mask"/> olur.</item>
/// <item>Diğer metinlerde (özellik değerleri, ileti şablonu, istisna metni) telefon, TR IBAN, JWT, Bearer jetonu ve
/// e-posta kalıpları maskelenir.</item>
/// </list>
/// Kod yine de kişisel veriyi günlüğe yazmaz; bu süzgeç kaçanı yakalar. Collector'da aynı kalıplar ikinci kez uygulanır
/// (deploy/monitoring/otel-collector.yml).
/// </summary>
internal static partial class LogRedaction
{
    public const string Mask = "[gizli]";

    private static readonly ScalarValue MaskValue = new(Mask);

    // Ad parçası (büyük/küçük harf duyarsız); "Name" ve "Ad" yalnız tam adla (JobName gibi adlar kalır).
    private static readonly string[] SensitiveNameParts =
    [
        "phone", "telefon", "iban", "otp", "verificationcode", "password", "parola", "secret", "token",
        "authorization", "cookie", "email", "eposta", "fullname", "firstname", "lastname", "surname",
        "customername", "staffname", "ownername", "displayname", "note",
    ];

    private static readonly HashSet<string> SensitiveNames = new(["Name", "Ad", "Soyad"], StringComparer.OrdinalIgnoreCase);

    public static bool IsSensitiveName(string name) =>
        SensitiveNames.Contains(name) || SensitiveNameParts.Any(part => name.Contains(part, StringComparison.OrdinalIgnoreCase));

    public static LogEvent Redact(LogEvent logEvent)
    {
        ArgumentNullException.ThrowIfNull(logEvent);
        var templateText = Scrub(logEvent.MessageTemplate.Text);
        var template = ReferenceEquals(templateText, logEvent.MessageTemplate.Text)
            ? logEvent.MessageTemplate
            : new MessageTemplateParser().Parse(templateText);
        var properties = logEvent.Properties.Select(p => new LogEventProperty(p.Key, RedactProperty(p.Key, p.Value)));
        return new LogEvent(
            logEvent.Timestamp, logEvent.Level, RedactException(logEvent.Exception), template, properties,
            logEvent.TraceId ?? default, logEvent.SpanId ?? default);
    }

    /// <summary>Metindeki kalıpları maskeler; değişiklik yoksa aynı nesneyi döner.</summary>
    public static string Scrub(string text)
    {
        ArgumentNullException.ThrowIfNull(text);
        var result = JwtPattern().Replace(text, Mask);
        result = BearerPattern().Replace(result, "Bearer " + Mask);
        result = EmailPattern().Replace(result, Mask);
        result = IbanPattern().Replace(result, Mask);
        result = InternationalPhonePattern().Replace(result, Mask);
        result = NationalPhonePattern().Replace(result, Mask);
        result = BarePhonePattern().Replace(result, Mask);
        return string.Equals(result, text, StringComparison.Ordinal) ? text : result;
    }

    // EventId { Id, Name } olayın kod adıdır, kişi adı değil.
    private static LogEventPropertyValue RedactProperty(string name, LogEventPropertyValue value) =>
        string.Equals(name, "EventId", StringComparison.Ordinal) ? value
        : IsSensitiveName(name) ? MaskValue
        : RedactValue(value);

    private static LogEventPropertyValue RedactValue(LogEventPropertyValue value) => value switch
    {
        ScalarValue { Value: string text } => ReferenceEquals(Scrub(text), text) ? value : new ScalarValue(Scrub(text)),
        ScalarValue { Value: Uri uri } => ReferenceEquals(Scrub(uri.ToString()), uri.ToString()) ? value : new ScalarValue(Scrub(uri.ToString())),
        SequenceValue sequence => new SequenceValue(sequence.Elements.Select(RedactValue)),
        StructureValue structure => new StructureValue(
            structure.Properties.Select(p => new LogEventProperty(p.Name, RedactProperty(p.Name, p.Value))), structure.TypeTag),
        DictionaryValue dictionary => new DictionaryValue(dictionary.Elements.Select(e =>
            new KeyValuePair<ScalarValue, LogEventPropertyValue>(
                e.Key, e.Key.Value is string key && IsSensitiveName(key) ? MaskValue : RedactValue(e.Value)))),
        _ => value,
    };

    private static Exception? RedactException(Exception? exception)
    {
        if (exception is null)
        {
            return null;
        }

        var text = exception.ToString();
        var scrubbed = Scrub(text);
        return ReferenceEquals(scrubbed, text) ? exception : new RedactedException(Scrub(exception.Message), scrubbed);
    }

    [GeneratedRegex(@"eyJ[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]*", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex JwtPattern();

    [GeneratedRegex(@"\bbearer\s+[A-Za-z0-9._~+/=-]{8,}", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex BearerPattern();

    [GeneratedRegex(@"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex EmailPattern();

    // TR + 2 kontrol + 22 hane; dörtlü gruplar arasında boşluk olabilir.
    [GeneratedRegex(@"\bTR\d{2}(?:\s?\d{4}){5}\s?\d{2}\b", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex IbanPattern();

    // E.164 (+90 532 123 45 67, +905321234567 ve diğer ülkeler).
    [GeneratedRegex(@"\+\d{1,3}(?:[\s-]?\d){8,12}(?!\d)", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex InternationalPhonePattern();

    // Ulusal biçim: 0532 123 45 67, 05321234567.
    [GeneratedRegex(@"(?<![\w-])0\s?5\d{2}(?:[\s-]?\d){7}(?![\w-])", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex NationalPhonePattern();

    // Ayraçsız: 905321234567, 5321234567 (kimlik parçası ve sayı içinde değil).
    [GeneratedRegex(@"(?<![\w-])(?:90)?5\d{9}(?![\w-])", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex BarePhonePattern();
}
