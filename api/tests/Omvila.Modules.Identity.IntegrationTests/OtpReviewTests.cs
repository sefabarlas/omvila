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

// Kural: inceleme girişi (D2, docs/mimari/magaza-yayini.md § 5.1). App Store ve Play incelemecisi koda ulaşamadığı için
// ortam değişkeninde tanımlı numaralarda kod sabittir ve mesaj gitmez. Kod sınırlar için gönderilmiş sayılır: bekleme, saatlik
// sınır, deneme, telefon kilidi ve platform bütçesi diğer numaralardaki gibi işler (sabit kod tahminle bulunamaz). Platform girişi (AdminLogin) inceleme koduna kapalıdır.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class OtpReviewTests(PostgresFixture db) : IAsyncLifetime
{
    private const string ReviewCode = "482915";
    private static readonly PhoneNumber ReviewPhone = PhoneNumber.Parse("+905550000090");
    private static readonly PhoneNumber OtherPhone = PhoneNumber.Parse("+905550000091");

    private ServiceProvider _services = null!;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private FakeClock Clock => (FakeClock)_services.GetRequiredService<IClock>();

    public async ValueTask InitializeAsync()
    {
        await using (var connection = await db.OpenMigratorConnectionAsync(Ct))
        {
            await using var command = new NpgsqlCommand(
                "TRUNCATE identity.otp_challenges, identity.otp_budget_alerts, notifications.notification_outbox", connection);
            await command.ExecuteNonQueryAsync(Ct);
        }

        var settings = new Dictionary<string, string?>(db.Settings(), StringComparer.Ordinal)
        {
            ["Auth:Otp:ReviewPhones"] = "+905550000090",
            ["Auth:Otp:ReviewCode"] = ReviewCode,
        };
        var configuration = new ConfigurationBuilder().AddInMemoryCollection(settings).Build();
        _services = db.CreateServices(configure: s => s.AddIdentityModule(configuration).AddNotificationsModule(configuration).AddCustomersModule().AddTenancyModule(configuration));
    }

    public async ValueTask DisposeAsync() => await _services.DisposeAsync();

    [Theory]
    [InlineData(nameof(OtpPurpose.ManageLogin))]
    [InlineData(nameof(OtpPurpose.CustomerLogin))]
    [InlineData(nameof(OtpPurpose.ManageSignup))]
    [InlineData(nameof(OtpPurpose.AccountDeletion))]
    public async Task ReviewPhone_VerifiesWithFixedCode_WithoutMessage(string purposeName)
    {
        var purpose = Enum.Parse<OtpPurpose>(purposeName);
        var issued = (await RequestAsync(ReviewPhone, purpose)).Value;

        (await ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox")).ShouldBe(0, "mesaj gitmez");
        (await ScalarAsync<bool>($"SELECT delivered FROM identity.otp_challenges WHERE id = '{issued.OtpId}'")).ShouldBeTrue(
            "sınırlar için gönderilmiş sayılır");
        var verified = await VerifyAsync(issued.OtpId, ReviewCode, purpose);
        verified.Value.PhoneE164.ShouldBe(ReviewPhone.E164);
        (await VerifyAsync(issued.OtpId, ReviewCode, purpose)).Error!.Code.ShouldBe(ErrorCodes.OtpInvalid, "tek kullanımlık");
    }

    [Fact]
    public async Task OtherPhone_StillGetsRandomCodeByMessage()
    {
        var issued = (await RequestAsync(OtherPhone, OtpPurpose.ManageLogin)).Value;

        var sent = await ScalarAsync<string>("SELECT payload->>'kod' FROM notifications.notification_outbox LIMIT 1");
        if (!string.Equals(sent, ReviewCode, StringComparison.Ordinal))
        {
            (await VerifyAsync(issued.OtpId, ReviewCode, OtpPurpose.ManageLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpInvalid);
        }

        (await VerifyAsync(issued.OtpId, sent, OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue();
    }

    [Fact]
    public async Task ReviewPhone_PlatformLogin_DoesNotAcceptFixedCode()
    {
        var issued = (await InRequestAsync(s => s.RequestAsync(ReviewPhone, OtpPurpose.AdminLogin, deliver: false, Ct), r => r.IsSuccess)).Value;

        (await VerifyAsync(issued.OtpId, ReviewCode, OtpPurpose.AdminLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpInvalid);
    }

    [Fact]
    public async Task ReviewPhone_WrongGuesses_LockAndCountTowardHourlyLimit()
    {
        var issued = (await RequestAsync(ReviewPhone, OtpPurpose.ManageLogin)).Value;
        for (var i = 0; i < 5; i++)
        {
            await VerifyAsync(issued.OtpId, "000000", OtpPurpose.ManageLogin);
        }

        (await VerifyAsync(issued.OtpId, ReviewCode, OtpPurpose.ManageLogin)).Error!.Code.ShouldBe(ErrorCodes.OtpAttemptsExceeded);
        (await RequestAsync(ReviewPhone, OtpPurpose.CustomerLogin)).Error!.Code.ShouldBe(
            ErrorCodes.OtpAttemptsExceeded, "kilit telefon başına, bütün amaçlarda");

        Clock.Advance(Duration.FromMinutes(5));
        for (var i = 0; i < 4; i++)
        {
            (await RequestAsync(ReviewPhone, OtpPurpose.ManageLogin)).IsSuccess.ShouldBeTrue($"istek {i + 2}");
            Clock.Advance(Duration.FromSeconds(61));
        }

        (await RequestAsync(ReviewPhone, OtpPurpose.ManageLogin)).Error!.Code.ShouldBe(ErrorCodes.RateLimited, "saatte en çok 5 kod");
    }

    private Task<Result<OtpIssued>> RequestAsync(PhoneNumber phone, OtpPurpose purpose) =>
        InRequestAsync(service => service.RequestAsync(phone, purpose, Ct), r => r.IsSuccess);

    private Task<Result<VerifiedOtp>> VerifyAsync(Guid otpId, string code, OtpPurpose purpose) =>
        InRequestAsync(service => service.VerifyAsync(otpId, code, purpose, Ct), r => r.IsSuccess);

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

    private async Task<T> ScalarAsync<T>(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(sql, connection);
        return (T)(await command.ExecuteScalarAsync(Ct))!;
    }
}
