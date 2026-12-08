using System.Text.RegularExpressions;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Omvila.TestKit;
using Serilog.Events;

namespace Omvila.Api.IntegrationTests;

// Kural: guvenlik-kvkk.md (telefon, ad, IBAN, not, OTP günlükte yok) ancak gerçek günlük denetlenirse sınanır. Host Serilog
// kullanır ve ILoggerProvider'a yazmaz; eski test yakalayıcısı bu yüzden hiçbir satır görmüyordu. Bu testler SerilogCapture'ın
// Host'un gerçek Serilog hattına bağlı olduğunu kanıtlar: bilerek kişisel veri içeren satır yakalanmalı, gerçek iş yolunun
// (OTP SMS'i, A3 #4) günlüğü de görünmeli ve telefon ile kodu taşımamalı. Biri kırılırsa "günlüğe yazılmaz" denetimleri
// boşa geçiyor demektir.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class SerilogCaptureTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Phone = "+905321234567";
    private const string DispatchSmsJob = "Omvila.Modules.Notifications.Jobs.DispatchNotifications, Omvila.Modules.Notifications";
    private readonly SerilogCapture _logs = new();
    private OmvilaApiFactory _factory = null!;

    public ValueTask InitializeAsync()
    {
        _factory = new OmvilaApiFactory(db, logs: _logs);
        return ValueTask.CompletedTask;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public void ApplicationLogger_WritesToCapture_InProductionConsoleFormat()
    {
        var logger = _factory.Services.GetRequiredService<ILogger<SerilogCaptureTests>>();

#pragma warning disable CA1848, CA2254 // Bilerek kişisel veri yazan tek seferlik test satırı.
        logger.LogWarning("Bilerek sızdırılan {Phone} {Name} {Note}", Phone, "Ayşe Yılmaz", "Kısa saç sever");
#pragma warning restore CA1848, CA2254

        var captured = _logs.Events.Single(e => e.MessageTemplate.Text.StartsWith("Bilerek sızdırılan", StringComparison.Ordinal));
        captured.Level.ShouldBe(LogEventLevel.Warning);
        _logs.Text.ShouldContain(Phone);
        _logs.Text.ShouldContain("Ayşe Yılmaz", Case.Sensitive, "Türkçe karakter JSON'da kaçışsız");
        _logs.Text.ShouldContain("Kısa saç sever");
        Should.Throw<ShouldAssertException>(() => _logs.ShouldNotContainAny(Phone));
    }

    [Fact]
    public async Task FakeSmsDispatch_IsCaptured_WithoutPhoneOrOtpCode()
    {
        await ManageApi.ResetAsync(db);
        var api = new ManageApi(_factory, db);
        (await api.SendAsync(HttpMethod.Post, "/api/v1/manage/auth/otp/request", new { phone = "0532 123 45 67", purpose = "Signup" })).Status.ShouldBe(202);
        var code = await api.ScalarAsync<string>("SELECT payload->>'kod' FROM notifications.notification_outbox WHERE event_code = 'otp.code'");

        await api.RunJobAsync(DispatchSmsJob);

        // Gönderim gerçek iş yolundan günlüğe düştü (sahte sağlayıcı Testing'de yalnız kayıt kimliğini yazar).
        _logs.Events.ShouldContain(e => e.MessageTemplate.Text.StartsWith("[FakeSms] infra.dev_sms_log", StringComparison.Ordinal));
        _logs.ShouldNotContainAny(Phone, "0532 123 45 67", "5321234567");
        // Kod 6 rakam: zaman damgası veya kimlik içindeki rastlantısal eşleşme sayılmasın diye rakam/harf sınırlı aranır.
        Regex.IsMatch(_logs.Text, $@"(?<![\p{{L}}\p{{N}}]){code}(?![\p{{L}}\p{{N}}])", RegexOptions.None, TimeSpan.FromSeconds(1))
            .ShouldBeFalse("OTP kodu günlüğe yazılmaz");
    }

    [Fact]
    public void EmptyCapture_FailsNoPersonalDataCheck() =>
        Should.Throw<ShouldAssertException>(() => new SerilogCapture().ShouldNotContainAny(Phone));
}
