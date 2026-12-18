using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Platform ekibi kapatma talebini reddetti (R1, T-179; bildirimler.md owner.brand_closure_rejected).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="Message">OMVILA ekibinin notu.</param>
public sealed record BrandClosureRejected(Guid BrandId, string Message) : IIntegrationEvent;
