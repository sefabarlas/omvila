namespace Omvila.Modules.Sales.DemoData;

/// <summary>Demo sadakat kartı: tamamlanan randevuların damgaları, eksik kalanı tek "kâğıt karttan geçiş" düzeltmesi.</summary>
/// <param name="BrandCustomerId">Müşteri kartı.</param>
/// <param name="CompletedAppointmentIds">Müşterinin tamamlanan randevuları (eskiden yeniye; her biri bir damga).</param>
/// <param name="Stamps">Dönüşümden önceki toplam damga; hedefi aşan kısım hakka döner (ör. 13 → 1 hak, sayaç 3).</param>
public sealed record DemoLoyaltyCard(Guid BrandCustomerId, IReadOnlyList<Guid> CompletedAppointmentIds, int Stamps);
