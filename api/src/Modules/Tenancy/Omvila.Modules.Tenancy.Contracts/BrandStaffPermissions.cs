namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>
/// Ayarlar → Roller "Personele ek yetkiler" (roller-yetkiler.md K*; S-07, T-162). İkisi de varsayılan kapalıdır; açıkken personel
/// yalnız kendi kalemi olan randevularda kullanır.
/// </summary>
/// <param name="StaffCanCancelOwnAppointments">"Personel kendi randevusunu iptal edebilir" (appointment.cancel).</param>
/// <param name="StaffCanMarkDeposit">"Personel kapora işaretleyebilir" (appointment.deposit.mark: "Kapora geldi", "Hatırlat").</param>
public sealed record BrandStaffPermissions(bool StaffCanCancelOwnAppointments, bool StaffCanMarkDeposit)
{
    /// <summary>Marka satırı yoksa: ikisi de kapalı.</summary>
    public static BrandStaffPermissions None { get; } = new(false, false);
}
