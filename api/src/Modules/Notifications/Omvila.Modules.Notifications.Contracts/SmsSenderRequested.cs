using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Salon SMS gönderen adı başvurusu yaptı (ilk başvuru veya ret sonrası yeniden); onay kuyruğuna düştü (T-180).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="Name">İstenen ad.</param>
public sealed record SmsSenderRequested(Guid BrandId, string Name) : IIntegrationEvent;
