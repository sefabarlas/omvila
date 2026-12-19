using System.Text.RegularExpressions;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.Tests;

// Kural: bildirimler.md § WhatsApp şablonları — ad, değişken sayısı ve metin Meta'nın onayladığıyla birebir; bağlantının yalnız
// son parçası değişken; şablonu olmayan olay WhatsApp'a gitmez.
public sealed partial class WhatsAppTemplatesTests
{
    private const string Phone = "+905550000001";

    private static readonly Dictionary<string, string> Values = new(StringComparer.Ordinal)
    {
        ["salon"] = "Kuaför Defne",
        ["tarih"] = "Sal 25 Kas",
        ["yeni tarih"] = "Çar 26 Kas",
        ["saat"] = "14:30",
        ["hizmet"] = "Saç kesimi",
        ["personel"] = "Mert",
        ["bağlantı"] = "www.test.omvila.com.tr/r/AbCdEfGh12",
        ["b bağlantısı"] = "www.test.omvila.com.tr/b/ZyXwVuTs98",
        ["rezervasyon bağlantısı"] = "www.test.omvila.com.tr/kuafor-defne",
        ["dakika"] = "15",
        ["tutar"] = "150",
        ["süre"] = "2 saat",
        ["iban"] = "TR290006200000000006789001",
        ["alıcı"] = "Defne Kaya",
        ["kod"] = "OM4821",
    };

    public static TheoryData<string, string?> AllKeys()
    {
        var data = new TheoryData<string, string?>();
        foreach (var (eventCode, variant) in WhatsAppTemplates.Keys)
        {
            data.Add(eventCode, variant);
        }

        return data;
    }

    [Theory]
    [MemberData(nameof(AllKeys))]
    public void EveryTemplate_RendersAllParameters(string eventCode, string? variant)
    {
        var message = WhatsAppTemplates.TryRender(eventCode, Values, variant, Phone);

        message.ShouldNotBeNull();
        message.Body.ShouldNotContain("{");
        message.Parameters.ShouldAllBe(p => p.Length > 0 && !p.Contains('/') && !p.Contains('{'));
    }

    [Fact]
    public void UtilityTemplates_MatchTheApprovedTextsInTheDocs()
    {
        var documented = DocumentedTemplates();
        documented.Count.ShouldBe(11);

        var rendered = WhatsAppTemplates.Keys
            .Where(k => !string.Equals(k.EventCode, NotificationEvents.OtpCode, StringComparison.Ordinal))
            .Select(k => WhatsAppTemplates.TryRender(k.EventCode, Values, k.Variant, Phone)!)
            .ToList();

        rendered.Select(m => m.TemplateName).Distinct(StringComparer.Ordinal).ShouldBe(documented.Keys, ignoreOrder: true);
        foreach (var message in rendered)
        {
            var expected = documented[message.TemplateName];
            for (var i = 0; i < message.Parameters.Count; i++)
            {
                expected = expected.Replace($"{{{{{i + 1}}}}}", message.Parameters[i], StringComparison.Ordinal);
            }

            expected.ShouldNotContain("{{", customMessage: message.TemplateName);
            Flatten(message.Body.Replace("www.test.omvila.com.tr", "https://omvila.com.tr", StringComparison.Ordinal))
                .ShouldBe(Flatten(expected) + " Bu mesaj işletme adına OMVILA ile gönderilmiştir.");
        }
    }

    [Fact]
    public void Link_SendsOnlyTheCode_AndKeepsTheRealAddressInTheRecord()
    {
        var message = WhatsAppTemplates.TryRender(NotificationEvents.AppointmentReminder, Values, SmsTemplates.SameDayVariant, Phone)!;

        message.TemplateName.ShouldBe("randevu_hatirlatma");
        message.Parameters.ShouldBe(["Kuaför Defne", "Bugün 14:30", "AbCdEfGh12"]);
        message.Body.ShouldContain("www.test.omvila.com.tr/r/AbCdEfGh12");
    }

