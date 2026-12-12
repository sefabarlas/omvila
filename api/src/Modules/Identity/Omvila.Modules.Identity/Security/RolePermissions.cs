using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Identity.Security;

/// <summary>
/// Sistem rollerinin izin matrisi: docs/alan/roller-yetkiler.md § İzin kataloğu ve matris ile birebir
/// (RolePermissionsDocumentTests doğrular). v1'de roller sabittir; markaya özel rol gelince veritabanına taşınır.
/// Personelin kendi randevusunu iptal etmesi ve kapora işaretlemesi (belgedeki K*) markanın "Personele ek yetkiler" anahtarına
/// bağlıdır (S-07, T-162): matriste Own'dur, anahtar kapalıyken uygulayan uç 403 döner, oturum izin listesi
/// (<see cref="WithBrandToggles"/>) bu izinleri içermez ve bildirim alıcısı sayılmaz (<see cref="IsBrandToggled"/>).
/// </summary>
internal static class RolePermissions
{
    private const PermissionScope All = PermissionScope.All;
    private const PermissionScope Branch = PermissionScope.Branch;
    private const PermissionScope Own = PermissionScope.Own;

    // (izin, Owner, BranchManager, Staff); null = izin yok.
    private static readonly (string Permission, PermissionScope? Owner, PermissionScope? Manager, PermissionScope? Staff)[] Matrix =
    [
        (Permissions.Calendar.View, All, Branch, Own),
        (Permissions.Calendar.ViewAllStaff, All, Branch, null),
        (Permissions.Appointment.Create, All, Branch, Own),
        (Permissions.Appointment.Update, All, Branch, Own),
        (Permissions.Appointment.Cancel, All, Branch, Own), // K*: StaffCanCancelOwnAppointments
        (Permissions.Appointment.CancelCheckedIn, All, Branch, null),
        (Permissions.Appointment.Approve, All, Branch, null),
        (Permissions.Appointment.DepositMark, All, Branch, Own), // K*: StaffCanMarkDeposit
        (Permissions.Appointment.CheckIn, All, Branch, Own),
        (Permissions.Appointment.Complete, All, Branch, null),
        (Permissions.Customer.View, All, All, All),
        (Permissions.Customer.PhoneView, All, All, null),
        (Permissions.Customer.Edit, All, All, All),
        (Permissions.Customer.Merge, All, All, null),
        (Permissions.Customer.Import, All, null, null),
        (Permissions.Customer.Export, All, null, null),
        (Permissions.Customer.Kvkk, All, null, null),
        (Permissions.WalkIn.Manage, All, Branch, All),
        (Permissions.Waitlist.Manage, All, Branch, null),
        (Permissions.Payment.Collect, All, Branch, null),
        (Permissions.Cash.Close, All, Branch, null),
        (Permissions.Package.Sell, All, Branch, null),
        // Stok şube başınadır; yönetici yalnız kendi şubesinin stoğunu yazar (C3).
        (Permissions.Stock.Manage, All, Branch, null),
        // Sadakat kartı marka geneli olduğu için yönetici her kartı düzeltir (dilim-08, C6).
        (Permissions.Loyalty.Adjust, All, All, null),
        (Permissions.Report.View, All, Branch, null),
        (Permissions.Commission.View, All, Branch, Own),
        (Permissions.Review.View, All, Branch, null),
        (Permissions.Review.Reply, All, Branch, null),
        // Yönetici yalnız kendi şubesinin fiyat ve uygunluğunu düzenler (belgedeki ***).
        (Permissions.Service.Manage, All, Branch, null),
        (Permissions.Package.Manage, All, null, null),
        // Katalog ve fiyat marka geneli (C3).
        (Permissions.Product.Manage, All, null, null),
        (Permissions.Staff.Manage, All, Branch, null),
        (Permissions.TimeOff.Request, All, All, Own),
        (Permissions.Settings.Manage, All, null, null),
        (Permissions.Settings.Payment, All, null, null),
        (Permissions.Settings.Roles, All, null, null),
        (Permissions.Subscription.Manage, All, null, null),
    ];

    public static IReadOnlyDictionary<string, IReadOnlyDictionary<string, PermissionScope>> ByRole { get; } = Build();

    public static IEnumerable<string> AllPermissions => Matrix.Select(row => row.Permission);

    /// <summary>Rolün bu izni markanın "Personele ek yetkiler" anahtarına bağlı mı (K*; yalnız Staff).</summary>
    public static bool IsBrandToggled(string role, string permission) =>
        string.Equals(role, Roles.Staff, StringComparison.Ordinal)
        && (string.Equals(permission, Permissions.Appointment.Cancel, StringComparison.Ordinal)
            || string.Equals(permission, Permissions.Appointment.DepositMark, StringComparison.Ordinal));

    /// <summary>Oturum izin listesi: anahtara bağlı izin yalnız anahtar açıkken kalır.</summary>
    public static IEnumerable<string> WithBrandToggles(string role, IEnumerable<string> permissions, BrandStaffPermissions toggles)
    {
        ArgumentNullException.ThrowIfNull(toggles);
        return permissions.Where(p => !IsBrandToggled(role, p)
            || (string.Equals(p, Permissions.Appointment.Cancel, StringComparison.Ordinal)
                ? toggles.StaffCanCancelOwnAppointments
                : toggles.StaffCanMarkDeposit));
    }

    private static Dictionary<string, IReadOnlyDictionary<string, PermissionScope>> Build()
    {
        Dictionary<string, PermissionScope> Column(Func<(string, PermissionScope?, PermissionScope?, PermissionScope?), PermissionScope?> pick) =>
            Matrix.Where(row => pick(row) is not null).ToDictionary(row => row.Permission, row => pick(row)!.Value, StringComparer.Ordinal);

        return new Dictionary<string, IReadOnlyDictionary<string, PermissionScope>>(StringComparer.Ordinal)
        {
            [Roles.Owner] = Column(row => row.Item2),
            [Roles.BranchManager] = Column(row => row.Item3),
            [Roles.Staff] = Column(row => row.Item4),
        };
    }
}
