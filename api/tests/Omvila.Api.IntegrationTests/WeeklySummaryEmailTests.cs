using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: brif C9 (T-146): haftalık özet pazartesi 09:00–10:00 (markanın saat dilimi), marka ve hafta başına bir kez; işletme
// kapattıysa (weeklySummaryEmailEnabled, T-145) veya marka etkin değilse gitmez; boş haftada sayı gösterilmez.
// Saat: 2026-11-25 09:00Z (Çarşamba); 2026-11-30 Pazartesi 09:30 İstanbul = 06:30Z.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class WeeklySummaryEmailTests(PostgresFixture db) : IAsyncLifetime
{
    private const string QueueJob = "Omvila.Modules.Notifications.Jobs.QueueWeeklySummaries, Omvila.Modules.Notifications";
    private const string SettingsPath = "/api/v1/manage/brand/notification-settings";
    private static readonly int[] Reminders = [1440, 120];

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187731", "Kuaför Defne");
        await _api.ScalarAsync<int>("UPDATE tenancy.brands SET email = 'salon@example.com', status = 'Active' RETURNING 1");
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task MondayMorning_EmptyWeek_SentOncePerWeek()
    {
        await AdvanceToAsync(Instant.FromUtc(2026, 11, 30, 6, 30));
        await RunAsync();
        await RunAsync();

        var mail = Emails().ShouldHaveSingleItem();
        mail.EventCode.ShouldBe("owner.weekly_summary");
        mail.Subject.ShouldBe("Geçen hafta Kuaför Defne: randevu yok");
        mail.TextBody.ShouldContain("23 Kasım – 29 Kasım haftasında randevu kaydı yok");
        mail.TextBody.ShouldContain("Haftalık özeti salon panelinde Ayarlar › Bildirimler altından kapatabilirsiniz.");
    }

    [Fact]
    public async Task OutsideMondayNineToTen_NotQueued()
    {
        await AdvanceToAsync(Instant.FromUtc(2026, 11, 30, 8, 0)); // Pazartesi 11:00 İstanbul
        await RunAsync();
        await AdvanceToAsync(Instant.FromUtc(2026, 12, 1, 6, 30)); // Salı 09:30
        await RunAsync();

        Emails().ShouldBeEmpty();
    }

    [Fact]
    public async Task TurnedOff_OrBrandNotActive_NotSent()
    {
        var settings = await _api.GetAsync(SettingsPath, _token);
        (await _api.WriteAsync(
            HttpMethod.Put, SettingsPath, new { reminderOffsetsMinutes = Reminders, reviewInviteEnabled = true, weeklySummaryEmailEnabled = false },
            _token, settings.ETag)).Status.ShouldBe(200);
        await AdvanceToAsync(Instant.FromUtc(2026, 11, 30, 6, 30));
        await RunAsync();
        Emails().ShouldBeEmpty();

        await _api.ScalarAsync<int>("UPDATE tenancy.brand_settings SET weekly_summary_email_enabled = true RETURNING 1");
        await _api.ScalarAsync<int>("UPDATE tenancy.brands SET status = 'Onboarding' RETURNING 1");
        await RunAsync();
        Emails().ShouldBeEmpty();
    }

    private async Task RunAsync()
    {
        await _api.RunJobAsync(QueueJob);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
    }

    private List<EmailMessage> Emails() =>
        _factory.Services.GetRequiredService<FakeEmailSender>().Sent.Where(e => string.Equals(e.EventCode, "owner.weekly_summary", StringComparison.Ordinal)).ToList();

    private Task AdvanceToAsync(Instant target)
    {
        var now = _factory.Clock.GetCurrentInstant();
        if (target > now)
        {
            _factory.Clock.Advance(target - now);
        }

        return Task.CompletedTask;
    }
}
