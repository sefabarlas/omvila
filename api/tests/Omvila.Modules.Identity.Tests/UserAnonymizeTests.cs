using NodaTime;
using Omvila.Modules.Identity.Domain;

namespace Omvila.Modules.Identity.Tests;

// Kural: guvenlik-kvkk.md § Haklar ve işleyiş (Silme, salon kullanıcısı; T-179): telefon ve ad silinir, hesap pasifleşir, numara serbest kalır
public sealed class UserAnonymizeTests
{
    [Fact]
    public void Anonymize_ErasesPhoneAndName_AndDeactivates()
    {
        var user = User.Create(Guid.Parse("0193a8f0-0000-7000-8000-000000000001"), "+905382741906", "Mert Demir", Instant.FromUtc(2026, 12, 17, 9, 0));

        user.Anonymize();

        user.PhoneE164.ShouldStartWith(User.AnonymizedPhonePrefix);
        user.PhoneE164.ShouldNotContain("5382741906", Case.Sensitive);
        user.PhoneE164.Length.ShouldBeLessThanOrEqualTo(16, "sütun sınırı");
        user.FullName.ShouldBeNull();
        user.IsActive.ShouldBeFalse();
    }

    [Fact]
    public void Anonymize_GivesDistinctPhonesForDistinctUsers()
    {
        var now = Instant.FromUtc(2026, 12, 17, 9, 0);
        var a = User.Create(Guid.Parse("0193a8f0-0000-7000-8000-000000000001"), "+905382741906", null, now);
        var b = User.Create(Guid.Parse("0193a8f0-0000-7000-8000-000000000002"), "+905382741907", null, now);

        a.Anonymize();
        b.Anonymize();

        a.PhoneE164.ShouldNotBe(b.PhoneE164, StringComparer.Ordinal);
    }
}
