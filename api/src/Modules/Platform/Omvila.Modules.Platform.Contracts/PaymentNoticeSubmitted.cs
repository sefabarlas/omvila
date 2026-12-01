using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Salon "Havaleyi bildir" dedi; bildirim incelemede (e-posta brif C7, T-144). Dekontun adı ve gönderen adı taşınmaz.</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="Credits">Kontör havalesiyse paketteki SMS sayısı; abonelikte boş.</param>
/// <param name="AmountMinor">Beklenen tutar (kuruş); fiyat tanımlı değilse boş (S-14).</param>
/// <param name="TransferCode">Açıklama kodu.</param>
/// <param name="HasReceipt">Dekont eklendi mi.</param>
/// <param name="MatchBusinessDays">Eşleştirme süresi (iş günü; PaymentNoticeMatchBusinessDays).</param>
public sealed record PaymentNoticeSubmitted(Guid BrandId, int? Credits, long? AmountMinor, string TransferCode, bool HasReceipt, int MatchBusinessDays)
    : IIntegrationEvent;
