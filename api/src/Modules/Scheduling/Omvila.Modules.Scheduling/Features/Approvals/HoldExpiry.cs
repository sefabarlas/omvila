using NodaTime;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Scheduling.Domain;

namespace Omvila.Modules.Scheduling.Features.Approvals;

/// <summary>
/// Süresi dolan tutmanın sonucu (A5), iş ve yazma yolu için ortak: iptal edilir; kapora isteği müşteriye ulaşmadıysa iptal
/// edilmez, tutma süresiz olur ve saat dolu kalır (T-177). Çağıran satırları kilitlemiş olmalı ve sonucu kaydeder.
/// </summary>
internal sealed class HoldExpiry(IDepositRequestReach reach)
{
    /// <returns>İptal edilen randevular.</returns>
    // Kural: durum-makinesi.md A5 ve istisnası
    public async Task<List<Appointment>> ExpireAsync(Guid brandId, IReadOnlyCollection<Appointment> due, Instant now, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(due);
        var deposits = due.Where(a => a.DisplayStatus == DisplayStatus.DepositPending).Select(a => a.Id).ToList();
        var reached = deposits.Count == 0 ? new HashSet<Guid>() : await reach.GetReachedAsync(brandId, deposits, ct);
        var unreached = deposits.Where(id => !reached.Contains(id)).ToHashSet();
        foreach (var appointment in due.Where(a => unreached.Contains(a.Id)))
        {
            appointment.KeepHoldOpen(now);
        }

        return [.. due.Where(a => !unreached.Contains(a.Id) && a.ExpireHold(now).IsSuccess)];
    }
}
