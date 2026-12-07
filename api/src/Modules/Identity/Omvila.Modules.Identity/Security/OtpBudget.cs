using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Identity.Infrastructure;

namespace Omvila.Modules.Identity.Security;

/// <summary>
/// Platform geneli OTP SMS bütçesi (ürün sahibi kararı 2026-12-07, T-167; sureler-ve-ayarlar.md OtpGlobal*): son 60 dakikada ve
/// son 24 saatte SMS'i giden kodlar sayılır (<c>ix_otp_challenges_created_utc_delivered</c>). Bütçe dolunca yeni kod verilmez.
/// Uyarı eşiğine veya sınıra ulaşan kod Critical günlük ve <see cref="OtpBudgetAlertRaised"/> yazar (Notifications e-postası).
/// Telefon kilidi telefon başına olduğundan farklı telefonların eşzamanlı istekleri sınırı birkaç kod aşabilir; bütçe
/// maliyet tavanıdır, bu kabul edildi.
/// </summary>
internal sealed partial class OtpBudget(IdentityDbContext db, IOutbox outbox, IOptions<OtpOptions> options, ILogger<OtpBudget> logger)
{
    private static readonly Duration Hour = Duration.FromHours(1);
    private static readonly Duration Day = Duration.FromDays(1);

    /// <summary>İki penceredeki gönderilmiş kod sayısı ve en eski kodun zamanı (bekleme süresi için).</summary>
    public async Task<OtpBudgetUsage> LoadAsync(Instant now, CancellationToken ct)
    {
        var hourStart = now - Hour;
        var dayStart = now - Day;
        var rows = await db.Database.SqlQuery<OtpBudgetUsage>($"""
            SELECT count(*) FILTER (WHERE created_utc > {hourStart})::int AS hour_count,
                   min(created_utc) FILTER (WHERE created_utc > {hourStart}) AS hour_oldest,
                   count(*)::int AS day_count,
                   min(created_utc) AS day_oldest
            FROM identity.otp_challenges
            WHERE delivered AND created_utc > {dayStart}
            """).ToListAsync(ct);
        return rows.Single();
    }

    /// <summary>Bütçe dolduysa yeni kodun ne kadar sonra verilebileceği (pencereden çıkacak en eski kod); dolmadıysa null.</summary>
    public Duration? RetryAfter(OtpBudgetUsage usage, Instant now)
    {
        ArgumentNullException.ThrowIfNull(usage);
        var settings = options.Value;
        Duration? retry = null;
        if (usage.HourCount >= settings.GlobalMaxPerHour && usage.HourOldest is { } hourOldest)
        {
            retry = hourOldest + Hour - now;
        }

        if (usage.DayCount >= settings.GlobalMaxPerDay && usage.DayOldest is { } dayOldest)
        {
            var dayRetry = dayOldest + Day - now;
            retry = retry is { } r && r > dayRetry ? r : dayRetry;
        }

        return retry;
    }

    /// <summary>
    /// SMS'i giden kod yazıldıktan sonra (istek transaction'ında): <paramref name="before"/> bu koddan önceki sayımdır. Eşiğe veya
    /// sınıra ulaşıldıysa ve o pencere ile düzey için pencere süresi içinde alarm verilmediyse alarm verir.
    /// </summary>
    public async Task RecordDeliveredAsync(OtpBudgetUsage before, Instant now, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(before);
        var settings = options.Value;
        await AlertAsync(OtpBudgetWindow.Hour, before.HourCount + 1, settings.GlobalMaxPerHour, Hour, now, ct);
        await AlertAsync(OtpBudgetWindow.Day, before.DayCount + 1, settings.GlobalMaxPerDay, Day, now, ct);
    }

    private async Task AlertAsync(OtpBudgetWindow window, int count, int limit, Duration length, Instant now, CancellationToken ct)
    {
        var threshold = (int)Math.Ceiling(limit * options.Value.GlobalAlertPercent / 100d);
        OtpBudgetLevel? level = count >= limit ? OtpBudgetLevel.Limit : count >= threshold ? OtpBudgetLevel.Alert : null;
        if (level is not { } reached || !await TryClaimAsync(window, reached, length, now, ct))
        {
            return;
        }

        LogBudgetAlert(logger, window, reached, count, limit);
        await outbox.EnqueueAsync(new OtpBudgetAlertRaised(window, reached, count, limit, now), ct);
    }

    // Önce kilitsiz okuma: eşiğin üstündeki her istek satırı kilitlemesin. Sonra koşullu upsert: eşzamanlı iki istekten yalnız
    // biri satırı yazar (ON CONFLICT satır kilidini alır ve koşulu güncel sürüme göre yeniden değerlendirir).
    private async Task<bool> TryClaimAsync(OtpBudgetWindow window, OtpBudgetLevel level, Duration length, Instant now, CancellationToken ct)
    {
        var due = now - length;
        var last = await db.OtpBudgetAlerts.AsNoTracking()
            .Where(a => a.WindowKind == window && a.Level == level)
            .Select(a => (Instant?)a.LastAlertUtc)
            .SingleOrDefaultAsync(ct);
        if (last > due)
        {
            return false;
        }

        var windowKind = window.ToString();
        var levelName = level.ToString();
        var claimed = await db.Database.ExecuteSqlAsync($"""
            INSERT INTO identity.otp_budget_alerts (window_kind, level, last_alert_utc) VALUES ({windowKind}, {levelName}, {now})
            ON CONFLICT (window_kind, level) DO UPDATE SET last_alert_utc = excluded.last_alert_utc
            WHERE otp_budget_alerts.last_alert_utc <= {due}
            """, ct);
        return claimed == 1;
    }

    [LoggerMessage(Level = LogLevel.Critical, Message = "Platform OTP SMS budget {Level} reached for window {Window}: {Count}/{Limit} delivered codes")]
    private static partial void LogBudgetAlert(ILogger logger, OtpBudgetWindow window, OtpBudgetLevel level, int count, int limit);
}
