using NodaTime;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Kapora SMS'leri (bildirimler.md deposit.awaiting, deposit.not_received). Kapora mesajında push denenmez (WhatsApp, sonra SMS)
/// ve hemen gider (sessiz saatte kaydırılmaz). IBAN, alıcı ve havale süresi randevuda tutulmaz; güncel aktif hesaptan
/// okunur (V10). IBAN ve alıcı adı yalnız outbox satırına yazılır, günlüğe yazılmaz.
/// </summary>
internal sealed class DepositSms(AppointmentSms sms, IBrandBankAccounts bankAccounts, IClock clock)
{
    /// <summary>
    /// "{salon}: {tarih} {saat} için {tutar} TL kaporayı {süre} içinde gönderin. IBAN …" (oluşturma, A13 ve "Hatırlat"); süre
    /// kalan süredir. Hesap pasifleştiyse yazılmaz. Çağıran <see cref="AppointmentSms.CanText"/>'i denetlemiş olmalı.
    /// </summary>
    // Kural: bildirimler.md deposit.awaiting; V2 (aşımda alıcı adı kırpılır, IBAN boşluksuz)
    public async Task<bool> EnqueueAwaitingAsync(AppointmentSmsContext context, AwaitedDepositInfo deposit, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(context);
        ArgumentNullException.ThrowIfNull(deposit);
        if (await AwaitingValuesAsync(context, deposit, maskIban: false, ct) is not { } values)
        {
            return false;
        }

        await sms.EnqueueAsync(context, NotificationEvents.DepositAwaiting, values, ct);
        return true;
    }

    /// <summary>
    /// deposit.awaiting değişkenleri (kalan süreyle); aktif hesap yoksa null. <paramref name="maskIban"/> panel önizlemesi içindir
    /// (müşteri kartı "SMS gönder", T-140): IBAN maskeli yazılır; gönderilen metin her zaman tam IBAN'lıdır.
    /// </summary>
    public async Task<Dictionary<string, string>?> AwaitingValuesAsync(
        AppointmentSmsContext context, AwaitedDepositInfo deposit, bool maskIban, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(context);
        ArgumentNullException.ThrowIfNull(deposit);
        if (await bankAccounts.GetActiveAsync(context.BrandId, ct) is not { } account)
        {
            return null;
        }

        var start = context.Appointment.StartUtc;
        var values = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["salon"] = context.Branch.BrandName,
            ["tarih"] = AppointmentSms.Date(context, start),
            ["saat"] = AppointmentSms.Time(context, start),
            ["tutar"] = SmsFormat.Amount(deposit.Amount.AmountMinor),
            ["süre"] = SmsFormat.Duration(deposit.DueUtc - clock.GetCurrentInstant()),
            ["iban"] = maskIban ? account.Iban.Masked : account.Iban.Value,
            ["alıcı"] = account.AccountHolderName,
            ["kod"] = deposit.TransferCode,
        };

        // Yalnız WhatsApp şablonunda ("Havaleyi yaptıysanız buradan bildirin"); SMS metninde bağlantı yoktur.
        if (sms.ManageLink(context) is { } link)
        {
            values["bağlantı"] = link;
        }

        return values;
    }

    /// <summary>
    /// A5 (kapora vardı): "{salon}: {tutar} TL kapora {süre} içinde gelmediği için {tarih} {saat} randevunuz iptal edildi…".
    /// Süre markanın havale süresidir (aktif hesap; hesap pasifleştiyse varsayılan TransferWindowMinutes; T-83). Tarih ve saat
    /// iptal edilen talebinkidir.
    /// </summary>
    // Kural: bildirimler.md deposit.not_received; durum-makinesi.md A5
    public async Task EnqueueNotReceivedAsync(AppointmentSmsContext context, Instant startUtc, long amountMinor, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(context);
        var window = (await bankAccounts.GetActiveAsync(context.BrandId, ct))?.TransferWindowMinutes ?? PlatformDefaults.TransferWindowMinutes;
        var values = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["salon"] = context.Branch.BrandName,
            ["tutar"] = SmsFormat.Amount(amountMinor),
            ["süre"] = SmsFormat.Duration(Duration.FromMinutes(window)),
            ["tarih"] = AppointmentSms.Date(context, startUtc),
            ["saat"] = AppointmentSms.Time(context, startUtc),
        };
        await sms.EnqueueAsync(context, NotificationEvents.DepositNotReceived, values, ct);
    }
}
