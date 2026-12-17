import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Büyük başlık metni. Tek sözcüklük uzun başlık ("Değerlendirmeler") harf
/// ortasından kırılmaz, sığacak kadar küçülür. Çok sözcüklü başlık en çok
/// [_minScale]'e kadar küçülür; daha uzunsa (uzun ürün veya müşteri adı)
/// tam boyutta alt satıra sarar.
class _TitleText extends StatelessWidget {
  const new(this.title, {required this.style});

  final String title;
  final TextStyle style;

  static const _minScale = 0.8;
  static const _maxLines = 3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final singleWord = !title.trim().contains(RegExp(r'\s'));
      if (!singleWord) {
        final painter = TextPainter(
          text: TextSpan(text: title, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        if (width * _minScale > constraints.maxWidth) {
          return Text(
            title,
            maxLines: _maxLines,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
        }
      }

      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(title, maxLines: 1, style: style),
      );
    },
  );
}

/// Sekme ve alt ekran başlığı: geri oku (yığında önceki sayfa varsa), üst
/// satır ("Randevusuz gelenler", "Kadıköy"), büyük başlık ve sağda eylem.
class ScreenTitle extends StatelessWidget {
  /// Başlık.
  const new({
    required this.title,
    this.eyebrow,
    this.trailing,
    this.showBack = false,
    super.key,
  });

  /// Büyük başlık.
  final String title;

  /// Üst satır.
  final String? eyebrow;

  /// Sağdaki eylem.
  final Widget? trailing;

  /// Geri oku (yığında önceki sayfa varsa çizilir).
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final top = eyebrow;
    final action = trailing;
    final canPop = showBack && (GoRouter.maybeOf(context)?.canPop() ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (canPop)
          Padding(
            padding: const EdgeInsets.only(bottom: OmvilaBosluk.bosluk2),
            child: IconButton(
              onPressed: () => context.pop(),
              tooltip: 'Geri',
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              icon: Icon(LucideIcons.arrowLeft, color: r.metin),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (top != null)
                    Text(
                      top,
                      style: OmvilaYazi.ikincil.copyWith(
                        color: r.metinIkincil,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Semantics(
                    header: true,
                    child: _TitleText(
                      title,
                      style: OmvilaYazi.buyukBaslik.copyWith(color: r.metin),
                    ),
                  ),
                ],
              ),
            ),
            // Başlığın son harfi yuvarlak düğmeye değmez (UrunDetay).
            if (action != null) ...[
              const SizedBox(width: OmvilaBosluk.bosluk3),
              action,
            ],
          ],
        ),
      ],
    );
  }
}

/// Etiket rozeti tonu.
enum TagTone {
  /// "Düzenli".
  marka,

  /// "Yeni".
  vurgu,

  /// "2 kez gelmedi".
  hata,

  /// "Kapora %30" (Hizmetler).
  uyari,

  /// "Online açık" (Personel).
  basari,

  /// "Teklif gönderildi" (Bekleme).
  bilgi,

  /// Diğer.
  notr,
}

/// Sunucunun sistem etiketinin tonu (salon paneliyle aynı kural, T-46 (4)).
TagTone tagToneOf(String tag) {
  if (tag == 'Düzenli') {
    return TagTone.marka;
  }

  if (tag == 'Yeni' || tag == 'Yeni müşteri') {
    return TagTone.vurgu;
  }

  return RegExp('gelmedi', caseSensitive: false).hasMatch(tag)
      ? TagTone.hata
      : TagTone.notr;
}

/// Küçük hap rozet ("Düzenli", "Yeni").
class TagPill extends StatelessWidget {
  /// Rozet.
  const new(this.label, {this.tone, super.key});

  /// Metin.
  final String label;

  /// Ton (verilmezse etiketten).
  final TagTone? tone;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final (background, foreground) = switch (tone ?? tagToneOf(label)) {
      TagTone.marka => (r.zeminMarkaYumusak, r.metinMarka),
      TagTone.vurgu => (r.zeminVurguYumusak, r.metinVurgu),
      TagTone.hata => (r.hataZemin, r.hata),
      TagTone.uyari => (r.uyariZemin, r.uyari),
      TagTone.basari => (r.basariZemin, r.basari),
      TagTone.bilgi => (r.bilgiZemin, r.bilgi),
      TagTone.notr => (r.zeminIkincil, r.metinIkincil),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk2 + 2,
        vertical: OmvilaBosluk.bosluk1,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(OmvilaKose.koseTam),
      ),
      child: Text(
        label,
        style: OmvilaYazi.etiketKucuk.copyWith(color: foreground),
      ),
    );
  }
}

/// Sayaç kutusu ("ZİYARET 12", "RANDEVU 94").
class StatTile extends StatelessWidget {
  /// Sayaç.
  const new({required this.label, required this.value, this.tone, super.key});

  /// Üst etiket (büyük harfle yazılır).
  final String label;

  /// Değer.
  final String value;

  /// Zemin tonu: null beyaz kart.
  final BentoTonu? tone;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final (background, foreground) = switch (tone) {
      BentoTonu.marka => (r.blokMarka, r.metinTers),
      BentoTonu.vurgu => (r.blokVurgu, r.blokVurguMetin),
      BentoTonu.kum => (r.blokKum, r.blokKumMetin),
      BentoTonu.yuzey || null => (r.zeminYukseltilmis, r.metin),
    };
    return Semantics(
      container: true,
      label: '$label $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk3 + 2),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          boxShadow: tone == null ? context.omvilaGolgeler.golgeSm : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              toUpperTr(label),
              style: OmvilaYazi.aciklama.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            // Uzun tutar ("14.860 ₺") kutuya sığacak kadar küçülür.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: OmvilaYazi.baslik1.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bölüm başlığı ve sağda metin bağlantısı ("Geçmiş · Tümü").
class SectionHeader extends StatelessWidget {
  /// Başlık.
  const new(this.title, {this.action, this.onAction, super.key});

  /// Başlık.
  final String title;

  /// Bağlantı metni.
  final String? action;

  /// Bağlantı.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final label = action;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: OmvilaYazi.baslik3.copyWith(
                color: r.metin,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (label != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              label,
              style: OmvilaYazi.etiket.copyWith(color: r.metinMarka),
            ),
          ),
      ],
    );
  }
}

/// Yerel gün etiketi: "Bugün", "Dün", "Yarın", aynı yıl "21 Eki".
String relativeDay(String localDate, String today) {
  if (localDate == today) {
    return 'Bugün';
  }

  if (localDate == addDays(today, -1)) {
    return 'Dün';
  }

  if (localDate == addDays(today, 1)) {
    return 'Yarın';
  }

  return localDate.substring(0, 4) == today.substring(0, 4)
      // "21 Kas Cum" → "21 Kas".
      ? formatDate(localDate, DateStyle.short).split(' ').take(2).join(' ')
      : formatDate(localDate, DateStyle.numeric);
}

/// Cümle içindeki gün: göreli gün küçük harf ("İlk ziyareti bugün 12:00"),
/// tarih olduğu gibi (web salon-panel `inlineDayLabel`).
String inlineDay(String localDate, String today) {
  final label = relativeDay(localDate, today);
  return RegExp(r'^\d').hasMatch(label) ? label : label.toLowerCase();
}
