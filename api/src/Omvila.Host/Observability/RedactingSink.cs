using System.Text.RegularExpressions;
using Serilog.Core;
using Serilog.Events;
using Serilog.Parsing;

namespace Omvila.Host.Observability;

/// <summary>
/// Olayı <see cref="LogRedaction"/> ile süzüp sarılan hedeflere iletir (ADR-0012). Süzgeç zaman aşımına uğrarsa olayın
/// yalnız düzeyi ve zamanı gider; ham olay hiçbir hedefe ulaşmaz. Sarılan hedeflerin kapatılmasını Serilog'un
/// <c>Wrap</c>'i yapar.
/// </summary>
internal sealed class RedactingSink(ILogEventSink inner) : ILogEventSink
{
    private static readonly MessageTemplate Unfiltered = new MessageTemplateParser().Parse("Log event dropped: redaction timed out");

    public void Emit(LogEvent logEvent)
    {
        LogEvent redacted;
        try
        {
            redacted = LogRedaction.Redact(logEvent);
        }
        catch (RegexMatchTimeoutException)
        {
            redacted = new LogEvent(logEvent.Timestamp, logEvent.Level, exception: null, Unfiltered, []);
        }

        inner.Emit(redacted);
    }
}
