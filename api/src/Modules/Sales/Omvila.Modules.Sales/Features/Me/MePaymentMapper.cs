using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Me;

/// <summary>Tahsilat kaydı veya bildirilmiş kapora → sözleşme MePaymentRow.</summary>
internal static class MePaymentMapper
{
    public const string AwaitingConfirmation = "AwaitingConfirmation";

    /// <summary>Asıl hedef: randevu tahsisi varsa o, yoksa ilk tahsis; tahsissiz kayıt hedefsizdir (PaymentRows ile aynı kural).</summary>
    public static PaymentAllocation? Target(Payment payment) =>
        payment.Allocations.FirstOrDefault(a => a.TargetType == AllocationTargetType.Appointment) ?? payment.Allocations.OrderBy(a => a.Id).FirstOrDefault();

    /// <summary>Ürün satışına tahsis (C3): randevusuz satışta tek hedef, tamamlamada randevuyla birlikte.</summary>
    public static PaymentAllocation? ProductTarget(Payment payment) =>
        payment.Allocations.FirstOrDefault(a => a.TargetType == AllocationTargetType.ProductSale);

    // Kural: sözleşme MePaymentRow (Deposit, AppointmentPayment, PackagePurchase, ProductPurchase; Recorded / Refunded / PartiallyRefunded)
    public static MePaymentRow FromPayment(
        Payment payment,
        CustomerBrandCard brand,
        string timeZone,
        IReadOnlyDictionary<Guid, AppointmentPaymentContext> contexts,
        IReadOnlyDictionary<Guid, CustomerPackage> packages,
        IReadOnlyDictionary<Guid, string> productSummaries)
    {
        var currency = Enum.TryParse<Currency>(payment.CurrencyCode, out var c) ? c : PlatformDefaults.DefaultCurrency;
        var target = Target(payment);
        var package = target is { TargetType: AllocationTargetType.CustomerPackage } && packages.TryGetValue(target.TargetId, out var p) ? p : null;
        var appointmentId = target is { TargetType: AllocationTargetType.Appointment } ? target.TargetId : (Guid?)null;
        var context = appointmentId is { } id && contexts.TryGetValue(id, out var found) ? found : null;
        var kind = payment.IsDeposit ? "Deposit"
            : target is { TargetType: AllocationTargetType.CustomerPackage } ? "PackagePurchase"
            : target is { TargetType: AllocationTargetType.ProductSale } ? "ProductPurchase"
            : "AppointmentPayment";
        var product = ProductTarget(payment) is { } sale && productSummaries.TryGetValue(sale.TargetId, out var summary) ? summary : null;
        return new MePaymentRow(
            payment.Id,
            kind,
            payment.Status.ToString(),
            new MeBrandRef(brand.Id, brand.Name, brand.Slug, brand.LogoUrl),
            new Money(payment.AmountMinor, currency),
            payment.Method.ToString(),
            payment.PaidUtc,
            timeZone,
            payment.RefundedAmountMinor > 0 ? new Money(payment.RefundedAmountMinor, currency) : null,
            appointmentId,
            context?.StartUtc,
            context?.ServiceNames,
            package?.PackageNameSnapshot,
            package?.TotalSessions,
            product);
    }

    /// <summary>"Salon onayı bekleniyor": tahsilat kaydı değildir, kimlik randevunundur (sözleşme MePaymentStatus).</summary>
    public static MePaymentRow FromReported(ReportedDepositInfo reported, CustomerBrandCard brand, string timeZone) => new(
        reported.AppointmentId,
        "Deposit",
        AwaitingConfirmation,
        new MeBrandRef(brand.Id, brand.Name, brand.Slug, brand.LogoUrl),
        reported.Amount,
        nameof(PaymentMethod.Transfer),
        reported.ReportedUtc,
        timeZone,
        null,
        reported.AppointmentId,
        reported.StartUtc,
        reported.ServiceNames,
        null,
        null);
}
