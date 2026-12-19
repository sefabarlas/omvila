using NodaTime;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Tests;

// Kural: sözleşme AppVersion (noktayla ayrılmış üç sayı, her biri 0–9999, baştaki sıfır yok; karşılaştırma sayısal), adminUpdateAppVersionPolicy
// (recommendedVersion < minimumVersion → out_of_range; minimumVersion yükselirken storeAvailabilityConfirmed true değilse required),
// api-kurallari.md § Mobil sürüm denetimi (/manage → Business, /me ve /public → Customer; minimumVersion'dan eski sürüm 426), T-182.
public sealed class AppVersionPolicyTests
{
    private static readonly Guid PolicyId = Guid.Parse("01940000-0000-7000-8000-000000000182");
    private static readonly Guid AdminId = Guid.Parse("01940000-0000-7000-8000-000000000911");
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 20, 9, 40);

    [Theory]
    [InlineData("1.1.0", 1, 1, 0)]
    [InlineData("0.0.0", 0, 0, 0)]
    [InlineData("9999.10.3", 9999, 10, 3)]
    public void TryParse_AcceptsThreeNumbers(string text, int major, int minor, int patch)
    {
        AppVersion.TryParse(text, out var version).ShouldBeTrue();
        version.ShouldBe(new AppVersion(major, minor, patch));
        version.ToString().ShouldBe(text);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("1.0")]
    [InlineData("1.0.0.0")]
    [InlineData("01.0.0")]
    [InlineData("1.0.0+12")]
    [InlineData("10000.0.0")]
    [InlineData("1.a.0")]
    [InlineData(" 1.0.0")]
    [InlineData("-1.0.0")]
    public void TryParse_RejectsOtherForms(string? text) =>
        AppVersion.TryParse(text, out _).ShouldBeFalse();

    [Theory]
    [InlineData("1.0.3", "1.0.3")]
    [InlineData("1.0.3+12", "1.0.3")]
    public void TryParseInstalled_IgnoresBuildNumber(string header, string expected)
    {
        AppVersion.TryParseInstalled(header, out var version).ShouldBeTrue();
        version.ToString().ShouldBe(expected);
    }

    [Theory]
    [InlineData("1.0.3-beta")]
    [InlineData("1.0")]
    [InlineData("+12")]
    public void TryParseInstalled_RejectsOtherForms(string header) =>
        AppVersion.TryParseInstalled(header, out _).ShouldBeFalse();

    [Theory]
    [InlineData("1.10.0", "1.9.0")]
    [InlineData("2.0.0", "1.99.99")]
    [InlineData("1.0.10", "1.0.9")]
    public void Comparison_IsNumeric(string newer, string older)
    {
        AppVersion.TryParse(newer, out var a).ShouldBeTrue();
        AppVersion.TryParse(older, out var b).ShouldBeTrue();
        (a > b).ShouldBeTrue();
        (b < a).ShouldBeTrue();
        (a >= b).ShouldBeTrue();
        (b <= a).ShouldBeTrue();
        a.CompareTo(b).ShouldBePositive();
    }

    [Fact]
    public void Check_ValidRaiseWithStoreConfirmation_ReturnsVersions()
    {
        var result = AppVersionPolicy.Check("1.1.0", "1.2.0", true, V("1.0.0"));
        result.IsSuccess.ShouldBeTrue();
        result.Value.ShouldBe((V("1.1.0"), V("1.2.0")));
    }

    [Theory]
    [InlineData(false)]
    [InlineData(null)]
    public void Check_RaisingMinimumWithoutStoreConfirmation_IsRequired(bool? confirmed)
    {
        var result = AppVersionPolicy.Check("1.1.0", "1.1.0", confirmed, V("1.0.0"));
        Field(result, "storeAvailabilityConfirmed").ShouldBe("required");
    }

    [Theory]
    [InlineData("1.0.0")]
    [InlineData("0.9.0")]
    public void Check_KeepingOrLoweringMinimum_NeedsNoConfirmation(string minimum) =>
        AppVersionPolicy.Check(minimum, "1.3.0", false, V("1.0.0")).IsSuccess.ShouldBeTrue();

    [Fact]
    public void Check_RecommendedOlderThanMinimum_IsOutOfRange()
    {
        var result = AppVersionPolicy.Check("1.2.0", "1.1.9", true, V("1.0.0"));
        Field(result, "recommendedVersion").ShouldBe("out_of_range");
    }

    [Theory]
    [InlineData("1.1", "1.1.0", "minimumVersion", "invalid_format")]
    [InlineData(null, "1.1.0", "minimumVersion", "required")]
    [InlineData("1.1.0", "v1.2", "recommendedVersion", "invalid_format")]
    [InlineData("1.1.0", null, "recommendedVersion", "required")]
    public void Check_BadVersionText_IsFieldError(string? minimum, string? recommended, string field, string code) =>
        Field(AppVersionPolicy.Check(minimum, recommended, true, V("1.0.0")), field).ShouldBe(code);

    [Fact]
    public void Create_ThenChange_RecordsWhoAndWhen()
    {
        var policy = AppVersionPolicy.Create(PolicyId, MobileApp.Business, MobilePlatform.iOS, V("1.0.0"), V("1.0.0"));
        policy.UpdatedUtc.ShouldBeNull();
        var admin = AdminId;

        policy.Change(V("1.1.0"), V("1.2.0"), admin, Now);

        policy.MinimumVersion.ShouldBe("1.1.0");
        policy.RecommendedVersion.ShouldBe("1.2.0");
        policy.UpdatedByUserId.ShouldBe(admin);
        policy.UpdatedUtc.ShouldBe(Now);
    }

    [Fact]
    public void Change_RecommendedOlderThanMinimum_Throws()
    {
        var policy = AppVersionPolicy.Create(PolicyId, MobileApp.Customer, MobilePlatform.Android, V("1.0.0"), V("1.0.0"));
        Should.Throw<SharedKernel.DomainException>(() => policy.Change(V("1.2.0"), V("1.1.0"), AdminId, Now));
    }

    [Theory]
    [InlineData("0.9.9", true)]
    [InlineData("1.0.9", true)]
    [InlineData("1.1.0", false)]
    [InlineData("1.10.0", false)]
    public void Blocks_OnlyVersionsOlderThanMinimum(string installed, bool blocked) =>
        AppVersionPolicy.Blocks(V("1.1.0"), V(installed)).ShouldBe(blocked);

    [Theory]
    [InlineData("/api/v1/manage/session", "Business")]
    [InlineData("/api/v1/me/profile", "Customer")]
    [InlineData("/api/v1/public/brands/kuafor-defne", "Customer")]
    [InlineData("/API/V1/MANAGE/session", "Business")]
    public void AppForPath_FollowsSurface(string path, string expected) =>
        AppVersionPolicy.AppForPath(path).ToString().ShouldBe(expected);

    [Theory]
    [InlineData("/api/v1/admin/plans")]
    [InlineData("/api/v1/webhooks/sms/fake")]
    [InlineData("/api/v1/managers")]
    [InlineData("/health")]
    public void AppForPath_OtherSurfaces_AreNotChecked(string path) =>
        AppVersionPolicy.AppForPath(path).ShouldBeNull();

    [Theory]
    [InlineData("iOS")]
    [InlineData("Android")]
    public void TryParsePlatform_AcceptsContractValues(string text)
    {
        AppVersionPolicy.TryParsePlatform(text, out var platform).ShouldBeTrue();
        platform.ToString().ShouldBe(text);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("ios")]
    [InlineData("Web")]
    [InlineData("1")]
    public void TryParsePlatform_RejectsOthers(string? text) =>
        AppVersionPolicy.TryParsePlatform(text, out _).ShouldBeFalse();

    private static AppVersion V(string text) => AppVersion.TryParse(text, out var v) ? v : throw new ArgumentException(text, nameof(text));

    private static string Field<T>(SharedKernel.Result<T> result, string field)
    {
        result.IsSuccess.ShouldBeFalse();
        return result.Error.FieldErrors[field].Single();
    }
}
