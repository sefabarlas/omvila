using System.Text.RegularExpressions;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Tenancy.Tests;

// Kural: sözleşme IndustryCode; dilim-14 kabul kriteri 3 (yeni türün Türkçe adı görünür, kod görünmez).
public sealed partial class IndustryNamesTests
{
    [Fact]
    public void Codes_MatchContractEnum()
    {
        var contract = File.ReadAllText(Path.Combine(RepoRoot(), "contracts", "openapi.yaml"));
        var block = contract.Split("\n    IndustryCode:\n", 2)[1].Split("\n    Version:", 2)[0];
        var contractCodes = EnumItem().Matches(block).Select(m => m.Groups["code"].Value).ToList();

        contractCodes.ShouldNotBeEmpty();
        IndustryNames.Codes.ShouldBe(contractCodes, ignoreOrder: true);
    }

    [Theory]
    [InlineData("tattoo", "Dövme ve piercing")]
    [InlineData("pet_grooming", "Pet kuaförü")]
    [InlineData("personal_training", "Kişisel antrenör")]
    [InlineData("tutoring", "Özel ders")]
    [InlineData("photography", "Fotoğraf stüdyosu")]
    [InlineData("consulting", "Danışmanlık ve koçluk")]
    public void For_ReturnsTurkishName(string code, string expected) => IndustryNames.For(code).ShouldBe(expected);

    [Fact]
    public void For_ReturnsNull_WhenCodeHasNoName()
    {
        IndustryNames.For("other").ShouldBeNull();
        IndustryNames.For("kuafor").ShouldBeNull();
        IndustryNames.For(null).ShouldBeNull();
    }

    private static string RepoRoot()
    {
        var dir = new DirectoryInfo(AppContext.BaseDirectory);
        while (dir is not null && !File.Exists(Path.Combine(dir.FullName, "contracts", "openapi.yaml")))
        {
            dir = dir.Parent;
        }

        return dir?.FullName ?? throw new InvalidOperationException("Depo kökü bulunamadı.");
    }

    [GeneratedRegex(@"^        - (?<code>[a-z_]+)$", RegexOptions.Multiline | RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 1000)]
    private static partial Regex EnumItem();
}
