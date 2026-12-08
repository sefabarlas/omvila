using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.Tests;

// Kural: bildirimler.md § SMS — GSM 03.38 Türkçe tekli kaydırma tablosuyla ≤ 150 birim = 1 kontör (sağlayıcının BTK "Bxxx" eki
// 5 birim); birleştirilmiş mesajda parça başına 149 birim, ek son parçaya sayılır; kontör = parça sayısı.
public sealed class SmsEncodingTests
{
    [Fact]
    public void TurkishShiftCharacters_StayGsm_AndCountTwoUnits()
    {
        var measure = SmsEncoding.Measure("şğıİŞĞç");

        measure.Encoding.ShouldBe(SmsEncodingKind.Gsm7Turkish);
        measure.Units.ShouldBe(14);
        measure.Segments.ShouldBe(1);
    }

    [Fact]
    public void BasicTableTurkishLetters_CountOneUnit()
    {
        // ö ü Ö Ü Ç temel tabloda.
        SmsEncoding.Measure("öüÖÜÇ").Units.ShouldBe(5);
    }

    [Theory]
    [InlineData(150, 1)]
    [InlineData(151, 2)]
    [InlineData(293, 2)]
    [InlineData(294, 3)]
    public void Gsm_SingleUpTo150_ThenSegmentsOf149WithProviderSuffix(int length, int segments) =>
        SmsEncoding.Measure(new string('a', length)).Segments.ShouldBe(segments);

    [Fact]
    public void Gsm_ShiftCharacterIsNotSplitAcrossSegments()
    {
        // 148 + ş (2) = 150 > 149: ş ikinci parçaya geçer; ikinci parça 2 + 142 + ek 5 = 149 → 2 parça (bölünseydi 148 + 1 ile sığardı).
        var text = new string('a', 148) + "ş" + new string('a', 142);
        var measure = SmsEncoding.Measure(text);

        measure.Units.ShouldBe(292);
        measure.Segments.ShouldBe(2);

        // 148 + ş, sonra 143 harf: ikinci parça 2 + 143 + ek 5 = 150 > 149 → 3 parça.
        SmsEncoding.Measure(new string('a', 148) + "ş" + new string('a', 143)).Segments.ShouldBe(3);
    }

    [Theory]
    [InlineData(70, 1)]
    [InlineData(71, 2)]
    [InlineData(134, 2)]
    [InlineData(135, 3)]
    public void CharacterOutsideTables_SwitchesToUcs2(int length, int segments)
    {
        var text = "✂" + new string('a', length - 1);
        var measure = SmsEncoding.Measure(text);

        measure.Encoding.ShouldBe(SmsEncodingKind.Ucs2);
        measure.Segments.ShouldBe(segments);
    }

    [Fact]
    public void Ucs2_SurrogatePairIsNotSplit()
    {
        // 66 birim + emoji (2 kod birimi) = 68 > 67: emoji ikinci parçaya geçer.
        var text = new string('a', 66) + "😀" + new string('a', 66);

        SmsEncoding.Measure(text).Segments.ShouldBe(3);
        SmsEncoding.Measure(new string('a', 65) + "😀" + new string('a', 67)).Segments.ShouldBe(2);
    }

    [Fact]
    public void EmptyText_IsOneSegment() => SmsEncoding.Measure(string.Empty).Segments.ShouldBe(1);
}
