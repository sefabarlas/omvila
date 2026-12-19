using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using NodaTime.Testing;
using Npgsql;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Security;
using Omvila.Modules.Notifications;
using Omvila.SharedKernel;
using Omvila.TestKit;
using Omvila.Modules.Customers;
using Omvila.Modules.Tenancy;

namespace Omvila.Modules.Identity.IntegrationTests;

// Kural: dilim-01 kabul kriteri 2 (yanlış kod → otp_invalid + kalan deneme; 5. yanlışta otp_attempts_exceeded ve
// 5 dk bekleme; 60 sn dolmadan tekrar kod → otp_resend_too_soon), ADR-0007, sureler-ve-ayarlar.md § OTP
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class OtpTests(PostgresFixture db) : IAsyncLifetime
{
    private static readonly PhoneNumber Phone = PhoneNumber.Parse("+905550000001");

    private ServiceProvider _services = null!;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private FakeClock Clock => (FakeClock)_services.GetRequiredService<IClock>();

    public async ValueTask InitializeAsync()
    {
        await using (var connection = await db.OpenMigratorConnectionAsync(Ct))
        {
            await using var command = new NpgsqlCommand("TRUNCATE identity.otp_challenges, notifications.notification_outbox", connection);
            await command.ExecuteNonQueryAsync(Ct);
        }

        var configuration = new ConfigurationBuilder().AddInMemoryCollection(db.Settings()).Build();
        _services = db.CreateServices(configure: s => s.AddIdentityModule(configuration).AddNotificationsModule(configuration).AddCustomersModule().AddTenancyModule(configuration));
    }

    public async ValueTask DisposeAsync() => await _services.DisposeAsync();

    [Fact]
    public async Task Request_StoresOnlyHmac_AndQueuesOtpSms()
    {
        var issued = (await RequestAsync(OtpPurpose.ManageLogin)).Value;

        issued.ExpiresInSeconds.ShouldBe(180);
        issued.ResendAfterSeconds.ShouldBe(60);
        issued.PhoneMasked.ShouldBe("0555 *** ** 01");
        var code = await LatestCodeAsync();
        code.Length.ShouldBe(6);
        code.All(char.IsAsciiDigit).ShouldBeTrue();
        var hash = await ScalarAsync<string>($"SELECT code_hash FROM identity.otp_challenges WHERE id = '{issued.OtpId}'");
        hash.Length.ShouldBe(64);
        hash.Contains(code, StringComparison.Ordinal).ShouldBeFalse();
        (await ScalarAsync<string>("SELECT event_code FROM notifications.notification_outbox")).ShouldBe("otp.code");
    }

    [Fact]
    public async Task CorrectCode_Verifies_AndIsSingleUse()
    {
        var issued = (await RequestAsync(OtpPurpose.ManageLogin)).Value;
        var code = await LatestCodeAsync();

        var verified = await VerifyAsync(issued.OtpId, code, OtpPurpose.ManageLogin);
        var again = await VerifyAsync(issued.OtpId, code, OtpPurpose.ManageLogin);

        verified.Value.PhoneE164.ShouldBe(Phone.E164);
        again.Error!.Code.ShouldBe(ErrorCodes.OtpInvalid);
    }

    [Fact]
    public async Task WrongCodes_CountDown_FifthLocksForFiveMinutes_EvenThoughEachRequestRollsBack()
    {
        var issued = (await RequestAsync(OtpPurpose.ManageLogin)).Value;
        var code = await LatestCodeAsync();
        var wrong = string.Equals(code, "000000", StringComparison.Ordinal) ? "111111" : "000000";

        for (var left = 4; left >= 1; left--)
        {
            var result = await VerifyAsync(issued.OtpId, wrong, OtpPurpose.ManageLogin);
            result.Error!.Code.ShouldBe(ErrorCodes.OtpInvalid);
            result.Error.Meta["attemptsLeft"].ShouldBe(left);
        }

        var fifth = await VerifyAsync(issued.OtpId, wrong, OtpPurpose.ManageLogin);
        fifth.Error!.Code.ShouldBe(ErrorCodes.OtpAttemptsExceeded);
        fifth.Error.Kind.ShouldBe(ErrorKind.TooManyRequests);
        fifth.Error.Meta["retryAfterSeconds"].ShouldBe(300);

        (await VerifyAsync(issued.OtpId, code, OtpPurpose.ManageLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpAttemptsExceeded, "doğru kod da artık geçmez");
        Clock.Advance(Duration.FromSeconds(61));
        (await RequestAsync(OtpPurpose.ManageLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpAttemptsExceeded, "kilit süresince yeni kod yok");

        Clock.Advance(Duration.FromMinutes(5));
        (await RequestAsync(OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue();
    }

    [Fact]
    public async Task ExpiredCode_ReturnsOtpExpired()
    {
        var issued = (await RequestAsync(OtpPurpose.ManageLogin)).Value;
        var code = await LatestCodeAsync();
        Clock.Advance(Duration.FromSeconds(180));

        (await VerifyAsync(issued.OtpId, code, OtpPurpose.ManageLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpExpired);
    }

    [Fact]
    public async Task ResendWithinCooldown_ReturnsRemainingSeconds_PerPurpose()
    {
        (await RequestAsync(OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue();
        Clock.Advance(Duration.FromSeconds(18));

        var tooSoon = await RequestAsync(OtpPurpose.ManageLogin);
        tooSoon.Error!.Code.ShouldBe(ErrorCodes.OtpResendTooSoon);
        tooSoon.Error.Meta["retryAfterSeconds"].ShouldBe(42);

        (await RequestAsync(OtpPurpose.ManageSignup)).IsSuccess.ShouldBeTrue("bekleme amaç başınadır");
        Clock.Advance(Duration.FromSeconds(42));
        (await RequestAsync(OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue();
    }

    [Fact]
    public async Task SixthRequestWithinHour_IsRateLimited()
    {
        for (var i = 0; i < 5; i++)
        {
            (await RequestAsync(OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue($"istek {i + 1}");
            Clock.Advance(Duration.FromSeconds(61));
        }

        var sixth = await RequestAsync(OtpPurpose.ManageLogin);
        sixth.Error!.Code.ShouldBe(ErrorCodes.RateLimited);
        sixth.Error.Meta["retryAfterSeconds"].ShouldBe(3600 - (5 * 61));

        Clock.Advance(Duration.FromSeconds(3600 - (5 * 61)));
        (await RequestAsync(OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue();
    }

    // Kural: SMS'i gitmeyen kod (platform girişi, numara platform kullanıcısı değil) telefonun saatlik sınırına sayılmaz;
    // aksi hâlde anonim biri kurbanın numarasına haber vermeden bir saat kod aldırmayabilir. Amaç başına bekleme işler.
    [Fact]
    public async Task UndeliveredCodes_DoNotCountTowardPhoneHourlyLimit_ButKeepCooldown()
    {
        for (var i = 0; i < 5; i++)
        {
            (await RequestUndeliveredAsync(OtpPurpose.AdminLogin)).IsSuccess.ShouldBeTrue($"istek {i + 1}");
            (await RequestUndeliveredAsync(OtpPurpose.AdminLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpResendTooSoon, "bekleme yine işler");
            Clock.Advance(Duration.FromSeconds(61));
        }

        (await ScalarAsync<long>("SELECT count(*) FROM identity.otp_challenges WHERE NOT delivered")).ShouldBe(5);
        (await ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox")).ShouldBe(0);
        (await RequestAsync(OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue("kurbanın gerçek kod isteği engellenmez");
    }

    [Fact]
    public async Task DeliveredCodes_StillCountTowardPhoneHourlyLimit_WhateverThePurpose()
    {
        OtpPurpose[] purposes = [OtpPurpose.ManageLogin, OtpPurpose.ManageSignup, OtpPurpose.CustomerLogin, OtpPurpose.PublicBooking, OtpPurpose.AccountDeletion];
        foreach (var purpose in purposes)
        {
            (await RequestAsync(purpose)).IsSuccess.ShouldBeTrue(purpose.ToString());
        }

        (await RequestUndeliveredAsync(OtpPurpose.AdminLogin)).Error!.Code.ShouldBe(ErrorCodes.RateLimited, "sınır dolunca SMS'siz istek de aynı yanıtı alır");
    }

    // Kural: kilit telefon başınadır; bir amacın kodu kilitlenince başka amaçların açık kodları da doğrulanmaz
    // (amaç başına ayrı kod açarak tahmin bütçesini katlamak engellenir).
    [Fact]
    public async Task LockOnOneChallenge_BlocksVerificationOfOtherOpenChallengesForSamePhone()
    {
        var signup = (await RequestAsync(OtpPurpose.ManageSignup)).Value;
        var signupCode = await LatestCodeAsync();
        var login = (await RequestAsync(OtpPurpose.ManageLogin)).Value;
        var loginCode = await LatestCodeAsync();
        var wrong = string.Equals(loginCode, "000000", StringComparison.Ordinal) ? "111111" : "000000";

        for (var i = 0; i < 5; i++)
        {
            await VerifyAsync(login.OtpId, wrong, OtpPurpose.ManageLogin);
        }

        var blocked = await VerifyAsync(signup.OtpId, signupCode, OtpPurpose.ManageSignup);
        blocked.Error!.Code.ShouldBe(ErrorCodes.OtpAttemptsExceeded);
        blocked.Error.Kind.ShouldBe(ErrorKind.TooManyRequests);
        blocked.Error.Meta["retryAfterSeconds"].ShouldBe(300);
        (await ScalarAsync<int>($"SELECT attempt_count FROM identity.otp_challenges WHERE id = '{signup.OtpId}'")).ShouldBe(0, "kilitliyken deneme sayılmaz");

        Clock.Advance(Duration.FromMinutes(5));
        (await VerifyAsync(signup.OtpId, signupCode, OtpPurpose.ManageSignup)).Error!.Code.ShouldBe(ErrorCodes.OtpExpired, "kilit bitti; kod süresi de doldu");
    }

    // Kural: SMS'i gitmeyen kodun kilidi telefonu kilitlemez (yoksa anonim biri platform girişinde 5 yanlış kodla kurbanı
    // haber vermeden her akıştan kilitler). Kilit o koda ve aynı amaca uygulanır: platform girişi yanıtları bilinen ve
    // bilinmeyen numara için aynı kalır.
    [Fact]
    public async Task LockOnUndeliveredChallenge_DoesNotLockThePhone_ButStillBlocksSamePurpose()
    {
        var admin = (await RequestUndeliveredAsync(OtpPurpose.AdminLogin)).Value;
        for (var i = 0; i < 4; i++)
        {
            (await VerifyAsync(admin.OtpId, "000000", OtpPurpose.AdminLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpInvalid);
        }

        (await VerifyAsync(admin.OtpId, "000000", OtpPurpose.AdminLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpAttemptsExceeded);
        (await VerifyAsync(admin.OtpId, "000000", OtpPurpose.AdminLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpAttemptsExceeded, "kodun kendi kilidi sürer");

        var booking = (await RequestAsync(OtpPurpose.PublicBooking)).Value;
        (await VerifyAsync(booking.OtpId, await LatestCodeAsync(), OtpPurpose.PublicBooking)).IsSuccess.ShouldBeTrue("kurbanın rezervasyon kodu geçer");
        var login = (await RequestAsync(OtpPurpose.ManageLogin)).Value;
        (await VerifyAsync(login.OtpId, await LatestCodeAsync(), OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue("kurbanın panel girişi geçer");

        Clock.Advance(Duration.FromSeconds(61));
        (await RequestUndeliveredAsync(OtpPurpose.AdminLogin)).Error!.Code.ShouldBe(
            ErrorCodes.OtpAttemptsExceeded, "platform girişi, platform kullanıcısının numarasındaki gibi kilitli yanıt verir");
    }

    [Fact]
    public async Task CodeIsBoundToPurpose()
    {
        var issued = (await RequestAsync(OtpPurpose.ManageLogin)).Value;
        var code = await LatestCodeAsync();

        (await VerifyAsync(issued.OtpId, code, OtpPurpose.PublicBooking)).Error!.Code.ShouldBe(ErrorCodes.OtpInvalid);
        (await VerifyAsync(issued.OtpId, code, OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue();
    }

    [Fact]
    public async Task ConcurrentVerificationsOfSameCode_OnlyOneSucceeds()
    {
        var issued = (await RequestAsync(OtpPurpose.ManageLogin)).Value;
        var code = await LatestCodeAsync();

        var results = await Task.WhenAll(
            VerifyAsync(issued.OtpId, code, OtpPurpose.ManageLogin),
            VerifyAsync(issued.OtpId, code, OtpPurpose.ManageLogin));

        results.Count(r => r.IsSuccess).ShouldBe(1);
    }

    private Task<Result<OtpIssued>> RequestAsync(OtpPurpose purpose) =>
        InRequestAsync(service => service.RequestAsync(Phone, purpose, Ct), r => r.IsSuccess);

    private Task<Result<OtpIssued>> RequestUndeliveredAsync(OtpPurpose purpose) =>
        InRequestAsync(service => service.RequestAsync(Phone, purpose, deliver: false, Ct), r => r.IsSuccess);

    private Task<Result<VerifiedOtp>> VerifyAsync(Guid otpId, string code, OtpPurpose purpose) =>
        InRequestAsync(service => service.VerifyAsync(otpId, code, purpose, Ct), r => r.IsSuccess);

    // Uç davranışı: başarıda commit, hata sonucunda rollback (TransactionEndpointFilter).
    private async Task<T> InRequestAsync<T>(Func<OtpService, Task<T>> work, Func<T, bool> success)
    {
        await using var scope = _services.CreateAsyncScope();
        var session = scope.ServiceProvider.GetRequiredService<IDbSession>();
        await session.BeginAsync(Ct);
        var result = await work(scope.ServiceProvider.GetRequiredService<OtpService>());
        if (success(result))
        {
            await session.CommitAsync(Ct);
        }
        else
        {
            await session.RollbackAsync(Ct);
        }

        return result;
    }

    private Task<string> LatestCodeAsync() =>
        ScalarAsync<string>("SELECT payload->>'kod' FROM notifications.notification_outbox ORDER BY created_utc DESC, id DESC LIMIT 1");

    private async Task<T> ScalarAsync<T>(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(sql, connection);
        return (T)(await command.ExecuteScalarAsync(Ct))!;
    }
}
