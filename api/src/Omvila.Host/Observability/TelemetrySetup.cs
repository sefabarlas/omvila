using OpenTelemetry.Exporter;
using OpenTelemetry.Metrics;
using OpenTelemetry.Resources;
using Omvila.Infrastructure.Observability;
using Serilog;
using Serilog.Configuration;
using Serilog.Formatting.Compact;
using Serilog.Sinks.OpenTelemetry;

namespace Omvila.Host.Observability;

/// <summary>
/// Günlük ve metrik dışa aktarımı (ADR-0012). Günlük her zaman konsola (JSON) yazılır; <c>Telemetry:OtlpEndpoint</c>
/// doluysa ayrıca OTLP ile Collector'a gider ve metrikler (.NET yerleşik ölçerleri + <see cref="OmvilaMetrics"/>)
/// dışa aktarılır. İz (trace) dışa aktarılmaz. Bütün günlük hedefleri <see cref="RedactingSink"/> arkasındadır.
/// </summary>
internal static class TelemetrySetup
{
    // .NET'in kendi ölçerleri: istek süresi ve durum kodu, işlenmeyen istisna, Kestrel, HttpClient, çalışma zamanı, Npgsql havuzu.
    private static readonly string[] Meters =
    [
        OmvilaMetrics.MeterName, "Microsoft.AspNetCore.Hosting", "Microsoft.AspNetCore.Diagnostics",
        "Microsoft.AspNetCore.Server.Kestrel", "System.Net.Http", "System.Runtime", "Npgsql",
    ];

    public static void AddOmvilaTelemetry(this WebApplicationBuilder builder, HostRole role)
    {
        var options = builder.Configuration.GetSection(TelemetryOptions.Section).Get<TelemetryOptions>() ?? new TelemetryOptions();
        var resource = Resource(role, builder.Environment.EnvironmentName);

        builder.Services.AddSerilog((services, logger) => logger
            .ReadFrom.Configuration(builder.Configuration)
            .ReadFrom.Services(services)
            .Enrich.FromLogContext()
            .WriteToRedacted(sinks =>
            {
                sinks.Console(new RenderedCompactJsonFormatter());
                if (options.IsEnabled)
                {
                    sinks.OpenTelemetry(otlp =>
                    {
                        otlp.Endpoint = options.Endpoint("v1/logs").ToString();
                        otlp.Protocol = OtlpProtocol.HttpProtobuf;
                        otlp.ResourceAttributes = resource.ToDictionary(p => p.Key, p => (object)p.Value, StringComparer.Ordinal);
                    });
                }
            }));

        if (!options.IsEnabled)
        {
            return;
        }

        OmvilaMetrics.EnsureRegistered();
        builder.Services.AddOpenTelemetry()
            .ConfigureResource(r => r.AddAttributes(resource.Select(p => new KeyValuePair<string, object>(p.Key, p.Value))))
            .WithMetrics(metrics => metrics
                .AddMeter(Meters)
                .AddOtlpExporter((exporter, reader) =>
                {
                    exporter.Endpoint = options.Endpoint("v1/metrics");
                    exporter.Protocol = OtlpExportProtocol.HttpProtobuf;
                    reader.PeriodicExportingMetricReaderOptions.ExportIntervalMilliseconds = options.MetricExportIntervalSeconds * 1000;
                }));
    }

    /// <summary>Bütün hedefleri kişisel veri süzgecinin arkasına koyar (testler de bu yolu kullanır).</summary>
    public static LoggerConfiguration WriteToRedacted(this LoggerConfiguration logger, Action<LoggerSinkConfiguration> sinks) =>
        logger.WriteTo.Sink(LoggerSinkConfiguration.Wrap(sink => new RedactingSink(sink), sinks));

    // service.name rolden (omvila-api, omvila-worker, omvila-all, omvila-migrate…); Prometheus bunu `job` etiketi yapar
    // (service.namespace verilmez: verilirse job "ad alanı/ad" olur). Örnek kimliği kapsayıcı adı (`instance`).
    internal static Dictionary<string, string> Resource(HostRole role, string environment) => new(StringComparer.Ordinal)
    {
        ["service.name"] = "omvila-" + RoleName(role),
        ["service.instance.id"] = Environment.MachineName,
        ["deployment.environment.name"] = environment,
    };

    private static string RoleName(HostRole role) => role switch
    {
        HostRole.Api => "api",
        HostRole.Worker => "worker",
        HostRole.All => "all",
        HostRole.Migrate => "migrate",
        HostRole.Seed => "seed",
        HostRole.PlatformUser => "platform-user",
        _ => "unknown",
    };
}