    [Fact]
    public void OtpCode_UsesTheAuthenticationTemplateWithOnlyTheCode()
    {
        var message = WhatsAppTemplates.TryRender(
            NotificationEvents.OtpCode, new Dictionary<string, string>(StringComparer.Ordinal) { ["kod"] = "482931" }, null, Phone)!;

        message.TemplateName.ShouldBe("giris_kodu");
        message.IsOneTimeCode.ShouldBeTrue();
        message.Parameters.ShouldBe(["482931"]);
    }

    [Theory]
    [InlineData(NotificationEvents.ReviewInvite, null)]
    [InlineData(NotificationEvents.WalkInAlmostTurn, null)]
    [InlineData(NotificationEvents.StaffInvite, null)]
    [InlineData(NotificationEvents.AppointmentLink, null)]
    [InlineData(NotificationEvents.AppointmentReminder, SmsTemplates.ManualVariant)]
    public void EventsWithoutTemplate_DoNotUseWhatsApp(string eventCode, string? variant)
    {
        WhatsAppTemplates.Has(eventCode, variant).ShouldBeFalse();
        WhatsAppTemplates.TryRender(eventCode, Values, variant, Phone).ShouldBeNull();
    }

    [Fact]
    public void MissingValue_ReturnsNull()
    {
        var values = Values.Where(v => !string.Equals(v.Key, "bağlantı", StringComparison.Ordinal)).ToDictionary(StringComparer.Ordinal);

        WhatsAppTemplates.TryRender(NotificationEvents.DepositAwaiting, values, null, Phone).ShouldBeNull();
    }

    [Fact]
    public void Parameters_CollapseWhitespaceAndReplaceEmptyValues()
    {
        var values = new Dictionary<string, string>(Values, StringComparer.Ordinal) { ["salon"] = " Kuaför\n\tDefne    Kadıköy ", ["hizmet"] = " " };

        var message = WhatsAppTemplates.TryRender(NotificationEvents.AppointmentApproved, values, null, Phone)!;

        message.Parameters[0].ShouldBe("Kuaför Defne Kadıköy");
        message.Parameters[2].ShouldBe("-");
    }

    private static string Flatten(string text) => Whitespace().Replace(text.Replace(" · ", " ", StringComparison.Ordinal), " ").Trim();

    // Tablo satırı: | `ad` | olay | değişkenler | `satır` · `satır` … |
    private static Dictionary<string, string> DocumentedTemplates()
    {
        var root = new DirectoryInfo(AppContext.BaseDirectory);
        while (root is not null && !File.Exists(Path.Combine(root.FullName, "docs", "standartlar", "bildirimler.md")))
        {
            root = root.Parent;
        }

        var lines = File.ReadAllLines(Path.Combine(root.ShouldNotBeNull().FullName, "docs", "standartlar", "bildirimler.md"));
        var section = lines.SkipWhile(l => !l.StartsWith("## WhatsApp şablonları", StringComparison.Ordinal)).Skip(1)
            .TakeWhile(l => !l.StartsWith("## ", StringComparison.Ordinal));
        return section
            .Select(l => l.Split('|', StringSplitOptions.TrimEntries))
            .Where(c => c.Length == 6 && c[1].StartsWith('`'))
            .ToDictionary(
                c => c[1].Trim('`'),
                c => string.Join(' ', BodyLine().Matches(BeforeNote(c[4])).Select(m => m.Groups["line"].Value)),
                StringComparer.Ordinal);
    }

    // Gövdeden sonra parantez içinde not olabilir ("reddedildi" yazılmaz…).
    private static string BeforeNote(string cell) => cell.Contains("` (", StringComparison.Ordinal) ? cell[..(cell.IndexOf("` (", StringComparison.Ordinal) + 1)] : cell;

    [GeneratedRegex("`(?<line>[^`]+)`", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex BodyLine();

    [GeneratedRegex(@"\s+", RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex Whitespace();
}
