using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Email;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-13 kabul kriterleri 5, 7, 10 ve sistem işleri tablosu (durum-makinesi.md § 8, § 10; bildirimler.md owner.brand_suspended,
// owner.brand_reopened).
public sealed partial class BrandSuspensionTests
{
    private const string AdvanceJob = "Omvila.Modules.Platform.Jobs.AdvanceSubscriptionStatuses, Omvila.Modules.Platform";
    private static readonly string[] WaitlistDates = ["2026-11-30"];
    private const string DispatchSmsJob = "Omvila.Modules.Notifications.Jobs.DispatchNotifications, Omvila.Modules.Notifications";

    [Fact]
    public async Task Criterion5_CustomerCannotBookOrReschedule_ButSeesCancelsAndIsReminded()
    {
        var booking = await PrepareBookingAsync();
        await SetStatusAsync("Active");
        var code = await CodeAsync(await BookAsync(booking, "2026-11-27T10:00:00Z", notify: true));
        var kept = await BookAsync(booking, "2026-11-27T13:00:00Z", notify: true);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await LinkAsync(code)).Body.GetProperty("canReschedule").GetBoolean().ShouldBeTrue();
        (await SuspendAsync()).Status.ShouldBe(200);

        Code(await _api.SendAsync(HttpMethod.Get, $"/api/v1/public/branches/{_branch}/catalog", null)).ShouldBe("booking_disabled");
        var shown = await LinkAsync(code);
        shown.Status.ShouldBe(200, shown.Body.ToString());
        shown.Body.GetProperty("canCancel").GetBoolean().ShouldBeTrue();
        shown.Body.GetProperty("canReschedule").GetBoolean().ShouldBeFalse();
        shown.Body.TryGetProperty("rescheduleDeadlineUtc", out _).ShouldBeFalse("süre geçmedi; saat değişikliği kapalı");

        var link = $"/api/v1/public/appointments/{code}";
        var slots = await _api.SendAsync(HttpMethod.Post, $"{link}/availability/slots", new { date = "2026-11-28" });
        slots.Status.ShouldBe(403);
        Code(slots).ShouldBe("booking_disabled");
        var moved = await _api.SendAsync(HttpMethod.Post, $"{link}/reschedule", new { startUtc = "2026-11-28T10:00:00Z" }, headers: IfMatch(shown.ETag));
        moved.Status.ShouldBe(403);
        Code(moved).ShouldBe("booking_disabled");
        (await _api.SendAsync(HttpMethod.Post, $"{link}/cancel", new { reason = "PlanChanged" }, headers: IfMatch(shown.ETag))).Status.ShouldBe(200);

        _factory.Clock.Reset(Instant.FromUtc(2026, 11, 26, 13, 1));
        await _api.RunJobAsync(DispatchSmsJob);
        (await _api.ScalarAsync<long>($"""
            SELECT count(*) FROM notifications.notification_outbox
            WHERE event_code = 'appointment.reminder' AND reference_id = '{kept}' AND status = 'Sent'
            """)).ShouldBe(1, "K5: hatırlatma askıda da gider");

        (await ReopenAsync()).Status.ShouldBe(200);
        (await LinkAsync(await CodeAsync(kept))).Body.GetProperty("canReschedule").GetBoolean().ShouldBeTrue();
    }

    [Fact]
    public async Task Jobs_NoSeriesGrowth_NoWaitlistOffer_NoStaffPush_WhileSuspended()
    {
        var booking = await PrepareBookingAsync();
        await SetStatusAsync("Active");
        var first = await CodeAsync(await BookAsync(booking, "2026-11-30T10:00:00Z", notify: true));
        var second = await CodeAsync(await BookAsync(booking, "2026-11-30T13:00:00Z", notify: true));
        var third = await CodeAsync(await BookAsync(booking, "2026-11-30T15:00:00Z", notify: true));
        var series = await PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _branch,
            brandCustomerId = booking.Customer,
            channel = "Phone",
            startUtc = "2026-12-01T10:00:00Z",
            items = new[] { new { serviceId = booking.Service, staffId = _staff } },
            notifyCustomer = false,
            recurrence = new { frequency = "Weekly", intervalWeeks = 1 },
        });
        series.Status.ShouldBe(201, series.Body.ToString());
        await CancelAsync(first);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await StaffPushAsync("Pending")).ShouldBe(1, "denetim: açık markada push yazılır");

        var waiting = await PostAsync("/api/v1/manage/waitlist", new
        {
            branchId = _branch,
            newCustomer = new { fullName = "Nur Ateş", phone = "+905550009911" },
            preferences = new { serviceIds = new[] { booking.Service }, acceptOtherStaff = false, dates = WaitlistDates, timeWindows = Array.Empty<string>() },
        });
        waiting.Status.ShouldBe(201, waiting.Body.ToString());
        (await SuspendAsync()).Status.ShouldBe(200);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await StaffPushAsync("Cancelled")).ShouldBe(1, "bekleyen personel push'u düşer");

        await CancelAsync(second);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await StaffPushAsync("Pending")).ShouldBe(0);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.waitlist_offers")).ShouldBe(0);
        (await ReopenAsync()).Status.ShouldBe(200);
        await CancelAsync(third);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.waitlist_offers")).ShouldBe(1, "denetim: açık markada teklif gider");
        (await SuspendAsync()).Status.ShouldBe(200);

        var before = await _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.appointments");
        _factory.Clock.Reset(Instant.FromUtc(2026, 12, 9, 9, 0));
        await _api.RunJobAsync(ManageApi.ExtendRecurringSeriesJob);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.appointments")).ShouldBe(before);
        (await ReopenAsync()).Status.ShouldBe(200);
        await _api.RunJobAsync(ManageApi.ExtendRecurringSeriesJob);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.appointments")).ShouldBeGreaterThan(before, "açılınca kaldığı günden sürer");
    }

    [Fact]
    public async Task Criterion7And10_SubscriptionPauses_OneEmailPerTransition_WithNoteNotReason()
    {
        await _api.ScalarAsync<int>("UPDATE tenancy.brands SET email = 'salon@example.com' RETURNING 1");
        _factory.Clock.Reset(Instant.FromUtc(2026, 11, 30, 9, 0));
        (await SuspendAsync()).Status.ShouldBe(200);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        var suspended = Emails().ShouldHaveSingleItem();
        suspended.EventCode.ShouldBe("owner.brand_suspended");
        suspended.To.ShouldBe("salon@example.com");
        suspended.TextBody.ShouldContain(Message);
        suspended.HtmlBody.ShouldNotContain(Reason);

        // Deneme 9 Aralık'ta bitecekti; askıda süre işlemez.
        _factory.Clock.Reset(Instant.FromUtc(2026, 12, 12, 9, 0));
        await _api.RunJobAsync(AdvanceJob);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        Emails().Count.ShouldBe(1, "askıda abonelik e-postası gitmez");
        TrialDaysLeft(await DetailAsync()).ShouldBe(9);

        var reopened = await ReopenAsync();
        reopened.Status.ShouldBe(200, reopened.Body.ToString());
        TrialDaysLeft(reopened).ShouldBe(9);
        reopened.Body.GetProperty("subscription").GetProperty("trialEndsOn").GetString().ShouldBe("2026-12-21");
        await _api.RunJobAsync(AdvanceJob);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        Emails().Count.ShouldBe(2);
        var mail = Emails().Single(e => string.Equals(e.EventCode, "owner.brand_reopened", StringComparison.Ordinal));
        mail.TextBody.ShouldContain("Deneme süreniz: 9 gün kaldı");
        mail.HtmlBody.ShouldNotContain("Ödeme geldi", Case.Sensitive, "iç neden e-postada yok");
    }

    private static int TrialDaysLeft(ManageApi.Response detail) => detail.Body.GetProperty("subscription").GetProperty("trialDaysLeft").GetInt32();

    private static Dictionary<string, string> IfMatch(string? etag) => new(StringComparer.Ordinal) { ["If-Match"] = etag! };

    private IReadOnlyCollection<EmailMessage> Emails() => _factory.Services.GetRequiredService<FakeEmailSender>().Sent;

    private Task<string> CodeAsync(string appointmentId) =>
        _api.ScalarAsync<string>($"SELECT code FROM scheduling.appointment_access_codes WHERE appointment_id = '{appointmentId}'");

    private Task<ManageApi.Response> LinkAsync(string code) => _api.SendAsync(HttpMethod.Get, $"/api/v1/public/appointments/{code}", null);

    private async Task CancelAsync(string code) =>
        (await _api.SendAsync(
            HttpMethod.Post, $"/api/v1/public/appointments/{code}/cancel", new { reason = "PlanChanged" }, headers: IfMatch((await LinkAsync(code)).ETag)))
        .Status.ShouldBe(200);

    private Task<long> StaffPushAsync(string status) =>
        _api.ScalarAsync<long>($"SELECT count(*) FROM notifications.notification_outbox WHERE event_code LIKE 'staff.%' AND status = '{status}'");
}
