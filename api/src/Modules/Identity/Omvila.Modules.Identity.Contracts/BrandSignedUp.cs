using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>
/// İşletme kaydı tamamlandı (kayıt transaction'ında yazılır; T-180). OMVILA ekibine "Yeni işletme kaydı" e-postası buradan gider.
/// Sahibin adı ve telefonu taşınmaz: işleyici <see cref="IBrandOwnerDirectory"/>'den okur, outbox'ta kişisel veri kalmaz.
/// </summary>
/// <param name="BrandId">Yeni marka.</param>
/// <param name="BrandName">Kayıtta yazılan işletme adı.</param>
/// <param name="IndustryCode">Sektör kodu (sözleşme IndustryCode).</param>
/// <param name="SignedUpUtc">Kayıt anı.</param>
public sealed record BrandSignedUp(Guid BrandId, string BrandName, string IndustryCode, Instant SignedUpUtc) : IIntegrationEvent;
