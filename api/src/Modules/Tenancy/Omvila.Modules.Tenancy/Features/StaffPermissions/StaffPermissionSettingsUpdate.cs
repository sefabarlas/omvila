namespace Omvila.Modules.Tenancy.Features.StaffPermissions;

/// <summary>Sözleşme StaffPermissionSettingsUpdate (iki alan da zorunlu; eksikse 400 required).</summary>
internal sealed record StaffPermissionSettingsUpdate(bool? StaffCanCancelOwnAppointments, bool? StaffCanMarkDeposit);
