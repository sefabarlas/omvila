namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Müşteri kartı "SMS gönder" şablonu (sözleşme CustomerSmsTemplate).</summary>
public enum CustomerSmsKind
{
    /// <summary>Randevu hatırlatma (appointment.reminder, çeşit manual).</summary>
    AppointmentReminder,

    /// <summary>Randevu bağlantısı (appointment.link, /r/).</summary>
    AppointmentLink,

    /// <summary>Kapora hatırlatma (deposit.awaiting; manageRemindDeposit ile aynı).</summary>
    DepositReminder,
}
