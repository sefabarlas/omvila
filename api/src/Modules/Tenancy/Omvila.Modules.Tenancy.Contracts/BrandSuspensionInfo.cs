using NodaTime;

namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>Markanın süren askısı (T-189). İç neden burada yoktur; denetim kaydındadır.</summary>
/// <param name="SuspendedUtc">Askıya alındığı an.</param>
/// <param name="MessageToBrand">Salona yazılan not; salon tarafında yalnız Owner'a gösterilir.</param>
public sealed record BrandSuspensionInfo(Instant SuspendedUtc, string MessageToBrand);
