using System.Collections.Concurrent;
using Serilog.Core;
using Serilog.Events;
using Serilog.Formatting.Compact;

namespace Omvila.Api.IntegrationTests;

/// <summary>
/// Host'un Serilog günlüğünü yakalar. Host <c>AddSerilog</c> kullandığı için <c>ILoggerProvider</c> ekleyen test hiçbir
/// satır görmez (Serilog sağlayıcılara yazmaz); bu alıcı ise Program'daki <c>ReadFrom.Services</c> ile Serilog'un kendisine
/// takılır (<see cref="OmvilaApiFactory"/> DI'a <see cref="ILogEventSink"/> olarak ekler). Düzey filtreleri üretimdeki gibidir.
/// <see cref="Text"/> konsoldaki biçimin aynısıdır (RenderedCompactJson): işlenmiş mesaj, şablon dışı özellikler ve hata izi dahil.
/// </summary>
internal sealed class SerilogCapture : ILogEventSink
{
    private readonly ConcurrentQueue<LogEvent> _events = new();

    public IReadOnlyCollection<LogEvent> Events => _events.ToArray();

    /// <summary>Yakalanan olaylar, üretim konsoluna yazılacakları biçimde (satır başına bir JSON).</summary>
    public string Text
    {
        get
        {
            var formatter = new RenderedCompactJsonFormatter();
            using var writer = new StringWriter();
            foreach (var logEvent in Events)
            {
                formatter.Format(logEvent, writer);
            }

            return writer.ToString();
        }
    }

    public void Emit(LogEvent logEvent) => _events.Enqueue(logEvent);

    /// <summary>
    /// Günlükte verilen değerlerin hiçbiri yok. Boş günlük de başarısızdır: yakalayıcı kopmuşsa denetim boşa geçmesin.
    /// </summary>
    public void ShouldNotContainAny(params string[] values)
    {
        Events.ShouldNotBeEmpty("Serilog yakalayıcısı hiç olay görmedi; denetim boşa geçerdi");
        var text = Text;
        foreach (var value in values)
        {
            text.ShouldNotContain(value, Case.Sensitive, "günlükte kişisel veri olmamalı");
        }
    }
}
