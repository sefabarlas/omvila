using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Müşteriye salon adına randevu e-postaları (T-149): onaylandı (B1; doğrudan onay ve salonun talep onayı), talep alındı (D1), saat değişti (D2), iptal edildi (D3: salon
/// iptali, onaylanmayan talep, onay süresi dolan talep). Yalnız kişinin e-postası varsa (<see cref="ICustomerDirectory.GetAppointmentEmailAsync"/>)
/// ve SMS ile aynı koşullarda ("Müşteriye bildir" kapalıysa yazılmaz; seride yalnız ilk onay). Kapora gelmedi iptali yalnız SMS'tir
/// (bildirimler.md: kapora mesajları SMS). SMS ve push'tan bağımsız işleyicidir: e-posta düşerse yalnız bu yeniden denenir.
/// </summary>
internal sealed class EmailCustomerAboutAppointment(
    AppointmentSms sms, IPublicBookingQueries booking, ICustomerDirectory customers, IEmailSender email)
    : IIntegrationEventHandler<AppointmentConfirmed>,
      IIntegrationEventHandler<AppointmentApproved>,
      IIntegrationEventHandler<AppointmentRequested>,
      IIntegrationEventHandler<AppointmentRescheduled>,
      IIntegrationEventHandler<AppointmentCancelledBySalon>,
      IIntegrationEventHandler<AppointmentDeclined>,
      IIntegrationEventHandler<AppointmentApprovalExpired>
{
    private const string ApprovalExpiredReason = "ApprovalExpired";

    public async Task HandleAsync(AppointmentConfirmed integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        if (!e.NotifyCustomer || (e.SeriesId is not null && !e.IsSeriesStart))
        {
            return;
        }

        await SendAsync(e.BrandId, e.AppointmentId, c => c.IsConfirmed, (to, c, a) => CustomerEmailTemplates.Confirmed(to, a), ct);
    }

    // Kural: durum-makinesi.md A2 (salon talebi onayladı): "Randevunuz onaylandı" e-postası (kaporası bekleyen onay hariç).
    public Task HandleAsync(AppointmentApproved integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        return SendAsync(integrationEvent.BrandId, integrationEvent.AppointmentId, c => c.IsConfirmed, (to, c, a) => CustomerEmailTemplates.Confirmed(to, a), ct);
    }

    public Task HandleAsync(AppointmentRequested integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        return SendAsync(
            integrationEvent.BrandId,
            integrationEvent.AppointmentId,
            c => c.IsPendingApproval,
            (to, c, a) => CustomerEmailTemplates.Requested(to, a, c.Appointment.Deposit is { } d ? StaffText.Amount(d.Amount.AmountMinor) : null),
            ct);
    }

    public Task HandleAsync(AppointmentRescheduled integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        return !e.NotifyCustomer
            ? Task.CompletedTask
            : SendAsync(
                e.BrandId,
                e.AppointmentId,
                c => c.IsConfirmed || c.IsPendingApproval,
                (to, c, a) => CustomerEmailTemplates.Rescheduled(
                    to, a, e.PreviousStartUtc.InZone(c.Zone).LocalDateTime, !string.Equals(e.ChangedBy, "Customer", StringComparison.Ordinal)),
                ct);
    }

    public Task HandleAsync(AppointmentCancelledBySalon integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        return !e.NotifyCustomer
            ? Task.CompletedTask
            : SendAsync(e.BrandId, e.AppointmentId, Cancelled, (to, c, a) => CustomerEmailTemplates.Cancelled(to, a, e.DepositReceived), ct);
    }

    public Task HandleAsync(AppointmentDeclined integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        return SendAsync(integrationEvent.BrandId, integrationEvent.AppointmentId, Cancelled, (to, c, a) => CustomerEmailTemplates.Cancelled(to, a, false), ct);
    }

    public Task HandleAsync(AppointmentApprovalExpired integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        return !string.Equals(e.Reason, ApprovalExpiredReason, StringComparison.Ordinal)
            ? Task.CompletedTask
            : SendAsync(e.BrandId, e.AppointmentId, Cancelled, (to, c, a) => CustomerEmailTemplates.Cancelled(to, a, false), ct);
    }

    private static bool Cancelled(AppointmentSmsContext context) => string.Equals(context.Appointment.Status, "Cancelled", StringComparison.Ordinal);

    private async Task SendAsync(
        Guid brandId,
        Guid appointmentId,
        Func<AppointmentSmsContext, bool> stillApplies,
        Func<string, AppointmentSmsContext, CustomerAppointmentEmail, EmailMessage> build,
        CancellationToken ct)
    {
        var context = await sms.LoadAsync(brandId, appointmentId, ct);
        if (context is null || !stillApplies(context)
            || await customers.GetAppointmentEmailAsync(brandId, context.Appointment.BrandCustomerId, ct) is not { Length: > 0 } to)
        {
            return;
        }

        await email.SendAsync(build(to, context, Data(context)), ct);
    }

    private CustomerAppointmentEmail Data(AppointmentSmsContext context)
    {
        var branch = context.Branch;
        var appointment = context.Appointment;
        var firstName = context.Customer?.FullName.Split(' ', StringSplitOptions.RemoveEmptyEntries).FirstOrDefault() ?? string.Empty;
        var directions = branch is { Latitude: { } lat, Longitude: { } lon }
            ? new Uri(string.Create(CultureInfo.InvariantCulture, $"https://www.google.com/maps/search/?api=1&query={lat},{lon}"))
            : null;
        return new CustomerAppointmentEmail(
            branch.BrandName,
            string.IsNullOrWhiteSpace(branch.District) ? branch.AddressLine : $"{branch.AddressLine}, {branch.District}",
            firstName,
            appointment.StartUtc.InZone(context.Zone).LocalDateTime,
            appointment.ServiceNames,
            appointment.StaffNames,
            appointment.ManageAccessCode is { } code ? booking.AppointmentPageUrl(code) : null,
            directions,
            booking.BookingPageUrl(branch.BrandSlug));
    }
}
