namespace Omvila.Infrastructure.Retention;

/// <summary>appsettings "Retention" bölümü: <see cref="PurgeExpiredRecords"/> aralığı (günlük). Saklama süreleri PlatformDefaults'tadır.</summary>
public sealed class RetentionOptions
{
    public const string Section = "Retention";

    public int PurgeIntervalMinutes { get; set; }

    internal bool IsValid() => PurgeIntervalMinutes > 0;
}
