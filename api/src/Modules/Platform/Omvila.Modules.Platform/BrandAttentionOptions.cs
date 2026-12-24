namespace Omvila.Modules.Platform;

/// <summary>"Platform:BrandAttention" (sureler-ve-ayarlar.md § Abonelik ve platform; Dilim 12, T-185): dikkat işaretlerinin eşikleri.</summary>
public sealed class BrandAttentionOptions
{
    /// <summary>InactiveDays: bu kadar gündür hiçbir kullanıcısı etkin olmayan marka "Giriş yok" işareti alır.</summary>
    public int InactiveDays { get; set; }

    /// <summary>AppointmentDropPercent: son 7 gün, önceki 4 haftanın haftalık ortalamasının bu yüzdesinden azsa "Randevu düştü".</summary>
    public int AppointmentDropPercent { get; set; }

    /// <summary>AppointmentDropMinWeekly: haftalık ortalama bundan azsa "Randevu düştü" hesaplanmaz.</summary>
    public int AppointmentDropMinWeekly { get; set; }

    /// <summary>FailedMessageMinCount: "Mesaj iletilemiyor" için son 7 günün en az başarısız mesajı.</summary>
    public int FailedMessageMinCount { get; set; }

    /// <summary>FailedMessagePercent: "Mesaj iletilemiyor" için başarısızların denenenlere en az oranı (yüzde).</summary>
    public int FailedMessagePercent { get; set; }

    internal bool IsValid() =>
        InactiveDays > 0 && AppointmentDropPercent is > 0 and <= 100 && AppointmentDropMinWeekly > 0
        && FailedMessageMinCount > 0 && FailedMessagePercent is > 0 and <= 100;
}
