namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>Müşteri kartı randevu satırının kalemi (sözleşme CustomerAppointmentRowItem).</summary>
/// <param name="ServiceName">Kopyalanan hizmet adı.</param>
/// <param name="FromPackage">Kalem müşterinin paketinden düşüldü.</param>
public sealed record CustomerAppointmentItemInfo(string ServiceName, bool FromPackage);
