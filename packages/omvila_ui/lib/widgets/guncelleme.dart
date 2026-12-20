// Güncelleme ekranı ve şeridi (T-182; design/ekranlar/*/GuncellemeZorunlu,
// MainGuncellemeVar). İkonlar uygulamadan gelir (Lucide: refresh-cw,
// arrow-right, globe, sparkles, x).
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/theme/omvila_theme.dart';
import 'package:omvila_ui/widgets/buton.dart';

/// Tam ekran "Uygulamayı güncelleyin": geri dönüşü yok, uygulamanın yerine
/// çizilir. Kart ekranın ortasında.
class GuncellemeZorunluEkrani extends StatelessWidget {
  /// Ekran.
  const new({
    required this.aciklama,
    required this.magazaEtiketi,
    required this.yukluSurum,
    required this.gerekenSurum,
    required this.onGuncelle,
    required this.ikon,
    required this.guncelleIkonu,
    this.ikincilEtiket,
    this.ikincilIkon,
    this.onIkincil,
    super.key,
  });

  /// Uygulamaya göre gövde metni.
  final String aciklama;

  /// "App Store'da güncelle" / "Google Play'de güncelle".
  final String magazaEtiketi;

  /// Yüklü sürüm ("1.0.0").
  final String yukluSurum;

  /// Gereken en düşük sürüm; bilinmiyorsa alt satırda yalnız yüklü sürüm.
  final String? gerekenSurum;

  /// Mağazayı açar.
  final VoidCallback onGuncelle;

  /// Kutudaki ikon (refresh-cw).
  final IconData ikon;

  /// Birincil butonun ikonu (arrow-right).
  final IconData guncelleIkonu;

  /// İkincil eylem ("Salon panelini aç"); null ise yok.
  final String? ikincilEtiket;

  /// İkincil eylemin ikonu (globe).
  final IconData? ikincilIkon;

  /// İkincil eylem.
  final VoidCallback? onIkincil;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final ikincil = OmvilaYazi.ikincil.copyWith(
      fontSize: 13,
      height: 18 / 13,
      color: r.metinIkincil,
    );
    final gereken = gerekenSurum;
    return Material(
      color: r.zemin,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: OmvilaBosluk.bosluk4,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: r.zeminYukseltilmis,
                borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
                boxShadow: context.omvilaGolgeler.golgeSm,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk6,
                  OmvilaBosluk.bosluk8,
                  OmvilaBosluk.bosluk6,
                  OmvilaBosluk.bosluk6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: r.zeminSecili,
                        borderRadius: BorderRadius.circular(OmvilaKose.koseXl),
                      ),
                      child: Icon(ikon, size: 28, color: r.metinMarka),
                    ),
                    const SizedBox(height: OmvilaBosluk.bosluk5),
                    Semantics(
                      header: true,
                      child: Text(
                        'Uygulamayı güncelleyin',
                        textAlign: TextAlign.center,
                        style: OmvilaYazi.baslik2.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: r.metin,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        aciklama,
                        textAlign: TextAlign.center,
                        style: OmvilaYazi.ikincil.copyWith(
                          fontSize: 15,
                          height: 22 / 15,
                          color: r.metinIkincil,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    OmvilaButon(
                      etiket: magazaEtiketi,
                      ikon: guncelleIkonu,
                      boyut: OmvilaButonBoyutu.lg,
                      tamGenislik: true,
                      onPressed: onGuncelle,
                    ),
                    if (ikincilEtiket case final etiket?) ...[
                      const SizedBox(height: 10),
                      OmvilaButon(
                        etiket: etiket,
                        ikon: ikincilIkon,
                        tur: OmvilaButonTuru.ikincil,
                        boyut: OmvilaButonBoyutu.lg,
                        tamGenislik: true,
                        onPressed: onIkincil,
                      ),
                    ],
                    const SizedBox(height: OmvilaBosluk.bosluk4),
                    Text(
                      gereken == null
                          ? 'Yüklü sürüm $yukluSurum'
                          : 'Yüklü sürüm $yukluSurum · Gereken en az $gereken',
                      textAlign: TextAlign.center,
                      style: ikincil.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Yeni sürüm hazır." şeridi: ana ekranın başlığı altında, kapatılınca o
/// sürüm için bir daha görünmez.
class GuncellemeSeridi extends StatelessWidget {
  /// Şerit.
  const new({
    required this.metin,
    required this.onGuncelle,
    required this.onKapat,
    required this.ikon,
    required this.kapatIkonu,
    super.key,
  });

  /// Kalın başlıktan sonraki cümle ("Mağazadan güncelleyebilirsiniz.").
  final String metin;

  /// Mağazayı açar.
  final VoidCallback onGuncelle;

  /// Şeridi kapatır.
  final VoidCallback onKapat;

  /// Baştaki ikon (sparkles).
  final IconData ikon;

  /// Kapat ikonu (x).
  final IconData kapatIkonu;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final style = OmvilaYazi.ikincil.copyWith(color: r.metin);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: r.zeminIkincil,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(ikon, size: 18, color: r.metinMarka),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Yeni sürüm hazır. ',
                        style: style.copyWith(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: metin),
                    ],
                  ),
                  style: style,
                ),
                const SizedBox(height: OmvilaBosluk.bosluk1),
                Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: onGuncelle,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      'Güncelle',
                      style: style.copyWith(
                        color: r.metinMarka,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: r.metinMarka,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(6, -6),
            child: SizedBox(
              width: 32,
              height: 32,
              child: IconButton(
                onPressed: onKapat,
                tooltip: 'Şeridi kapat',
                padding: EdgeInsets.zero,
                iconSize: 18,
                color: r.metinIkincil,
                icon: Icon(kapatIkonu),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
