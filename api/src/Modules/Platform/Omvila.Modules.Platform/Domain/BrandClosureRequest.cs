using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Domain;

/// <summary>
/// İşletmeyi kapatma talebi (alan-modeli.md § BrandClosureRequest; R1, T-179). İşletme sahibi OMVILA İşletme'de "Hesabı sil" ile kodla
/// yazar; platform ekibi "Kapatmayı onayla" (abonelik hemen Cancelled) veya "Reddet" (neden zorunlu) ile sonuçlandırır. Markada tek Pending.
/// </summary>
internal sealed class BrandClosureRequest
{
    public const int MessageMaxLength = 300;
    public const int EmailMaxLength = 254;

    private BrandClosureRequest()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid RequestedByUserId { get; private set; }

    /// <summary>Talep anındaki işletme e-postası; yoksa boş (e-posta gitmez).</summary>
    public string? NotifyEmail { get; private set; }

    public BrandClosureRequestStatus Status { get; private set; }

    public Instant RequestedUtc { get; private set; }

    public Instant? ResolvedUtc { get; private set; }

    public Guid? ResolvedByUserId { get; private set; }

    /// <summary>Ret nedeni (sahibe e-postayla gider).</summary>
    public string? Message { get; private set; }

    public uint Version { get; private set; }

    public static BrandClosureRequest Create(Guid id, Guid brandId, Guid userId, string? notifyEmail, Instant now) => new()
    {
        Id = id,
        BrandId = brandId,
        RequestedByUserId = userId,
        NotifyEmail = string.IsNullOrWhiteSpace(notifyEmail) ? null : notifyEmail,
        Status = BrandClosureRequestStatus.Pending,
        RequestedUtc = now,
    };

    // Kural: durum-makinesi.md § 10 (Pending → Completed)
    public Result Complete(Guid byUserId, Instant now) => Resolve(BrandClosureRequestStatus.Completed, byUserId, null, now);

    // Kural: durum-makinesi.md § 10 (Pending → Rejected; neden zorunlu)
    public Result Reject(Guid byUserId, string message, Instant now) =>
        string.IsNullOrWhiteSpace(message)
            ? Error.Validation("message", "required")
            : Resolve(BrandClosureRequestStatus.Rejected, byUserId, message.Trim(), now);

    private Result Resolve(BrandClosureRequestStatus outcome, Guid byUserId, string? message, Instant now)
    {
        if (Status != BrandClosureRequestStatus.Pending)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        Status = outcome;
        ResolvedByUserId = byUserId;
        ResolvedUtc = now;
        Message = message;
        return Result.Success();
    }
}
