using NodaTime;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.Modules.Tenancy.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Tests;

// Kural: durum-makinesi.md § 10 (Onboarding / Active → Suspended → askıdan önceki durum; Archived'dan çıkış yok); T-189; sözleşme
// adminChangeBrandStatus (aynı durumda veya Archived markada 409 invalid_state_transition).
public sealed class BrandStatusTests
{
    private const string Message = "Abonelik ödemenizi alamadık.";
    private static readonly Instant Now = Instant.FromUtc(2026, 11, 25, 9, 0);

    [Theory]
    [InlineData(false, "Onboarding")]
    [InlineData(true, "Active")]
    public void Reopen_ReturnsToTheStatusBeforeSuspension(bool onboarded, string expected)
    {
        var brand = NewBrand(onboarded);

        brand.Suspend(Message, Now).IsSuccess.ShouldBeTrue();
        brand.Status.ShouldBe(BrandStatus.Suspended);
        brand.SuspendedUtc.ShouldBe(Now);
        brand.MessageToBrand.ShouldBe(Message);

        brand.Reopen().IsSuccess.ShouldBeTrue();
        brand.Status.ToString().ShouldBe(expected);
        brand.SuspendedUtc.ShouldBeNull();
        brand.StatusBeforeSuspension.ShouldBeNull();
        brand.MessageToBrand.ShouldBeNull();
    }

    [Fact]
    public void SameStatus_IsRejected()
    {
        var brand = NewBrand(onboarded: true);
        brand.Reopen().Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);

        brand.Suspend(Message, Now);
        brand.Suspend("Başka not", Now + Duration.FromHours(1)).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        brand.MessageToBrand.ShouldBe(Message);
        brand.SuspendedUtc.ShouldBe(Now);
    }

    [Fact]
    public void ArchivedBrand_CannotBeSuspendedOrReopened_AndArchiveEndsTheSuspension()
    {
        var brand = NewBrand(onboarded: true);
        brand.Suspend(Message, Now);
        brand.Archive().ShouldBeTrue();

        brand.SuspendedUtc.ShouldBeNull();
        brand.MessageToBrand.ShouldBeNull();
        brand.Suspend(Message, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        brand.Reopen().Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        brand.Status.ShouldBe(BrandStatus.Archived);
    }

    // Kural: K4 — başlangıcı ile Gelmedi anı arasına askı giren randevuya sistem dokunmaz. Askı 09:00–11:00.
    [Theory]
    [InlineData(8, 40, false)] // 08:40–08:55
    [InlineData(8, 45, true)] // Gelmedi anı tam askı başında
    [InlineData(10, 0, true)]
    [InlineData(11, 0, true)] // tam açılış anında
    [InlineData(11, 1, false)]
    public void SuspensionPeriod_OverlapsAppointmentWindow(int hour, int minute, bool expected)
    {
        var period = new BrandSuspensionPeriod(Now, Now + Duration.FromHours(2));
        var start = Instant.FromUtc(2026, 11, 25, hour, minute);

        period.Overlaps(start, start + Duration.FromMinutes(15)).ShouldBe(expected);
    }

    private static Brand NewBrand(bool onboarded)
    {
        var brand = Brand.Register(Guid.Parse("0193a8f0-0000-7000-8000-00000000000b"), "Berber Kaan", Slug.Create("berber-kaan").Value, "barber", "TRY", Now);
        if (onboarded)
        {
            brand.CompleteOnboarding().ShouldBeTrue();
        }

        return brand;
    }
}
