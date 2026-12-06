using NodaTime;
using Omvila.Modules.Tenancy.Domain;

namespace Omvila.Modules.Tenancy.Tests;

// Kural: T-160 (personel fotoğrafı; sözleşme manageUploadStaffPhoto, manageDeleteStaffPhoto), StaffSummary.photoUrl.
public sealed class StaffPhotoTests
{
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 6, 9, 0);

    [Fact]
    public void SetPhoto_StoresAbsoluteUrl_AndReturnsPrevious()
    {
        var staff = NewStaff();
        var first = new Uri("https://api.omvila.com/api/v1/public/staff-photos/0193a8f0000070008000000000000001.png");
        var second = new Uri("https://api.omvila.com/api/v1/public/staff-photos/0193a8f0000070008000000000000002.jpg");

        staff.SetPhoto(first).ShouldBeNull();
        staff.PhotoUrl.ShouldBe(first.AbsoluteUri);

        staff.SetPhoto(second).ShouldBe(first.AbsoluteUri);
        staff.PhotoUrl.ShouldBe(second.AbsoluteUri);
    }

    [Fact]
    public void SetPhoto_WithRelativeOrTooLongUrl_Throws()
    {
        var staff = NewStaff();

        Should.Throw<ArgumentException>(() => staff.SetPhoto(new Uri("/staff-photos/a.png", UriKind.Relative)));
        Should.Throw<ArgumentException>(() => staff.SetPhoto(new Uri("https://api.omvila.com/" + new string('a', Staff.PhotoUrlMaxLength))));
        staff.PhotoUrl.ShouldBeNull();
    }

    [Fact]
    public void RemovePhoto_ClearsUrl_AndReturnsPrevious_WhenNoPhoto_ReturnsNull()
    {
        var staff = NewStaff();
        staff.SetPhoto(new Uri("https://api.omvila.com/api/v1/public/staff-photos/0193a8f0000070008000000000000001.png"));

        staff.RemovePhoto().ShouldBe("https://api.omvila.com/api/v1/public/staff-photos/0193a8f0000070008000000000000001.png");
        staff.PhotoUrl.ShouldBeNull();
        staff.RemovePhoto().ShouldBeNull();
    }

    private static Staff NewStaff() =>
        Staff.Create(
            Guid.Parse("0193a8f0-0000-7000-8000-00000000000b"), Guid.Parse("0193a8f0-0000-7000-8000-00000000000a"), "Mert Demir", null, "#B4532A",
            0m, 0m, isBookableOnline: true, Now);
}
