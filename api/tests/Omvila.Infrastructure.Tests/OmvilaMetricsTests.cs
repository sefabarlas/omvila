using System.Diagnostics.Metrics;
using NodaTime;
using Omvila.Infrastructure.Observability;
using Omvila.Infrastructure.Sms;

namespace Omvila.Infrastructure.Tests;

/// <summary>ADR-0012: uygulama metrikleri yalnız iş adı ve sonuç etiketi taşır; SMS sonucu sağlayıcının önünde sayılır.</summary>
public sealed class OmvilaMetricsTests
{
    [Fact]
    public async Task Sms_results_are_counted_without_message_content()
    {
        using var recorder = new Recorder("omvila.sms.sends");
        var sender = new MeteredSmsSender(new StubSender(new SmsSendResult(false, null, "INVALID_NUMBER", IsPermanent: true)));

        await sender.SendAsync(new SmsMessage("+905321234567", "OMVILA", "Kodunuz 123456", false), CancellationToken.None);

        var (value, tags) = recorder.Single();
        value.ShouldBe(1);
        tags.ShouldBe([new KeyValuePair<string, object?>("result", "rejected")]);
    }

    [Fact]
    public async Task Provider_exceptions_are_counted_as_errors_and_rethrown()
    {
        using var recorder = new Recorder("omvila.sms.sends");
        var sender = new MeteredSmsSender(new StubSender(null));

        await Should.ThrowAsync<HttpRequestException>(() =>
            sender.SendAsync(new SmsMessage("+905321234567", "OMVILA", "x", false), CancellationToken.None));

        recorder.Single().Tags.ShouldBe([new KeyValuePair<string, object?>("result", "error")]);
    }

    [Fact]
    public void Job_runs_carry_only_job_and_outcome()
    {
        using var recorder = new Recorder("omvila.job.runs");

        OmvilaMetrics.JobRan("MetricsTestJob", "failed", Instant.FromUnixTimeSeconds(1_765_432_109));

        // Ölçer süreç geneli: paralel testlerin başka işleri de sayılabilir, yalnız bu işin ölçümü alınır.
        var tags = recorder.Measurements
            .Select(m => m.Tags)
            .Where(t => t.Contains(new KeyValuePair<string, object?>("omvila.job", "MetricsTestJob")))
            .ShouldHaveSingleItem();
        tags.Select(t => t.Key).ShouldBe(["omvila.job", "outcome"]);
    }

    [Fact]
    public void Job_last_success_starts_at_schedule_and_moves_on_success()
    {
        OmvilaMetrics.JobScheduled("MetricsGaugeJob", TimeSpan.FromMinutes(5), Instant.FromUnixTimeSeconds(1000));
        Gauge("omvila.job.last_success", "MetricsGaugeJob").ShouldBe(1000);
        Gauge("omvila.job.interval", "MetricsGaugeJob").ShouldBe(300);

        OmvilaMetrics.JobRan("MetricsGaugeJob", "failed", Instant.FromUnixTimeSeconds(2000));
        Gauge("omvila.job.last_success", "MetricsGaugeJob").ShouldBe(1000);

        OmvilaMetrics.JobRan("MetricsGaugeJob", "succeeded", Instant.FromUnixTimeSeconds(3000));
        Gauge("omvila.job.last_success", "MetricsGaugeJob").ShouldBe(3000);
    }

    private static double Gauge(string instrument, string job)
    {
        using var recorder = new Recorder(instrument);
        recorder.Listener.RecordObservableInstruments();
        return recorder.Measurements
            .Where(m => m.Tags.Contains(new KeyValuePair<string, object?>("omvila.job", job)))
            .Select(m => m.Value)
            .Last();
    }

    private sealed class StubSender(SmsSendResult? result) : ISmsSender
    {
        public Task<SmsSendResult> SendAsync(SmsMessage message, CancellationToken ct) =>
            result is null ? throw new HttpRequestException("timeout") : Task.FromResult(result);
    }

    // Yalnız bu testin ölçümleri: etiket süzgeci sonradan, ölçüm iş parçacığına göre değil ada göre toplanır.
    private sealed class Recorder : IDisposable
    {
        private readonly List<(double Value, KeyValuePair<string, object?>[] Tags)> measurements = [];

        public Recorder(string instrument)
        {
            Listener = new MeterListener
            {
                InstrumentPublished = (i, l) =>
                {
                    if (string.Equals(i.Meter.Name, OmvilaMetrics.MeterName, StringComparison.Ordinal) && string.Equals(i.Name, instrument, StringComparison.Ordinal))
                    {
                        l.EnableMeasurementEvents(i);
                    }
                },
            };
            Listener.SetMeasurementEventCallback<long>((_, value, tags, _) => Add(value, tags));
            Listener.SetMeasurementEventCallback<double>((_, value, tags, _) => Add(value, tags));
            Listener.SetMeasurementEventCallback<int>((_, value, tags, _) => Add(value, tags));
            Listener.Start();
        }

        public MeterListener Listener { get; }

        public IReadOnlyList<(double Value, KeyValuePair<string, object?>[] Tags)> Measurements
        {
            get
            {
                lock (measurements)
                {
                    return [.. measurements];
                }
            }
        }

        public (double Value, KeyValuePair<string, object?>[] Tags) Single() => Measurements.ShouldHaveSingleItem();

        public void Dispose() => Listener.Dispose();

        private void Add(double value, ReadOnlySpan<KeyValuePair<string, object?>> tags)
        {
            lock (measurements)
            {
                measurements.Add((value, tags.ToArray()));
            }
        }
    }
}
