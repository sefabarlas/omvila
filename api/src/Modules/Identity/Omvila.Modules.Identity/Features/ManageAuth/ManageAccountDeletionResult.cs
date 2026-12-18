using NodaTime;

namespace Omvila.Modules.Identity.Features.ManageAuth;

/// <summary>Sözleşme ManageAccountDeletionResult (HesapSilindi).</summary>
internal sealed record ManageAccountDeletionResult(Instant DeletedUtc);
