using NodaTime;

namespace Omvila.Modules.Identity.Features.ManageSession;

/// <summary>Sözleşme ManageSuspension ("Hesabınız askıda"). Not yalnız Owner'da doludur; diğer rollerde alan yazılmaz.</summary>
internal sealed record SessionSuspension(Instant SuspendedUtc, string? MessageToBrand);
