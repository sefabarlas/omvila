using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Scheduling.Features;

/// <summary>
/// Personelin K* izinleri (roller-yetkiler.md; S-07, T-162): appointment.cancel ve appointment.deposit.mark matriste personele
/// "kendi" kapsamıyla verilir ama markanın "Personele ek yetkiler" anahtarı kapalıyken kullanılamaz (403). Kapsamı K olmayan
/// (Owner, BranchManager) ve anahtara bağlı olmayan izinler her zaman geçer. Anahtar istek anında okunur.
/// </summary>
internal sealed class StaffPermissionGate(ITenantQueries tenants)
{
    public async Task<bool> AllowsAsync(Guid brandId, ManageAccess access, string permission, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(access);
        var cancel = string.Equals(permission, Permissions.Appointment.Cancel, StringComparison.Ordinal);
        var deposit = string.Equals(permission, Permissions.Appointment.DepositMark, StringComparison.Ordinal);
        if (!access.OwnOnly || !(cancel || deposit))
        {
            return true;
        }

        var toggles = await tenants.GetStaffPermissionsAsync(brandId, ct);
        return cancel ? toggles.StaffCanCancelOwnAppointments : toggles.StaffCanMarkDeposit;
    }
}
