using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Scheduling.Features.Deposits;
using Omvila.Modules.Scheduling.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Features.CustomerSms;

/// <summary>
/// Müşteri kartı "SMS gönder" (sözleşme manageGetCustomerSmsOptions, manageSendCustomerSms; T-140). Ürün sahibi kararı
/// (1 Aralık 2026): şablondan seçmeli, serbest metin yok; yalnız bilgilendirme şablonları. Uygun randevu: hatırlatmada en
/// yakın onaylı gelecek randevu, bağlantıda en yakın onaylı veya onay bekleyen gelecek randevu (kapsam calendar.view; personel
/// yalnız kendi randevuları), kaporada kapora beklenen en yakın talep (kapsam appointment.deposit.mark). Kapora hatırlatması
/// <see cref="DepositFollowUps.RemindAsync"/>'in aynısıdır (randevu başına bir kez, geçmişe DepositReminded); hatırlatma ve
/// bağlantı Notifications <see cref="ICustomerSmsDrafts"/> ile outbox'a yazılır ve randevu geçmişine yazılmaz.
/// </summary>
internal sealed class CustomerSmsSender(
    SchedulingDbContext db,
    ICustomerDirectory customers,
    ICustomerSmsDrafts drafts,
    ICreditLedger credits,
    ISubscriptionQueries subscriptions,
    ITenantQueries tenants,
    IPermissionResolver permissions,
    DepositFollowUps deposits,
    StaffPermissionGate gate,
    IClock clock)
{
    private static readonly CustomerSmsKind[] Order =
        [CustomerSmsKind.AppointmentReminder, CustomerSmsKind.AppointmentLink, CustomerSmsKind.DepositReminder];

    // Kural: T-140; roller-yetkiler.md customer.view, calendar.view (K), appointment.deposit.mark (Ş)
    public async Task<Result<CustomerSmsOptions>> GetOptionsAsync(Guid brandId, Guid brandCustomerId, ClaimsPrincipal user, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(user);
        if (await CustomerAsync(brandId, brandCustomerId, ct) is not { } customer)
        {
            return Error.NotFound();
        }

        var balance = await credits.GetBalanceAsync(brandId, ct);
        var readOnly = await subscriptions.GetBannerAsync(brandId, ct) is { BlocksNewWork: true };
        var canText = CanText(customer);
        var now = clock.GetCurrentInstant();
        var upcoming = await UpcomingAsync(brandCustomerId, now, ct);
        var options = new List<CustomerSmsTemplateOption>(Order.Length);
        foreach (var kind in Order)
        {
            var name = kind.ToString();
            if (readOnly)
            {
                options.Add(new CustomerSmsTemplateOption(name, false, CustomerSmsUnavailableReasons.SubscriptionReadOnly));
                continue;
            }

            if (await AccessAsync(brandId, user, kind, ct) is not { } access)
            {
                options.Add(new CustomerSmsTemplateOption(name, false, CustomerSmsUnavailableReasons.NotPermitted));
                continue;
            }

            if (!canText)
            {
                options.Add(new CustomerSmsTemplateOption(name, false, CustomerSmsUnavailableReasons.CustomerSmsUnavailable));
                continue;
            }

            var (appointment, reason) = Pick(kind, upcoming.Where(access.Covers), now);
            var draft = appointment is null ? null : await drafts.DraftAsync(brandId, appointment.Id, kind, ct);
            if (appointment is null || draft is null)
            {
                options.Add(new CustomerSmsTemplateOption(name, false, reason ?? CustomerSmsUnavailableReasons.NoEligibleAppointment));
                continue;
            }

            options.Add(new CustomerSmsTemplateOption(
                name,
                true,
                AppointmentId: appointment.Id,
                AppointmentStartUtc: appointment.StartUtc,
                TimeZone: await tenants.GetBranchTimeZoneAsync(brandId, appointment.BranchId, ct) ?? PlatformDefaults.DefaultTimeZoneId,
                PreviewText: draft.PreviewText,
                Credits: draft.Credits,
                DeferredUntilUtc: draft.DeferredUntilUtc));
        }

        return new CustomerSmsOptions(balance, options);
    }

    /// <summary>
    /// "SMS'i gönder": 404 kart → 400 gövde → 403 salt okunur (K5) → 403 izin (kapora) → 409 customer_sms_unavailable →
    /// randevu (verildiyse kapsamda ve müşterinin olmalı, değilse 404; uygun değilse 409 no_eligible_appointment) → kontör
    /// (409 insufficient_credits; hiçbir şey yazılmaz) → outbox. Kaporada kalan denetimler "Hatırlat" ile aynıdır.
    /// </summary>
    // Kural: T-140; T-118 (8) K5 (salonun başlattığı SMS salt okunurda kapalı)
    public async Task<Result<CustomerSmsSendResult>> SendAsync(
        Guid brandId, Guid brandCustomerId, CustomerSmsSendRequest body, ClaimsPrincipal user, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(user);
        if (await CustomerAsync(brandId, brandCustomerId, ct) is not { } customer)
        {
            return Error.NotFound();
        }

        if (body.Template is null || !Enum.TryParse<CustomerSmsKind>(body.Template, ignoreCase: false, out var kind) || !Enum.IsDefined(kind))
        {
            return Error.Validation("template", body.Template is null ? "required" : "invalid_format");
        }

        if (await subscriptions.GetBannerAsync(brandId, ct) is { BlocksNewWork: true })
        {
            return Error.Forbidden(ErrorCodes.SubscriptionReadOnly);
        }

        if (await AccessAsync(brandId, user, kind, ct) is not { } access)
        {
            return Error.Forbidden();
        }

        if (!CanText(customer))
        {
            return Error.Conflict(ErrorCodes.CustomerSmsUnavailable);
        }

        var now = clock.GetCurrentInstant();
        var resolved = await ResolveAsync(brandCustomerId, body.AppointmentId, kind, access, now, ct);
        if (!resolved.IsSuccess)
        {
            return resolved.Error;
        }

        var appointment = resolved.Value;
        if (kind == CustomerSmsKind.DepositReminder)
        {
            var reminded = await deposits.RemindAsync(appointment.Id, access, userId, ct);
            return reminded.IsSuccess ? new CustomerSmsSendResult(kind.ToString(), appointment.Id) : reminded.Error;
        }

        if (!IsEligible(kind, appointment, now) || await drafts.DraftAsync(brandId, appointment.Id, kind, ct) is not { } draft)
        {
            return Error.Conflict(ErrorCodes.NoEligibleAppointment);
        }

        if (await credits.GetBalanceAsync(brandId, ct) < draft.Credits)
        {
            return Error.Conflict(ErrorCodes.InsufficientCredits);
        }

        var queued = await drafts.EnqueueAsync(brandId, appointment.Id, kind, ct);
        return queued is null
            ? Error.Conflict(ErrorCodes.NoEligibleAppointment)
            : new CustomerSmsSendResult(kind.ToString(), appointment.Id, queued.DeferredUntilUtc);
    }

    // Verilen randevu müşterinin ve kapsamın olmalı (değilse 404); verilmezse şablona uygun en yakın randevu (yoksa 409).
    private async Task<Result<Appointment>> ResolveAsync(
        Guid brandCustomerId, Guid? appointmentId, CustomerSmsKind kind, ManageAccess access, Instant now, CancellationToken ct)
    {
        if (appointmentId is { } requestedId)
        {
            var requested = await db.Appointments.AsNoTracking().Include(a => a.Items)
                .SingleOrDefaultAsync(a => a.Id == requestedId && a.BrandCustomerId == brandCustomerId, ct);
            return requested is not null && access.Covers(requested) ? requested : Error.NotFound();
        }

        var upcoming = await UpcomingAsync(brandCustomerId, now, ct);
        var (picked, reason) = Pick(kind, upcoming.Where(access.Covers), now);
        if (picked is not null)
        {
            return picked;
        }

        return Error.Conflict(string.Equals(reason, CustomerSmsUnavailableReasons.DepositReminderAlreadySent, StringComparison.Ordinal)
            ? ErrorCodes.DepositReminderAlreadySent
            : ErrorCodes.NoEligibleAppointment);
    }

    private static bool CanText(CustomerDisplayInfo customer) =>
        customer is { AppointmentSmsEnabled: true, PhoneMasked: not null } && PhoneNumber.TryParse(customer.PhoneE164, out _);

    private static bool IsEligible(CustomerSmsKind kind, Appointment appointment, Instant now) =>
        appointment.StartUtc > now && kind switch
        {
            CustomerSmsKind.AppointmentReminder => appointment.Status == AppointmentStatus.Confirmed,
            CustomerSmsKind.AppointmentLink => appointment.Status is AppointmentStatus.Confirmed or AppointmentStatus.PendingApproval,
            _ => false,
        };

    // Kapora: kapora beklenen en yakın talep; hatırlatılmışsa DepositReminderAlreadySent (V6). Diğerleri: en yakın uygun randevu.
    private static (Appointment? Appointment, string? Reason) Pick(CustomerSmsKind kind, IEnumerable<Appointment> upcoming, Instant now)
    {
        if (kind != CustomerSmsKind.DepositReminder)
        {
            return (upcoming.FirstOrDefault(a => IsEligible(kind, a, now)), null);
        }

        foreach (var appointment in upcoming)
        {
            var allowed = appointment.CanRemindDeposit(now);
            if (allowed.IsSuccess)
            {
                return (appointment, null);
            }

            if (string.Equals(allowed.Error.Code, ErrorCodes.DepositReminderAlreadySent, StringComparison.Ordinal))
            {
                return (null, CustomerSmsUnavailableReasons.DepositReminderAlreadySent);
            }
        }

        return (null, null);
    }

    // Hatırlatma ve bağlantı calendar.view kapsamında, kapora appointment.deposit.mark kapsamında (personelde markanın anahtarı
    // açıkken; T-162); izin yoksa null.
    private async Task<ManageAccess?> AccessAsync(Guid brandId, ClaimsPrincipal user, CustomerSmsKind kind, CancellationToken ct)
    {
        var permission = kind == CustomerSmsKind.DepositReminder ? Permissions.Appointment.DepositMark : Permissions.Calendar.View;
        var role = user.FindFirst(OmvilaClaims.Role)?.Value;
        if (role is null || permissions.Resolve(role, permission) is null)
        {
            return null;
        }

        var access = ManageAccess.For(user, permissions, permission);
        return await gate.AllowsAsync(brandId, access, permission, ct) ? access : null;
    }

    private async Task<CustomerDisplayInfo?> CustomerAsync(Guid brandId, Guid brandCustomerId, CancellationToken ct) =>
        (await customers.GetDisplayInfoAsync(brandId, [brandCustomerId], ct)).GetValueOrDefault(brandCustomerId);

    private Task<List<Appointment>> UpcomingAsync(Guid brandCustomerId, Instant now, CancellationToken ct) =>
        db.Appointments.AsNoTracking().Include(a => a.Items)
            .Where(a => a.BrandCustomerId == brandCustomerId && a.StartUtc > now
                        && (a.Status == AppointmentStatus.Confirmed || a.Status == AppointmentStatus.PendingApproval))
            .OrderBy(a => a.StartUtc).ThenBy(a => a.Id)
            .ToListAsync(ct);
}
