using Omvila.Host.Observability;
using Serilog;
using Serilog.Formatting.Compact;

namespace Omvila.Host.Tests;

/// <summary>
/// Kural: telefon, ad, IBAN, OTP kodu, jeton, e-posta ve not içeriği günlüğe girmez (guvenlik-kvkk.md; ADR-0012).
/// Günlük, uygulamadaki hattın aynısından (<see cref="TelemetrySetup.WriteToRedacted"/>) konsol biçimiyle yazılır.
/// </summary>
public sealed class LogRedactionTests
{
    private const string Phone = "+905321234567";
    private const string Iban = "TR29 0006 4000 0011 2345 6789 01";
    // Uydurma JWT; gizli değer tarayıcısı (gitleaks) bütün kalıba takılmasın diye parçalı yazılır.
    private const string Jwt = "eyJhbGciOiJFUzI1NiJ9" + "." + "eyJzdWIiOiIxMjM0NTYifQ" + "." + "c2lnbmF0dXJlLXZhbHVl";

    [Fact]
    public void Sensitive_property_names_are_masked_whatever_the_value()
    {
        var output = Log(l => l.Information(
            "Signed in {Phone} {FullName} {OtpCode} {RefreshToken} {Note} {Email} {Name}",
            "0532 123 45 67", "Defne Kaya", "482913", "opaque-refresh-value", "Saç boyası alerjisi", "defne@example.com", "Defne"));

        foreach (var secret in new[] { "0532 123 45 67", "Defne", "482913", "opaque-refresh-value", "alerjisi", "defne@example.com" })
        {
            output.ShouldNotContain(secret);
        }

        output.ShouldContain(LogRedaction.Mask);
    }

    [Theory]
    [InlineData(Phone)]
    [InlineData("+90 532 123 45 67")]
    [InlineData("05321234567")]
    [InlineData("0532 123 45 67")]
    [InlineData("905321234567")]
    [InlineData("5321234567")]
    [InlineData(Iban)]
    [InlineData("TR290006400000112345678901")]
    [InlineData(Jwt)]
    [InlineData("Bearer abcdefghijklmnop.qrstu")]
    [InlineData("musteri@example.com")]
    public void Patterns_in_ordinary_values_are_masked(string secret)
    {
        var output = Log(l => l.Warning("Provider said {Detail}", $"rejected recipient {secret} for brand"));

        output.ShouldNotContain(secret);
        output.ShouldContain("rejected recipient");
        output.ShouldContain(LogRedaction.Mask);
    }

    [Fact]
    public void Nested_structures_and_dictionaries_are_masked()
    {
        var output = Log(l => l.Information(
            "Payload {@Request} {@Values}",
            new { CustomerName = "Defne Kaya", Items = new[] { new { PhoneE164 = Phone } }, Comment = $"call {Phone}" },
            new Dictionary<string, string>(StringComparer.Ordinal) { ["iban"] = "xx", ["otpCode"] = "123456", ["eventCode"] = "otp.code" }));

        output.ShouldNotContain("Defne Kaya");
        output.ShouldNotContain(Phone);
        output.ShouldNotContain("123456");
        output.ShouldContain("otp.code");
    }

    [Fact]
    public void Interpolated_message_text_is_masked()
    {
#pragma warning disable CA2254 // Kasıtlı: şablona gömülen değer de süzülmeli.
        var output = Log(l => l.Information($"SMS to {Phone} failed for {Iban}"));
#pragma warning restore CA2254

        output.ShouldNotContain(Phone);
        output.ShouldNotContain(Iban);
    }

    [Fact]
    public void Exception_text_is_masked_and_keeps_the_type_and_stack()
    {
        Exception exception;
        try
        {
            throw new InvalidOperationException($"duplicate key (phone_e164)=({Phone}) token {Jwt}");
        }
        catch (InvalidOperationException caught)
        {
            exception = caught;
        }

        var output = Log(l => l.Error(exception, "Request failed"));

        output.ShouldNotContain(Phone);
        output.ShouldNotContain(Jwt);
        output.ShouldContain(nameof(InvalidOperationException));
        output.ShouldContain(nameof(Exception_text_is_masked_and_keeps_the_type_and_stack));
    }

    [Fact]
    public void Ordinary_identifiers_and_numbers_are_kept()
    {
        var id = Guid.Parse("0193a1b2-5321-7234-8567-905321234567");
        var output = Log(l => l.Information(
            "Job {Job} event {EventCode} id {EventId} amount {AmountMinor} status {StatusCode} at {Unix}",
            "DispatchNotifications", "otp.code", id, 150000, 503, 1765432109));

        output.ShouldContain("DispatchNotifications");
        output.ShouldContain("otp.code");
        output.ShouldContain(id.ToString());
        output.ShouldContain("150000");
        output.ShouldContain("1765432109");
        output.ShouldNotContain(LogRedaction.Mask);
    }

    [Fact]
    public void Event_id_name_is_not_a_person_name()
    {
        var output = Log(l => l.ForContext("EventId", new { Id = 100, Name = "RequestPipelineStart" }, destructureObjects: true)
            .Information("Sending request"));

        output.ShouldContain("RequestPipelineStart");
    }

    [Fact]
    public void Unchanged_events_keep_their_exception_instance()
    {
        var exception = new TimeoutException("provider timed out");
        var redacted = LogRedaction.Redact(new Serilog.Events.LogEvent(
            DateTimeOffset.UnixEpoch, Serilog.Events.LogEventLevel.Error, exception,
            new Serilog.Parsing.MessageTemplateParser().Parse("x"), []));

        redacted.Exception.ShouldBeSameAs(exception);
    }

    private static string Log(Action<ILogger> write)
    {
        using var writer = new StringWriter();
        using (var logger = new LoggerConfiguration()
            .WriteToRedacted(sinks => sinks.Sink(new TextSink(writer)))
            .CreateLogger())
        {
            write(logger);
        }

        return writer.ToString();
    }

    // Konsol hedefinin biçimi (RenderedCompactJsonFormatter), bellekteki yazıcıya.
    private sealed class TextSink(TextWriter writer) : Serilog.Core.ILogEventSink
    {
        private readonly RenderedCompactJsonFormatter formatter = new();

        public void Emit(Serilog.Events.LogEvent logEvent) => formatter.Format(logEvent, writer);
    }
}
