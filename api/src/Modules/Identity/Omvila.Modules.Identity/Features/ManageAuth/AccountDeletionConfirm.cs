namespace Omvila.Modules.Identity.Features.ManageAuth;

/// <summary>Sözleşme AccountDeletionConfirm (manageRequestAccountDeletionOtp'tan gelen kod).</summary>
internal sealed record AccountDeletionConfirm(Guid? OtpId, string? Code);
