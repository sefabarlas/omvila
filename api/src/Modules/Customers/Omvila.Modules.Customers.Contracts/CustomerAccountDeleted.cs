using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Contracts;

/// <summary>
/// Müşteri uygulamadan hesabını sildi (guvenlik-kvkk.md § Silme; e-posta brif D5, T-150). Kişi anonimleştirildiği için silme özeti
/// e-postasının adresi olayda taşınır; başka kişisel veri yoktur. Yalnız kişinin e-postası varsa yazılır.
/// </summary>
/// <param name="Email">Silinmeden önceki e-posta adresi.</param>
/// <param name="DeletedUtc">Silme anı.</param>
/// <param name="BrandCount">Kartı anonimleştirilen salon sayısı.</param>
/// <param name="CancelledAppointments">İptal edilen yaklaşan randevu sayısı.</param>
public sealed record CustomerAccountDeleted(string Email, Instant DeletedUtc, int BrandCount, int CancelledAppointments) : IIntegrationEvent;
