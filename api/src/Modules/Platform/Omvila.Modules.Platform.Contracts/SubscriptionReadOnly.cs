using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>
/// Gecikme süresi doldu, abonelik salt okunur (durum-makinesi.md § 8 PastDue → ReadOnly; e-posta brif C2, T-143). Havale bilgisi
/// OMVILA'nın hesabıdır (kişisel veri değil); yapılandırılmamışsa boştur.
/// </summary>
/// <param name="BrandId">Marka.</param>
/// <param name="CancelsOn">Ödeme gelmezse iptal edileceği gün.</param>
/// <param name="TransferCode">Abonelik havalesinin açıklama kodu.</param>
/// <param name="AccountHolderName">OMVILA hesabının unvanı (yoksa boş).</param>
/// <param name="Iban">OMVILA hesabının IBAN'ı (yoksa boş).</param>
/// <param name="MatchBusinessDays">Havalenin eşleştirileceği iş günü (PaymentNoticeMatchBusinessDays).</param>
public sealed record SubscriptionReadOnly(
    Guid BrandId, LocalDate CancelsOn, string TransferCode, string? AccountHolderName, string? Iban, int MatchBusinessDays) : IIntegrationEvent;
