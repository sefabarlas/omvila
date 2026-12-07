namespace Omvila.Modules.Tenancy.Features.StaffPermissions;

/// <summary>Sözleşme StaffPermissionSettings.</summary>
internal sealed record StaffPermissionSettingsResponse(bool StaffCanCancelOwnAppointments, bool StaffCanMarkDeposit, string Version);
