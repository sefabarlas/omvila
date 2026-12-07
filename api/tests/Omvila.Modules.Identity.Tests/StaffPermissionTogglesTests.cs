using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Identity.Security;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Identity.Tests;

// Kural: roller-yetkiler.md K* (S-07, T-162) — personelin iptal ve kapora izni markanın anahtarına bağlıdır.
public sealed class StaffPermissionTogglesTests
{
    private static readonly string[] StaffPermissions = [.. RolePermissions.ByRole[Roles.Staff].Keys];

    [Fact]
    public void OnlyStaffCancelAndDepositMark_AreBrandToggled()
    {
        Assert.True(RolePermissions.IsBrandToggled(Roles.Staff, Permissions.Appointment.Cancel));
        Assert.True(RolePermissions.IsBrandToggled(Roles.Staff, Permissions.Appointment.DepositMark));
        Assert.False(RolePermissions.IsBrandToggled(Roles.BranchManager, Permissions.Appointment.Cancel));
        Assert.False(RolePermissions.IsBrandToggled(Roles.Owner, Permissions.Appointment.DepositMark));
        Assert.False(RolePermissions.IsBrandToggled(Roles.Staff, Permissions.Appointment.CancelCheckedIn));
        Assert.False(RolePermissions.IsBrandToggled(Roles.Staff, Permissions.Calendar.View));
    }

    [Fact]
    public void TogglesOff_RemoveBothFromStaffSession()
    {
        var result = RolePermissions.WithBrandToggles(Roles.Staff, StaffPermissions, BrandStaffPermissions.None).ToHashSet(StringComparer.Ordinal);

        Assert.DoesNotContain(Permissions.Appointment.Cancel, result);
        Assert.DoesNotContain(Permissions.Appointment.DepositMark, result);
        Assert.Contains(Permissions.Calendar.View, result);
        Assert.Equal(StaffPermissions.Length - 2, result.Count);
    }

    [Theory]
    [InlineData(true, false)]
    [InlineData(false, true)]
    [InlineData(true, true)]
    public void EachToggle_AddsOnlyItsPermission(bool cancel, bool deposit)
    {
        var result = RolePermissions.WithBrandToggles(Roles.Staff, StaffPermissions, new BrandStaffPermissions(cancel, deposit))
            .ToHashSet(StringComparer.Ordinal);

        Assert.Equal(cancel, result.Contains(Permissions.Appointment.Cancel));
        Assert.Equal(deposit, result.Contains(Permissions.Appointment.DepositMark));
    }

    [Fact]
    public void Managers_AreUnaffectedByToggles()
    {
        var manager = RolePermissions.ByRole[Roles.BranchManager].Keys.ToList();

        Assert.True(manager.SequenceEqual(RolePermissions.WithBrandToggles(Roles.BranchManager, manager, BrandStaffPermissions.None), StringComparer.Ordinal));
    }
}
