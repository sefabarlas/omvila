// Şube saat dilimi oturum özetinde yok; kayıtta şube Europe/Istanbul ile oluşur (AGENTS.md § 5 varsayılanı).
// Şube ayrıntısı gereken sayfalar şubenin kendi timeZone değerini kullanır.
export const defaultTimeZone = 'Europe/Istanbul';

// Yürürlükteki aydınlatma metni sürümü (sureler-ve-ayarlar.md PrivacyNoticeVersion); kayıtta gönderilir ve sunucu
// yürürlüktekiyle karşılaştırır. Metin değişince birlikte güncellenir; scripts/check_legal_versions.py CI'da
// appsettings.json ve tanıtım sitesindeki metinle eşleştiğini denetler (T-156).
export const privacyNoticeVersion = '2026-12-19';

// "OMVILA'ya yaz" (HesapAskida; dilim-13).
export const supportEmail = 'info@omvila.com.tr';

// Kayıt ekranındaki bağlantılar: tanıtım sitesindeki yayımlanan metinler, yeni sekmede açılır (T-156).
export const termsOfUseUrl = 'https://omvila.com.tr/yasal/kullanim-kosullari/';
export const privacyNoticeUrl = 'https://omvila.com.tr/yasal/kvkk/';
