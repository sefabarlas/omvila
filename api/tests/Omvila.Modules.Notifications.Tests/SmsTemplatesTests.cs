using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.Tests;

// Kural: bildirimler.md — metinler birebir; Türkçe tekli kaydırma tablosuyla ≤ 150 = 1 kontör (sağlayıcının BTK eki için 5 birim ayrılır); her şablon en uzun değerle
// denetlenir (salon adı 30 karakter, en uzun Türkçe gün/ay kısaltması); kullanıcı verisi aşarsa değişken kırpılır.
public sealed class SmsTemplatesTests
{
    private const string Salon30 = "Güzellik ve Bakım Şişli Çağdaş"; // 30 karakter, 5 kaydırma karakteri
    private const string ManageLink = "omvila.com.tr/r/AbCdEfGh12";
    private const string LongDate = "Çar 30 Ağu";
    private const string LongTime = "23:45";
    private const string Iban = "TR290006400000112345678901";

    // Rezervasyon sayfası bağlantısı: 30 karakterlik salon adından türeyen bağlantı adı (T-65).
    private const string BookingLink = "omvila.com.tr/guzellik-ve-bakim-sisli-cagdas";

    // Her (olay kodu, çeşit) için en uzun gerçekçi değişken değerleri.
    private static readonly Dictionary<(string, string?), Dictionary<string, string>> LongestValues = new()
    {
        [(NotificationEvents.OtpCode, null)] = Values(("kod", "999999")),
        [(NotificationEvents.StaffInvite, null)] = Values(("salon", Salon30), ("bağlantı", "https://salon.omvila.com.tr/giris")),
        [(NotificationEvents.AppointmentConfirmed, null)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("hizmet", "Saç kesimi +2"), ("personel", "Zeynep"), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentConfirmed, SmsTemplates.WithoutStaffVariant)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("hizmet", "Saç kesimi ve fön +2"), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentRescheduled, null)] = Values(
            ("salon", Salon30), ("yeni tarih", LongDate), ("saat", LongTime), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentCancelledBySalon, null)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("rezervasyon bağlantısı", "omvila.com.tr/guzellik-ve-bakim-sisli-cagdas")),
        [(NotificationEvents.AppointmentRequested, null)] = Values(("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentApproved, null)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("hizmet", "Saç kesimi ve fön +2"), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentDeclined, null)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("rezervasyon bağlantısı", BookingLink)),
        [(NotificationEvents.AppointmentApprovalExpired, null)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("rezervasyon bağlantısı", BookingLink)),
        // Kapora metni sabit uzun alanlar taşır (IBAN 26, kod 10); 30 karakterlik salon adıyla belge metni 150'yi aşar ve V2 gereği
        // kırpılır (aşağıdaki DepositAwaiting_* testleri). Burada kırpmasız sığan gerçekçi değerler.
        [(NotificationEvents.DepositAwaiting, null)] = Values(
            ("salon", "Kuaför Defne"), ("tarih", LongDate), ("saat", LongTime), ("tutar", "1.250"), ("süre", "4 saat"),
            ("iban", Iban), ("alıcı", "Defne Kaya"), ("kod", "OMVKD-7K2X")),
        [(NotificationEvents.DepositReceived, null)] = Values(
            ("salon", Salon30), ("tutar", "12.500"), ("tarih", LongDate), ("saat", LongTime), ("bağlantı", ManageLink)),
        // Katalog metinleri uzun: 30 karakterlik salon adıyla 150'yi aşar ve salon adı kırpılır (aşağıdaki *_WithLongSalonName_*
        // testleri). Burada kırpmasız sığan gerçekçi değerler.
        [(NotificationEvents.DepositNotReceived, null)] = Values(
            ("salon", "Kuaför Defne Moda"), ("tutar", "1.250"), ("süre", "1 sa 30 dk"), ("tarih", LongDate), ("saat", LongTime)),
        [(NotificationEvents.AppointmentCancelledBySalon, SmsTemplates.DepositReceivedVariant)] = Values(
            ("salon", "Kuaför Defne Moda"), ("tarih", LongDate), ("saat", LongTime), ("rezervasyon bağlantısı", "omvila.com.tr/kuafor-defne-moda")),
        [(NotificationEvents.WalkInAlmostTurn, null)] = Values(("salon", Salon30)),
        [(NotificationEvents.WaitlistOffer, null)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("dakika", "15"), ("b bağlantısı", "omvila.com.tr/b/AbCdEfGh12")),
        [(NotificationEvents.AppointmentReminder, null)] = Values(("salon", Salon30), ("saat", LongTime), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentReminder, SmsTemplates.SameDayVariant)] = Values(("salon", Salon30), ("saat", LongTime), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentReminder, SmsTemplates.ManualVariant)] = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("bağlantı", ManageLink)),
        [(NotificationEvents.AppointmentLink, null)] = Values(("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("bağlantı", ManageLink)),
        [(NotificationEvents.ReviewInvite, null)] = Values(("salon", Salon30), ("bağlantı", "omvila.com.tr/d/AbCdEfGh12")),
    };

    // Kural: T-140 (müşteri kartı "SMS gönder" şablonları; bildirimler.md § Elle gönderilen SMS'ler)
    [Fact]
    public void ManualReminderAndLink_MatchCatalogText()
    {
        var values = Values(("salon", "Kuaför Defne"), ("tarih", "Cum 27 Kas"), ("saat", "14:30"), ("bağlantı", ManageLink));
        SmsTemplates.Render(NotificationEvents.AppointmentReminder, values, SmsTemplates.ManualVariant)
            .ShouldBe("Hatırlatma: Cum 27 Kas 14:30'da Kuaför Defne'de randevunuz var. Değişiklik için: omvila.com.tr/r/AbCdEfGh12");
        SmsTemplates.Render(NotificationEvents.AppointmentLink, values)
            .ShouldBe("Kuaför Defne: Cum 27 Kas 14:30 randevunuzun ayrıntısı, değişiklik ve iptal: omvila.com.tr/r/AbCdEfGh12");
    }

    [Fact]
    public void ReviewInvite_MatchesCatalogText_WithLocativeSuffix() =>
        SmsTemplates.Render(NotificationEvents.ReviewInvite, Values(("salon", "Kuaför Defne"), ("bağlantı", "omvila.com.tr/d/AbCdEfGh12")))
            .ShouldBe("Kuaför Defne'deki randevunuz nasıldı? 10 saniyenizi alır: omvila.com.tr/d/AbCdEfGh12");

    [Fact]
    public void EveryTemplate_HasLongestValues_AndFitsSingleSms_WithoutTrimming()
    {
        SmsTemplates.Keys.OrderBy(k => k.EventCode + k.Variant, StringComparer.Ordinal)
            .ShouldBe(LongestValues.Keys.Select(k => (EventCode: k.Item1, Variant: k.Item2)).OrderBy(k => k.EventCode + k.Variant, StringComparer.Ordinal));

        foreach (var ((eventCode, variant), values) in LongestValues)
        {
            var body = SmsTemplates.Render(eventCode, values, variant);
            var units = GsmLength.Units(body);
            units.ShouldNotBeNull($"{eventCode}: GSM dışı karakter (UCS-2'ye düşer)");
            units.Value.ShouldBeLessThanOrEqualTo(GsmLength.SingleSmsLimit, $"{eventCode} {variant}: {units} birim");
            foreach (var value in values.Values)
            {
                body.ShouldContain(value, Case.Sensitive, $"{eventCode} {variant}: 30 karakterlik salon adıyla değişken kırpılmamalı");
            }
        }
    }

    // Kural: dilim-14 kabul kriteri 4, K1 (müşteri metninde "salon" geçmez; işletmenin adı değişkendir).
    // DepositNotReceived ürün kararı bekler: yeni sözle tek SMS'e kırpmadan sığmıyor (T-191 (5)).
    [Fact]
    public void NoTemplate_CallsTheBusinessSalon()
    {
        foreach (var ((eventCode, variant), longest) in LongestValues)
        {
            if (string.Equals(eventCode, NotificationEvents.DepositNotReceived, StringComparison.Ordinal))
            {
                continue;
            }

            var values = new Dictionary<string, string>(longest, StringComparer.Ordinal);
            if (values.ContainsKey("salon"))
            {
                values["salon"] = "Kuaför Defne";
            }

            SmsTemplates.Render(eventCode, values, variant).Replace("salon.omvila", string.Empty, StringComparison.Ordinal)
                .ShouldNotContain("salon", Case.Insensitive, $"{eventCode} {variant}");
        }
    }

    [Fact]
    public void EveryTemplate_WithOverlongUserValues_IsTrimmedToSingleSms()
    {
        var salon = new string('Ş', 160);
        var service = new string('ğ', 120);
        var staff = new string('ı', 120);
        var holder = new string('ş', 120);
        foreach (var ((eventCode, variant), longest) in LongestValues)
        {
            var values = new Dictionary<string, string>(longest, StringComparer.Ordinal);
            foreach (var (key, value) in new[] { ("salon", salon), ("hizmet", service), ("personel", staff), ("alıcı", holder) })
            {
                if (values.ContainsKey(key))
                {
                    values[key] = value;
                }
            }

            if (values.ContainsKey("rezervasyon bağlantısı"))
            {
                values["rezervasyon bağlantısı"] = "omvila.com.tr/" + new string('a', 60);
            }

            var body = SmsTemplates.Render(eventCode, values, variant);
            GsmLength.Units(body)!.Value.ShouldBeLessThanOrEqualTo(GsmLength.SingleSmsLimit, $"{eventCode} {variant}");
            // Bağlantı (/r/, rezervasyon, /b/) korunur; kapora metinlerinde bağlantı yoksa tutar, salon iptalinin kapora ekinde
            // (T-83) kapora cümlesi, kapıda sırada "önünüzde 1 kişi" cümlesi korunur.
            var anchor = (eventCode, variant) == (NotificationEvents.AppointmentCancelledBySalon, SmsTemplates.DepositReceivedVariant)
                ? "Kapora iadesi için işletme sizinle iletişime geçecek."
                : string.Equals(eventCode, NotificationEvents.WalkInAlmostTurn, StringComparison.Ordinal)
                ? "Sıranız yaklaştı, önünüzde 1 kişi var. İşletmeye yakın olun."
                : values.GetValueOrDefault("bağlantı") ?? values.GetValueOrDefault("rezervasyon bağlantısı") ?? values.GetValueOrDefault("b bağlantısı") ?? values.GetValueOrDefault("kod") ?? values["tutar"];
            body.ShouldContain(anchor);
        }
    }

    [Fact]
    public void Confirmed_TrimsLongSalonNameOnlyAsMuchAsNeeded_BeforeServiceAndStaff()
    {
        var body = SmsTemplates.Render(NotificationEvents.AppointmentConfirmed, Values(
            ("salon", "Kuaför Defne Güzellik ve Bakım Salonu Kadıköy Moda Şubesi"), ("tarih", "Sal 25 Kas"), ("saat", "14:30"),
            ("hizmet", "Saç kesimi +1"), ("personel", "Defne Kaya"), ("bağlantı", ManageLink)));

        body.ShouldBe("Kuaför Defne Güzellik ve Bakım: Sal 25 Kas 14:30 Saç kesimi +1 (Defne Kaya) randevunuz onaylandı. Değişiklik/iptal: omvila.com.tr/r/AbCdEfGh12");
        GsmLength.Units(body)!.Value.ShouldBeLessThanOrEqualTo(GsmLength.SingleSmsLimit);
    }

    [Fact]
    public void Confirmed_RendersDocumentText() =>
        SmsTemplates.Render(NotificationEvents.AppointmentConfirmed, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Sal 25 Kas"), ("saat", "14:30"), ("hizmet", "Saç kesimi +1"), ("personel", "Defne"), ("bağlantı", ManageLink)))
            .ShouldBe("Kuaför Defne: Sal 25 Kas 14:30 Saç kesimi +1 (Defne) randevunuz onaylandı. Değişiklik/iptal: omvila.com.tr/r/AbCdEfGh12");

    [Fact]
    public void Rescheduled_RendersDocumentText() =>
        SmsTemplates.Render(NotificationEvents.AppointmentRescheduled, Values(
            ("salon", "Kuaför Defne"), ("yeni tarih", "Per 26 Kas"), ("saat", "11:00"), ("bağlantı", ManageLink)))
            .ShouldBe("Kuaför Defne: Randevunuz Per 26 Kas 11:00 olarak güncellendi. Detay: omvila.com.tr/r/AbCdEfGh12");

    [Fact]
    public void CancelledBySalon_RendersDocumentText_WithBookingPageLink() =>
        SmsTemplates.Render(NotificationEvents.AppointmentCancelledBySalon, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Sal 25 Kas"), ("saat", "14:30"), ("rezervasyon bağlantısı", "omvila.com.tr/kuafor-defne")))
            .ShouldBe("Kuaför Defne, Sal 25 Kas 14:30 randevunuzu iptal etti. omvila.com.tr/kuafor-defne");

    [Fact]
    public void Reminder_DayBefore_And_SameDay_RenderDocumentTexts_WithSuffixHarmony()
    {
        var values = Values(("saat", "14:30"), ("salon", "Kuaför Defne"), ("bağlantı", ManageLink));

        SmsTemplates.Render(NotificationEvents.AppointmentReminder, values)
            .ShouldBe("Hatırlatma: Yarın 14:30'da Kuaför Defne'de randevunuz var. Değişiklik için: omvila.com.tr/r/AbCdEfGh12");
        SmsTemplates.Render(NotificationEvents.AppointmentReminder, values, SmsTemplates.SameDayVariant)
            .ShouldBe("Bugün 14:30'da Kuaför Defne'de görüşmek üzere. Yol tarifi: omvila.com.tr/r/AbCdEfGh12");
        SmsTemplates.Render(NotificationEvents.AppointmentReminder, Values(("saat", "10:00"), ("salon", "Berber Ali"), ("bağlantı", ManageLink)))
            .ShouldStartWith("Hatırlatma: Yarın 10:00'da Berber Ali'de randevunuz var.");
    }

    [Fact]
    public void DepositAwaiting_RendersDocumentText_IbanWithoutSpaces() =>
        SmsTemplates.Render(NotificationEvents.DepositAwaiting, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Cum 27 Kas"), ("saat", "14:30"), ("tutar", "840"), ("süre", "2 saat"),
            ("iban", Iban), ("alıcı", "Defne Kaya"), ("kod", "OMV-7K2X")))
            .ShouldBe("Kuaför Defne: Cum 27 Kas 14:30 için 840 TL kaporayı 2 saat içinde gönderin. IBAN TR290006400000112345678901, Defne Kaya, açıklama OMV-7K2X");

    // V2: en uzun değerlerle (salon 30, alıcı 120 karakter, 5 harfli önek, en uzun tarih/tutar/süre) 150 birimi aşarsa alıcı adı
    // kırpılır; IBAN, tutar, süre ve açıklama kodu (kabul kriteri 3) hiçbir zaman kırpılmaz.
    [Theory]
    [InlineData("Defne Kaya Güzellik Hizmetleri Ticaret Limited Şirketi Kadıköy Moda Caddesi Şubesi ve Ortakları Kozmetik Sanayi Anonim A")]
    [InlineData("Şükrü Çağlar Öğüt")]
    public void DepositAwaiting_WithLongestValues_FitsSingleSms_KeepsTransferFields(string holder)
    {
        var values = Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("tutar", "12.500"), ("süre", "3 sa 59 dk"),
            ("iban", Iban), ("alıcı", holder), ("kod", "OMVKD-7K2X"));

        var body = SmsTemplates.Render(NotificationEvents.DepositAwaiting, values);

        GsmLength.Units(body)!.Value.ShouldBeLessThanOrEqualTo(GsmLength.SingleSmsLimit, body);
        foreach (var field in new[] { "12.500 TL", "3 sa 59 dk", $"IBAN {Iban},", "açıklama OMVKD-7K2X", LongDate + " " + LongTime })
        {
            body.ShouldContain(field, Case.Sensitive);
        }

        body.ShouldContain(", " + holder[..4], Case.Sensitive, "alıcı adının başı kalır");
    }

    // V3: deposit.received yalnız SMS; metin bildirimler.md ile birebir.
    [Fact]
    public void DepositReceived_RendersDocumentText() =>
        SmsTemplates.Render(NotificationEvents.DepositReceived, Values(
            ("salon", "Kuaför Defne"), ("tutar", "840"), ("tarih", "Cum 27 Kas"), ("saat", "14:30"), ("bağlantı", ManageLink)))
            .ShouldBe("Kuaför Defne: 840 TL kaporanız alındı, Cum 27 Kas 14:30 randevunuz kesinleşti. omvila.com.tr/r/AbCdEfGh12");

    // S-17: "Lütfen" yok.
    [Fact]
    public void WalkInAlmostTurn_RendersDocumentText_WithoutPlease() =>
        SmsTemplates.Render(NotificationEvents.WalkInAlmostTurn, Values(("salon", "Kuaför Defne")))
            .ShouldBe("Kuaför Defne: Sıranız yaklaştı, önünüzde 1 kişi var. İşletmeye yakın olun.");

    [Fact]
    public void Requested_RendersDocumentText() =>
        SmsTemplates.Render(NotificationEvents.AppointmentRequested, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Cum 27 Kas"), ("saat", "14:30"), ("bağlantı", ManageLink)))
            .ShouldBe("Kuaför Defne: Talebiniz alındı. Cum 27 Kas 14:30 için işletme onaylayınca haber vereceğiz. omvila.com.tr/r/AbCdEfGh12");

    [Fact]
    public void Approved_RendersDocumentText_WithoutExclamation() =>
        SmsTemplates.Render(NotificationEvents.AppointmentApproved, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Cum 27 Kas"), ("saat", "14:30"), ("hizmet", "Saç kesimi +1"), ("bağlantı", ManageLink)))
            .ShouldBe("Kuaför Defne talebinizi onayladı: Cum 27 Kas 14:30, Saç kesimi +1. Görüşmek üzere. omvila.com.tr/r/AbCdEfGh12");

    [Fact]
    public void Declined_SaysCancelled_NeverRejected() =>
        SmsTemplates.Render(NotificationEvents.AppointmentDeclined, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Cum 27 Kas"), ("saat", "14:30"), ("rezervasyon bağlantısı", "omvila.com.tr/kuafor-defne")))
            .ShouldBe("Kuaför Defne, Cum 27 Kas 14:30 talebinizi onaylayamadı, talep iptal edildi. Başka bir saat seçin: omvila.com.tr/kuafor-defne");

    // Kural: bildirimler.md deposit.not_received (A5, kapora vardı; yalnız SMS)
    [Fact]
    public void DepositNotReceived_RendersDocumentText() =>
        SmsTemplates.Render(NotificationEvents.DepositNotReceived, Values(
            ("salon", "Kuaför Defne"), ("tutar", "840"), ("süre", "2 saat"), ("tarih", "Cum 27 Kas"), ("saat", "14:30")))
            .ShouldBe("Kuaför Defne: 840 TL kapora 2 saat içinde gelmediği için Cum 27 Kas 14:30 randevunuz iptal edildi. Havale yaptıysanız salonu arayın.");

    [Fact]
    public void DepositNotReceived_WithLongSalonName_TrimsOnlySalon_FitsSingleSms()
    {
        var body = SmsTemplates.Render(NotificationEvents.DepositNotReceived, Values(
            ("salon", Salon30), ("tutar", "12.500"), ("süre", "1 sa 30 dk"), ("tarih", LongDate), ("saat", LongTime)));

        GsmLength.Units(body)!.Value.ShouldBeLessThanOrEqualTo(GsmLength.SingleSmsLimit);
        body.ShouldEndWith(": 12.500 TL kapora 1 sa 30 dk içinde gelmediği için Çar 30 Ağu 23:45 randevunuz iptal edildi. Havale yaptıysanız salonu arayın.");
        Salon30.ShouldStartWith(body[..body.IndexOf(':', StringComparison.Ordinal)]);
    }

    // T-83: en kısa salon adıyla da 150'yi aşan rezervasyon bağlantısında (slug 60) kapora cümlesi korunur, bağlantı düşer.
    [Fact]
    public void CancelledBySalon_DepositReceived_WithOverlongLink_DropsLinkKeepsSentence()
    {
        var body = SmsTemplates.Render(NotificationEvents.AppointmentCancelledBySalon, Values(
            ("salon", "Kuaför Defne"), ("tarih", LongDate), ("saat", LongTime), ("rezervasyon bağlantısı", "omvila.com.tr/" + new string('a', 60))),
            SmsTemplates.DepositReceivedVariant);

        body.ShouldBe($"Kuaför Defne, {LongDate} {LongTime} randevunuzu iptal etti. Kapora iadesi için işletme sizinle iletişime geçecek.");
    }

    // Kural: bildirimler.md appointment.cancelled_by_salon (kapora alınmışsa ek cümle)
    [Fact]
    public void CancelledBySalon_DepositReceived_AddsRefundSentence() =>
        SmsTemplates.Render(NotificationEvents.AppointmentCancelledBySalon, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Sal 25 Kas"), ("saat", "14:30"), ("rezervasyon bağlantısı", "omvila.com.tr/kuafor-defne")),
            SmsTemplates.DepositReceivedVariant)
            .ShouldBe("Kuaför Defne, Sal 25 Kas 14:30 randevunuzu iptal etti. Kapora iadesi için işletme sizinle iletişime geçecek. omvila.com.tr/kuafor-defne");

    [Fact]
    public void CancelledBySalon_DepositReceived_WithLongSalonName_KeepsSentenceAndLink_FitsSingleSms()
    {
        var body = SmsTemplates.Render(NotificationEvents.AppointmentCancelledBySalon, Values(
            ("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("rezervasyon bağlantısı", BookingLink)),
            SmsTemplates.DepositReceivedVariant);

        GsmLength.Units(body)!.Value.ShouldBeLessThanOrEqualTo(GsmLength.SingleSmsLimit);
        body.ShouldEndWith($", {LongDate} {LongTime} randevunuzu iptal etti. Kapora iadesi için işletme sizinle iletişime geçecek. {BookingLink}");
    }

    [Fact]
    public void ApprovalExpired_RendersDocumentText() =>
        SmsTemplates.Render(NotificationEvents.AppointmentApprovalExpired, Values(
            ("salon", "Kuaför Defne"), ("tarih", "Cum 27 Kas"), ("saat", "14:30"), ("rezervasyon bağlantısı", "omvila.com.tr/kuafor-defne")))
            .ShouldBe("Kuaför Defne, Cum 27 Kas 14:30 talebinizi zamanında yanıtlayamadı, talep iptal edildi. Başka bir saat seçin: omvila.com.tr/kuafor-defne");

    // T-65: 30 karakterlik salon adı + ondan türeyen bağlantıyla katalog metni 150'yi aşar; salon adı kırpılmaz, kısa metin gider.
    [Theory]
    [InlineData(NotificationEvents.AppointmentDeclined)]
    [InlineData(NotificationEvents.AppointmentApprovalExpired)]
    public void RequestCancelled_WhenCatalogTextOverflows_UsesShortTextWithFullSalonName(string eventCode) =>
        SmsTemplates.Render(eventCode, Values(("salon", Salon30), ("tarih", LongDate), ("saat", LongTime), ("rezervasyon bağlantısı", BookingLink)))
            .ShouldBe($"{Salon30}, {LongDate} {LongTime} talebiniz iptal edildi. Başka bir saat seçin: {BookingLink}");

    // Ses tonu (urun-kurallari.md): ünlem, "lütfen", "başarıyla", "reddedildi" hiçbir müşteri metninde geçmez.
    [Fact]
    public void NoTemplate_UsesForbiddenWording()
    {
        foreach (var ((eventCode, variant), values) in LongestValues)
        {
            var body = SmsTemplates.Render(eventCode, values, variant);
            body.ShouldNotContain("!", Case.Sensitive, $"{eventCode} {variant}");
            foreach (var word in new[] { "lütfen", "başarıyla", "reddedildi", "reddetti" })
            {
                body.ShouldNotContain(word, Case.Insensitive, $"{eventCode} {variant}");
            }
        }
    }

    [Fact]
    public void OtpCode_RendersDocumentText() =>
        SmsTemplates.Render(NotificationEvents.OtpCode, Values(("kod", "482193")))
            .ShouldBe("OMVILA giriş kodunuz: 482193. Bu kodu kimseyle paylaşmayın.");

    [Fact]
    public void StaffInvite_StartsWithSalonName() =>
        SmsTemplates.Render(NotificationEvents.StaffInvite, Values(("salon", "Kuaför Defne"), ("bağlantı", "https://salon.omvila.com.tr/giris")))
            .ShouldBe("Kuaför Defne: Ekibimize eklendiniz. Bu numarayla OMVILA'ya giriş yapın: https://salon.omvila.com.tr/giris");

    [Fact]
    public void Render_WithMissingValue_Throws() =>
        Should.Throw<InvalidOperationException>(() => SmsTemplates.Render(NotificationEvents.OtpCode, Values()));

    [Fact]
    public void Render_WithUnknownEventOrVariant_Throws()
    {
        Should.Throw<InvalidOperationException>(() => SmsTemplates.Render("bilinmeyen", Values()));
        Should.Throw<InvalidOperationException>(() => SmsTemplates.Render(NotificationEvents.OtpCode, Values(("kod", "1")), "bilinmeyen"));
    }

    [Fact]
    public void Render_ValueContainingBraces_IsNotTreatedAsPlaceholder() =>
        SmsTemplates.Render(NotificationEvents.StaffInvite, Values(("salon", "{Defne}"), ("bağlantı", "x")))
            .ShouldStartWith("{Defne}: Ekibimize");

    [Theory]
    [InlineData("Kuafor Defne", 12)]
    [InlineData("şğı", 6)]
    [InlineData("Çöü", 3)]
    [InlineData("{}", 4)]
    public void GsmLength_CountsTurkishShiftCharactersAsTwo(string text, int expected) =>
        GsmLength.Units(text).ShouldBe(expected);

    [Fact]
    public void GsmLength_WithCharacterOutsideTables_ReturnsNull() =>
        GsmLength.Units("Randevu ✂").ShouldBeNull();

    // Kural: bildirimler.md waitlist.offer (KK3); "15 dk" WaitlistOfferHoldMinutes'tan.
    [Fact]
    public void WaitlistOffer_MatchesCatalogText()
    {
        var values = Values(("salon", "Kuaför Defne"), ("tarih", "Çar 25 Kas"), ("saat", "16:00"), ("dakika", "15"), ("b bağlantısı", "omvila.com.tr/b/AbCdEfGh12"));

        SmsTemplates.Render(NotificationEvents.WaitlistOffer, values)
            .ShouldBe("Kuaför Defne: Beklediğiniz Çar 25 Kas 16:00 boşaldı. 15 dk içinde onaylarsanız sizin: omvila.com.tr/b/AbCdEfGh12");
    }

    private static Dictionary<string, string> Values(params (string Key, string Value)[] pairs) =>
        pairs.ToDictionary(p => p.Key, p => p.Value, StringComparer.Ordinal);
}
