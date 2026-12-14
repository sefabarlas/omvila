using System.Collections.Concurrent;
using System.Diagnostics.Metrics;
using NodaTime;

namespace Omvila.Infrastructure.Observability;

/// <summary>
/// Uygulamanın kendi metrikleri (ADR-0012). <c>Telemetry:Otlp:Endpoint</c> doluysa Host bu ölçeri OTLP ile dışa
/// aktarır; boşsa dinleyen yoktur ve kayıt maliyetsizdir. Etiketler kişisel veri, marka veya kayıt kimliği taşımaz:
/// yalnız iş adı ve sonuç. Uyarı kuralları Prometheus adlarına göre yazılır (deploy/monitoring/prometheus/rules.yml):
/// <c>omvila.outbox.lag</c> → <c>omvila_outbox_lag_seconds</c> gibi.
/// </summary>
public static class OmvilaMetrics
{
    public const string MeterName = "Omvila";

    private static readonly Meter Meter = new(MeterName);

    private static readonly ConcurrentDictionary<string, double> JobLastSuccess = new(StringComparer.Ordinal);
    private static readonly ConcurrentDictionary<string, double> JobIntervals = new(StringComparer.Ordinal);
    private static double outboxLagSeconds;

    private static readonly Counter<long> JobRuns = Meter.CreateCounter<long>(
        "omvila.job.runs", "{run}", "Periyodik iş çalışmaları; outcome: succeeded, failed, skipped.");

    private static readonly Counter<long> SmsSends = Meter.CreateCounter<long>(
        "omvila.sms.sends", "{message}", "Sağlayıcıya SMS gönderim denemeleri; result: accepted, rejected, error.");

    private static readonly Counter<long> SmsDeliveryReports = Meter.CreateCounter<long>(
        "omvila.sms.delivery_reports", "{report}", "Sağlayıcının teslim raporları; result: delivered, undelivered.");

    private static readonly Counter<long> WhatsAppSends = Meter.CreateCounter<long>(
        "omvila.whatsapp.sends", "{message}", "Sağlayıcıya WhatsApp gönderim denemeleri; result: accepted, rejected, error.");

    private static readonly Counter<long> WhatsAppDeliveryReports = Meter.CreateCounter<long>(
        "omvila.whatsapp.delivery_reports", "{report}", "Sorgulanan WhatsApp teslim sonuçları; result: delivered, undelivered.");

    static OmvilaMetrics()
    {
        // Süreç ayakta: dışa aktarım durursa (süreç düştü, Collector'a ulaşılamıyor) seri kesilir ve uyarı çalışır.
        Meter.CreateObservableGauge("omvila.process.up", () => 1, description: "Süreç ayakta ve metrik gönderiyor.");
        Meter.CreateObservableGauge(
            "omvila.outbox.lag", () => Volatile.Read(ref outboxLagSeconds), "s",
            "Dağıtılmayı bekleyen en eski entegrasyon olayının yaşı (son dağıtım turunda).");
        Meter.CreateObservableGauge(
            "omvila.job.last_success", () => Measure(JobLastSuccess), "s",
            "İşin son başarılı çalışmasının Unix zamanı; worker açılışında açılış anı.");
        Meter.CreateObservableGauge(
            "omvila.job.interval", () => Measure(JobIntervals), "s", "İşin zamanlama aralığı.");
    }

    /// <summary>
    /// Ölçeri kaydeder (gözlemlenen göstergeler sınıf ilk kullanıldığında oluşur). Host dışa aktarımı kurarken çağırır:
    /// yoksa iş veya SMS çalıştırmayan api rolünde <c>omvila.process.up</c> hiç görünmez.
    /// </summary>
    public static void EnsureRegistered()
    {
        // Gövde boş: çağrı açık statik kurucuyu çalıştırır.
    }

    /// <summary>İş zamanlandı (worker açılışı): aralığı ve taban "son başarı" anını yazar.</summary>
    public static void JobScheduled(string job, TimeSpan interval, Instant now)
    {
        JobIntervals[job] = interval.TotalSeconds;
        JobLastSuccess.TryAdd(job, now.ToUnixTimeMilliseconds() / 1000d);
    }

    public static void JobRan(string job, string outcome, Instant finished)
    {
        JobRuns.Add(1, new KeyValuePair<string, object?>("omvila.job", job), new KeyValuePair<string, object?>("outcome", outcome));
        if (string.Equals(outcome, "succeeded", StringComparison.Ordinal))
        {
            JobLastSuccess[job] = finished.ToUnixTimeMilliseconds() / 1000d;
        }
    }

    public static void OutboxLag(TimeSpan lag) => Volatile.Write(ref outboxLagSeconds, Math.Max(0, lag.TotalSeconds));

    public static void SmsSent(string result) => SmsSends.Add(1, new KeyValuePair<string, object?>("result", result));

    public static void WhatsAppSent(string result) => WhatsAppSends.Add(1, new KeyValuePair<string, object?>("result", result));

    public static void WhatsAppDeliveryReported(bool delivered) =>
        WhatsAppDeliveryReports.Add(1, new KeyValuePair<string, object?>("result", delivered ? "delivered" : "undelivered"));

    public static void SmsDeliveryReported(bool delivered) =>
        SmsDeliveryReports.Add(1, new KeyValuePair<string, object?>("result", delivered ? "delivered" : "undelivered"));

    private static IEnumerable<Measurement<double>> Measure(ConcurrentDictionary<string, double> values) =>
        values.Select(pair => new Measurement<double>(pair.Value, new KeyValuePair<string, object?>("omvila.job", pair.Key)));
}
