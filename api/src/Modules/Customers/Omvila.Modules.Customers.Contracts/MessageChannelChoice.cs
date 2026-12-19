using NodaTime;

namespace Omvila.Modules.Customers.Contracts;

/// <summary>Kanal seçimi (rezervasyon formu veya İzinlerim).</summary>
/// <param name="CustomerId">Global müşteri.</param>
/// <param name="BrandId">Marka.</param>
/// <param name="WhatsApp">true = WhatsApp, false = SMS.</param>
/// <param name="DocumentVersion">Satırın taşıdığı aydınlatma metni sürümü; boşsa markada son onaylanan sürüm.</param>
/// <param name="Channel">Seçimin yapıldığı yer.</param>
/// <param name="IpAddress">İstemci IP'si.</param>
/// <param name="OccurredUtc">An.</param>
public sealed record MessageChannelChoice(
    Guid CustomerId, Guid BrandId, bool WhatsApp, string? DocumentVersion, ConsentChannel Channel, string? IpAddress, Instant OccurredUtc);
