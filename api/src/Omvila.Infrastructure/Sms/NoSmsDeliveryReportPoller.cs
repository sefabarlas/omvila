using NodaTime;

namespace Omvila.Infrastructure.Sms;

/// <summary>Raporu web kancasıyla veren (Verimor, sahte) veya kapalı SMS sağlayıcısı: sorgulanacak rapor yok.</summary>
internal sealed class NoSmsDeliveryReportPoller : ISmsDeliveryReportPoller
{
    public Task<IReadOnlyList<SmsDeliveryReport>?> GetSettledReportsAsync(Instant from, Instant to, CancellationToken ct) =>
        Task.FromResult<IReadOnlyList<SmsDeliveryReport>?>(null);
}
