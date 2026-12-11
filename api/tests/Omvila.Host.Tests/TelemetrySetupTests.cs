using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using OpenTelemetry.Metrics;
using Omvila.Host.Observability;

namespace Omvila.Host.Tests;

/// <summary>ADR-0012: Telemetry:OtlpEndpoint boşsa dışa aktarım kurulmaz (no-op); doluysa metrik sağlayıcısı kurulur.</summary>
public sealed class TelemetrySetupTests
{
    [Fact]
    public void Without_endpoint_no_metric_exporter_is_registered()
    {
        var services = Build(endpoint: "");

        services.GetService<MeterProvider>().ShouldBeNull();
    }

    [Fact]
    public void With_endpoint_metrics_are_exported()
    {
        var services = Build(endpoint: "http://otel-collector:4318");

        services.GetService<MeterProvider>().ShouldNotBeNull();
    }

    [Theory]
    [InlineData("http://otel-collector:4318", "http://otel-collector:4318/v1/logs")]
    [InlineData("http://otel-collector:4318/", "http://otel-collector:4318/v1/logs")]
    public void Signal_paths_are_appended_to_the_endpoint(string endpoint, string expected) =>
        new TelemetryOptions { OtlpEndpoint = endpoint }.Endpoint("v1/logs").ToString().ShouldBe(expected);

    [Fact]
    public void Service_name_follows_the_role()
    {
        TelemetrySetup.Resource(HostRole.Worker, "Production")["service.name"].ShouldBe("omvila-worker");
        TelemetrySetup.Resource(HostRole.Api, "Production")["deployment.environment.name"].ShouldBe("Production");
    }

    private static ServiceProvider Build(string endpoint)
    {
        var builder = WebApplication.CreateBuilder();
        builder.Configuration.AddInMemoryCollection(new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["Telemetry:OtlpEndpoint"] = endpoint,
            ["Telemetry:MetricExportIntervalSeconds"] = "30",
        });
        builder.AddOmvilaTelemetry(HostRole.Api);
        return builder.Services.BuildServiceProvider();
    }
}
