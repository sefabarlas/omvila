namespace Omvila.Host.Observability;

/// <summary>İzleme ayarları (appsettings "Telemetry"; ADR-0012). Uç boşsa dışa aktarım yoktur (geliştirme, testler).</summary>
internal sealed class TelemetryOptions
{
    public const string Section = "Telemetry";

    /// <summary>OTLP/HTTP kökü, ör. <c>http://otel-collector:4318</c>; yollar (<c>v1/metrics</c>, <c>v1/logs</c>) eklenir.</summary>
    public string? OtlpEndpoint { get; set; }

    /// <summary>Metriklerin dışa aktarım aralığı.</summary>
    public int MetricExportIntervalSeconds { get; set; }

    public bool IsEnabled => !string.IsNullOrWhiteSpace(OtlpEndpoint);

    public Uri Endpoint(string signalPath)
    {
        var root = OtlpEndpoint!.EndsWith('/') ? OtlpEndpoint : OtlpEndpoint + "/";
        return new Uri(new Uri(root, UriKind.Absolute), signalPath);
    }
}
