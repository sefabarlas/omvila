using System.Globalization;
using System.Security.Cryptography;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Npgsql;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Infrastructure;
using Omvila.Modules.Notifications.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Security;

/// <summary>
/// SMS kodu (ADR-0007, sureler-ve-ayarlar.md § OTP). İstek ve doğrulama istek transaction'ı içinde çağrılır.
/// Yanlış deneme sayacı ayrı transaction'da yazılır: istek 4xx döndüğü için kendi transaction'ı geri alınır,
/// sayaç alınmamalıdır. Kod bildirim outbox'ı üzerinden SMS olarak gider (bildirimler.md otp.code).
/// </summary>
internal sealed partial class OtpService(
    IdentityDbContext db,
    IDbSession session,
    OtpHasher hasher,
    INotificationOutbox notifications,
    IClock clock,
    IIdGenerator ids,
    IOptions<OtpOptions> options,
    OtpBudget budget,
    IServiceScopeFactory scopes,
    ILogger<OtpService> logger)
{
    public Task<Result<OtpIssued>> RequestAsync(PhoneNumber phone, OtpPurpose purpose, CancellationToken ct) =>
        RequestAsync(phone, purpose, branchId: null, ct);

    /// <summary>Rezervasyon kodu: <paramref name="branchId"/> kodun istendiği şube (doğrulamada geri verilir).</summary>
    public Task<Result<OtpIssued>> RequestAsync(PhoneNumber phone, OtpPurpose purpose, Guid? branchId, CancellationToken ct) =>
        RequestCoreAsync(phone, purpose, branchId, deliver: true, preferSms: false, ct);

    /// <summary>Rezervasyon kodu, müşteri SMS'i seçtiyse (<paramref name="preferSms"/>, K3) WhatsApp denenmeden SMS'ten.</summary>
    public Task<Result<OtpIssued>> RequestAsync(PhoneNumber phone, OtpPurpose purpose, Guid? branchId, bool preferSms, CancellationToken ct) =>
        RequestCoreAsync(phone, purpose, branchId, deliver: true, preferSms, ct);

    /// <summary>
    /// <paramref name="deliver"/> false ise kod kaydı, bekleme ve kilit aynen işler ama SMS gitmez (platform girişi: numaranın
    /// platform kullanıcısı olup olmadığı yanıttan anlaşılmaz; kimse kodu bilmediği için doğrulama otp_invalid döner).
    /// Böyle kayıt telefonun saatlik sınırına sayılmaz (<see cref="OtpChallenge.Delivered"/>).
    /// </summary>
    public Task<Result<OtpIssued>> RequestAsync(PhoneNumber phone, OtpPurpose purpose, bool deliver, CancellationToken ct) =>
        RequestCoreAsync(phone, purpose, branchId: null, deliver, preferSms: false, ct);

    private async Task<Result<OtpIssued>> RequestCoreAsync(
        PhoneNumber phone, OtpPurpose purpose, Guid? branchId, bool deliver, bool preferSms, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(phone);
        var settings = options.Value;
        await LockPhoneAsync(phone.E164, ct);

        var now = clock.GetCurrentInstant();
        var windowStart = now - Duration.FromHours(1);
        var recent = await db.OtpChallenges.AsNoTracking()
            .Where(c => c.PhoneE164 == phone.E164 && c.CreatedUtc > windowStart)
            .ToListAsync(ct);

        // Kural: deneme sınırı aşıldıysa kilit süresince yeni kod yok ("5 dakika sonra yeni kod isteyebilirsiniz").
        // SMS'i gitmeyen kodun kilidi telefonu kilitlemez, yalnız aynı amacı (platform girişi yanıtı bilinen numaradaki
        // gibi kalır; kurbanın diğer akışları etkilenmez).
        var lockedUntil = recent.Where(c => c.Delivered || c.Purpose == purpose).Max(c => c.LockedUntilUtc);
        if (lockedUntil > now)
        {
            return TooMany(ErrorCodes.OtpAttemptsExceeded, lockedUntil.Value - now);
        }

        // Kural: aynı amaç için yeniden gönderme beklemesi ("0:42 sonra tekrar gönderebilirsiniz").
        var latest = recent.Where(c => c.Purpose == purpose).MaxBy(c => c.CreatedUtc);
        var cooldown = Duration.FromSeconds(settings.ResendCooldownSeconds);
        if (latest is not null && now - latest.CreatedUtc < cooldown)
        {
            return TooMany(ErrorCodes.OtpResendTooSoon, latest.CreatedUtc + cooldown - now);
        }

        // Kural: telefon başına saatte en fazla N gönderilmiş kod (IP sınırı uçta, hız sınırlayıcıyla). SMS'i gitmeyen kod
        // sayılmaz: platform girişinde bilinmeyen numaraya açılan kayıtlar kurbanın gerçek kod isteklerini engellemez. Sınır
        // dolunca SMS'siz istek de aynı yanıtı alır (numaranın platform kullanıcısı olup olmadığı anlaşılmaz).
        var delivered = recent.Where(c => c.Delivered).ToList();
        if (delivered.Count >= settings.MaxPerPhonePerHour)
        {
            return TooMany(ErrorCodes.RateLimited, delivered.Min(c => c.CreatedUtc) + Duration.FromHours(1) - now);
        }

        // Kural: platform geneli OTP SMS bütçesi (T-167; saatlik ve günlük). Dolunca SMS'siz istek de aynı yanıtı alır.
        var usage = await budget.LoadAsync(now, ct);
        if (budget.RetryAfter(usage, now) is { } budgetRetry)
        {
            return TooMany(ErrorCodes.RateLimited, budgetRetry);
        }

        // İnceleme girişi (D2): tanımlı numarada kod sabittir ve mesaj gitmez; kayıt sınırlar için gönderilmiş sayılır
        // (deliver), böylece bekleme, saatlik sınır, kilit ve bütçe aynen işler. Platform girişi (deliver false) kapsam dışı.
        var review = deliver && settings.ReviewPhoneSet().Contains(phone.E164);
        var code = review ? settings.ReviewCode : NewCode(settings.Length);
        var challenge = OtpChallenge.Create(
            ids.New(), phone.E164, purpose, hasher.Hash(purpose, phone.E164, code), now, Duration.FromSeconds(settings.TtlSeconds), branchId, deliver);
        db.OtpChallenges.Add(challenge);
        await db.SaveChangesAsync(ct);
        await DeliverAsync(phone, purpose, code, review ? Delivery.Review : deliver ? Delivery.Message : Delivery.None, usage, now, preferSms, ct);
        return new OtpIssued(challenge.Id, settings.TtlSeconds, settings.ResendCooldownSeconds, phone.Masked);
    }

    private enum Delivery
    {
        None,
        Message,
        Review,
    }

    private async Task DeliverAsync(
        PhoneNumber phone, OtpPurpose purpose, string code, Delivery delivery, OtpBudgetUsage usage, Instant now, bool preferSms, CancellationToken ct)
    {
        switch (delivery)
        {
            case Delivery.Review:
                LogReviewCode(logger, purpose);
                break;
            case Delivery.Message:
                await notifications.EnqueueSmsAsync(
                    new SmsNotification(NotificationEvents.OtpCode, phone.E164, new Dictionary<string, string>(StringComparer.Ordinal) { ["kod"] = code }, PreferSms: preferSms),
                    ct);
                await budget.RecordDeliveredAsync(usage, now, ct);
                break;
            case Delivery.None:
                break;
        }
    }

    public Task<Result<VerifiedOtp>> VerifyAsync(Guid otpId, string code, OtpPurpose purpose, CancellationToken ct) =>
        VerifyAsync(otpId, code, [purpose], ct);

    /// <summary>Kodun amacı istekte yoksa (manageVerifyOtp) izin verilen amaçlardan biri olmalıdır.</summary>
    public async Task<Result<VerifiedOtp>> VerifyAsync(Guid otpId, string code, IReadOnlyCollection<OtpPurpose> allowedPurposes, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(code);
        ArgumentNullException.ThrowIfNull(allowedPurposes);
        var settings = options.Value;
        var now = clock.GetCurrentInstant();
        var challenge = await db.OtpChallenges.AsNoTracking().SingleOrDefaultAsync(c => c.Id == otpId, ct);
        if (challenge is null || !allowedPurposes.Contains(challenge.Purpose) || challenge.ConsumedUtc is not null)
        {
            return Error.Unprocessable(ErrorCodes.OtpInvalid);
        }

        if (challenge.LockedUntilUtc > now || challenge.AttemptCount >= settings.MaxAttempts)
        {
            return TooMany(ErrorCodes.OtpAttemptsExceeded, (challenge.LockedUntilUtc ?? now) - now);
        }

        // Kural: kilit telefon başınadır (RequestAsync gibi): aynı telefonun başka bir kodu kilitliyse bu kod da kilit
        // süresince doğrulanmaz; amaç başına ayrı kod açıp tahmin bütçesini katlamak engellenir. SMS'i gitmeyen kodun kilidi
        // yalnız aynı amaca uygulanır (anonim biri kurbanı her akıştan kilitleyemez).
        var phoneLockedUntil = await db.OtpChallenges.AsNoTracking()
            .Where(c => c.PhoneE164 == challenge.PhoneE164 && c.LockedUntilUtc > now && (c.Delivered || c.Purpose == challenge.Purpose))
            .MaxAsync(c => c.LockedUntilUtc, ct);
        if (phoneLockedUntil is { } until)
        {
            return TooMany(ErrorCodes.OtpAttemptsExceeded, until - now);
        }

        if (now >= challenge.ExpiresUtc)
        {
            return Error.Unprocessable(ErrorCodes.OtpExpired);
        }

        var purpose = challenge.Purpose;
        if (!hasher.Matches(challenge.CodeHash, purpose, challenge.PhoneE164, code))
        {
            var attempts = await RecordFailedAttemptAsync(challenge.Id, now, ct);
            return attempts >= settings.MaxAttempts
                ? TooMany(ErrorCodes.OtpAttemptsExceeded, Duration.FromMinutes(settings.LockoutMinutes))
                : Error.Unprocessable(ErrorCodes.OtpInvalid, Meta("attemptsLeft", settings.MaxAttempts - attempts));
        }

        // Tek kullanımlık: aynı kodla eşzamanlı iki doğrulamadan yalnız biri geçer.
        var consumed = await db.OtpChallenges
            .Where(c => c.Id == otpId && c.ConsumedUtc == null && c.AttemptCount < settings.MaxAttempts)
            .ExecuteUpdateAsync(set => set.SetProperty(c => c.ConsumedUtc, now), ct);
        return consumed == 1
            ? new VerifiedOtp(challenge.PhoneE164, purpose, challenge.Id, challenge.BranchId)
            : Error.Unprocessable(ErrorCodes.OtpInvalid);
    }

    private static string NewCode(int length) =>
        RandomNumberGenerator.GetInt32(0, (int)Math.Pow(10, length)).ToString($"D{length}", CultureInfo.InvariantCulture);

    private static Error TooMany(string code, Duration retryAfter) =>
        Error.TooManyRequests(code, Meta("retryAfterSeconds", (int)Math.Ceiling(Math.Max(retryAfter.TotalSeconds, 0))));

    private static Dictionary<string, object?> Meta(string key, object value) =>
        new(StringComparer.Ordinal) { [key] = value };

    // Aynı telefonun eşzamanlı istekleri sıralanır: bekleme ve saatlik sınır atlanamaz.
    private async Task LockPhoneAsync(string phoneE164, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand("SELECT pg_advisory_xact_lock(hashtextextended($1, 0))", session.Connection, session.Transaction);
        command.Parameters.Add(new NpgsqlParameter { Value = $"otp:{phoneE164}" });
        await command.ExecuteNonQueryAsync(ct);
    }

    private async Task<int> RecordFailedAttemptAsync(Guid otpId, Instant now, CancellationToken ct)
    {
        var settings = options.Value;
        var lockUntil = now + Duration.FromMinutes(settings.LockoutMinutes);
        await using var scope = scopes.CreateAsyncScope();
        var independent = scope.ServiceProvider.GetRequiredService<IDbSession>();
        await independent.BeginAsync(ct);
        var attempts = await scope.ServiceProvider.GetRequiredService<IdentityDbContext>().Database
            .SqlQuery<int>($"""
                UPDATE identity.otp_challenges
                SET attempt_count = attempt_count + 1,
                    locked_until_utc = CASE WHEN attempt_count + 1 >= {settings.MaxAttempts} THEN {lockUntil} ELSE locked_until_utc END
                WHERE id = {otpId}
                RETURNING attempt_count AS "Value"
                """)
            .ToListAsync(ct);
        await independent.CommitAsync(ct);
        return attempts.Single();
    }

    // Telefon günlüğe yazılmaz (kişisel veri); yalnız amaç.
    [LoggerMessage(Level = LogLevel.Information, Message = "Review sign-in code issued for {Purpose} (no message sent)")]
    private static partial void LogReviewCode(ILogger logger, OtpPurpose purpose);
}
