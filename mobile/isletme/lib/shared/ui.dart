import 'package:flutter/gestures.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Alt sayfa (RandevuIslem, KaporaOnay, OdemeAl): tutamak, üst köşeler
/// yuvarlak, klavye açılınca yukarı kayar.
Future<T?> showOmvilaSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final r = context.omvilaRenkler;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Sekme kabuğundaki ekranlarda (Sıra, Müşteriler) yüzen sekme çubuğunun
    // üstünde açılır.
    useRootNavigator: true,
    backgroundColor: r.zeminYukseltilmis,
    barrierColor: r.ustKatman,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(OmvilaKose.koseXl),
      ),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SheetBody(child: builder(context)),
    ),
  );
}

/// Alt sayfa içeriği: tutamak ve kenar boşlukları (golden testinde de
/// doğrudan çizilir).
class SheetBody extends StatelessWidget {
  /// İçerik.
  const new({required this.child, super.key});

  /// İçerik.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        OmvilaBosluk.bosluk5,
        OmvilaBosluk.bosluk3,
        OmvilaBosluk.bosluk5,
        OmvilaBosluk.bosluk6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: r.tutamak,
                borderRadius: BorderRadius.circular(OmvilaKose.koseTam),
              ),
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk4),
          child,
        ],
      ),
    );
  }
}

/// Bölüm başlığı ("Nasıl geldi?", "Ödeme yöntemi").
class SectionLabel extends StatelessWidget {
  /// Başlık.
  const new(this.text, {this.trailing, super.key});

  /// Metin.
  final String text;

  /// Yanındaki ikincil metin ("· Defne için boş").
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final extra = trailing;
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: text,
          style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
          children: [
            if (extra != null)
              TextSpan(
                text: ' · $extra',
                style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
              ),
          ],
        ),
      ),
    );
  }
}

/// Seçim çipi: seçiliyse koyu zemin ve tik.
class SelectChip extends StatelessWidget {
  /// Çip.
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    super.key,
  });

  /// Metin.
  final String label;

  /// Seçili mi.
  final bool selected;

  /// Dokununca (null ise pasif).
  final VoidCallback? onTap;

  /// Seçili değilken ikon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final foreground = selected
        ? r.metinTers
        : (onTap == null ? r.metinDevreDisi : r.metin);
    final shownIcon = selected ? LucideIcons.check : icon;
    final radius = BorderRadius.circular(OmvilaKose.koseTam);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? r.zeminMarka : r.zeminYukseltilmis,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? r.zeminMarka : r.cizgi),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: OmvilaBoyut.kontrolSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OmvilaBosluk.bosluk3,
                vertical: OmvilaBosluk.bosluk2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (shownIcon != null) ...[
                    Icon(shownIcon, size: 16, color: foreground),
                    const SizedBox(width: OmvilaBosluk.bosluk1 + 2),
                  ],
                  // Tasarımdaki çip yazısı (OdemeAl, SiraEkle): dört ödeme
                  // yöntemi 1× yazıda tek satıra sığar.
                  Flexible(
                    child: Text(
                      label,
                      style: OmvilaYazi.etiketKucuk.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Beyaz kart (RandevuDetay bölümleri).
class SurfaceCard extends StatelessWidget {
  /// Kart.
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(OmvilaBosluk.bosluk4),
    this.color,
    this.onTap,
    super.key,
  });

  /// İçerik.
  final Widget child;

  /// İç boşluk.
  final EdgeInsetsGeometry padding;

  /// Zemin (varsayılan yükseltilmiş yüzey).
  final Color? color;

  /// Dokunma (Hizmetler satırı).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final radius = BorderRadius.circular(OmvilaKose.koseLg);
    // Material: içteki ListTile/Switch dalgası kartın zemininde görünür.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: color == null ? context.omvilaGolgeler.golgeSm : null,
      ),
      child: Material(
        color: color ?? r.zeminYukseltilmis,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Etiket ve değer satırı ("Toplam 1.440 ₺"); satırlar arası çizgi.
class LabelValueRows extends StatelessWidget {
  /// Satırlar.
  const new({required this.rows, this.dense = false, super.key});

  /// (etiket, değer, değer stili) üçlüleri.
  final List<LabelValue> rows;

  /// Küçük yazı (KaporaOnay bilgi kutusu): etiket ve değer 14.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    // Kalın satır ("Alınacak") kart başlığı ölçüsünde, ekstra kalın (OdemeAl).
    final strongStyle = OmvilaYazi.baslik3.copyWith(
      color: r.metin,
      fontWeight: FontWeight.w800,
    );
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(height: 1, color: r.cizgi),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rows[i].label,
                  style: rows[i].strong
                      ? strongStyle
                      : (dense ? OmvilaYazi.ikincil : OmvilaYazi.govde)
                            .copyWith(color: r.metinIkincil),
                ),
                if (rows[i].tag case final tag?) ...[
                  const SizedBox(width: OmvilaBosluk.bosluk2),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: r.zeminMarkaYumusak,
                      borderRadius: BorderRadius.circular(OmvilaKose.koseTam),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OmvilaBosluk.bosluk2,
                        vertical: 2,
                      ),
                      child: Text(
                        tag,
                        style: OmvilaYazi.etiketKucuk.copyWith(
                          color: r.metinMarka,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: OmvilaBosluk.bosluk3),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (rows[i].was case final was?)
                          TextSpan(
                            text: '$was ',
                            style: OmvilaYazi.govde.copyWith(
                              color: r.metinIkincil,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        TextSpan(text: rows[i].value),
                      ],
                    ),
                    textAlign: TextAlign.end,
                    style:
                        (rows[i].strong
                                ? strongStyle
                                : dense
                                ? OmvilaYazi.etiketKucuk
                                : OmvilaYazi.govdeGuclu)
                            .copyWith(color: rows[i].valueColor ?? r.metin),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Etiket–değer satırı.
@immutable
class LabelValue {
  /// Satır.
  const new(
    this.label,
    this.value, {
    this.valueColor,
    this.strong = false,
    this.tag,
    this.was,
  });

  /// Sol metin.
  final String label;

  /// Sağ metin.
  final String value;

  /// Değer rengi (kapora düşümü yeşil).
  final Color? valueColor;

  /// Kalın satır ("Alınacak"): `baslik3` ölçüsünde, 800 ağırlık.
  final bool strong;

  /// Etiketin yanında rozet ("Hediye").
  final String? tag;

  /// Değerin önünde üstü çizili eski değer ("190 ₺").
  final String? was;
}

/// Ad baş harfleri ("Selin Öztürk" → "SÖ").
String initialsOf(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  final letters = [
    for (final p in parts.take(2))
      if (p.isNotEmpty) p.characters.first,
  ];
  return toUpperTr(letters.join());
}

/// Baş harf avatarı; ton addan türetilir (`OmvilaAvatar`, web ile aynı).
class InitialsAvatar extends StatelessWidget {
  /// Avatar.
  const new({required this.name, this.size = 40, super.key});

  /// Ad.
  final String name;

  /// Çap.
  final double size;

  @override
  Widget build(BuildContext context) => OmvilaAvatar(ad: name, boyut: size);
}

/// Sunucudan gelen personel takvim rengi ("#0F6E5C"; veri, sabit renk
/// değil). Geçersizse marka rengi.
Color staffColor(BuildContext context, String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return value == null || hex.length != 7
      ? context.omvilaRenkler.marka
      : Color(value | 0xFF000000);
}

/// Hata gösterimi: boş durum ve "Tekrar dene".
class LoadError extends StatelessWidget {
  /// Hata.
  const new({
    required this.title,
    required this.error,
    required this.onRetry,
    this.icon = LucideIcons.calendarDays,
    super.key,
  });

  /// "Takvim yüklenemedi".
  final String title;

  /// Hata nesnesi.
  final Object? error;

  /// "Tekrar dene".
  final VoidCallback onRetry;

  /// İkon.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final e = error;
    return OmvilaBosDurum(
      ikon: icon,
      baslik: title,
      aciklama: errorMessage(e is ApiProblem ? e.code : null),
      eylemEtiketi: 'Tekrar dene',
      onEylem: onRetry,
    );
  }
}

/// Yükleniyor göstergesi.
class Loading extends StatelessWidget {
  /// Gösterge.
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(OmvilaBosluk.bosluk12),
    child: Center(
      child: CircularProgressIndicator(semanticsLabel: 'Yükleniyor'),
    ),
  );
}

/// Hata mesajını alt bilgi olarak gösterir.
void showProblem(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(errorMessage(error is ApiProblem ? error.code : null)),
    ),
  );
}

/// Sayfa kenar boşluğunu yok sayıp ekran genişliğine taşan, sabit
/// yükseklikli içerik (gün şeridi kendi kenar boşluğunu verir).
class FullBleed extends StatelessWidget {
  /// Taşan içerik.
  const new({required this.child, required this.height, super.key});

  /// İçerik.
  final Widget child;

  /// Yükseklik.
  final double height;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: height,
      child: OverflowBox(minWidth: width, maxWidth: width, child: child),
    );
  }
}

/// Alanın üstünde etiket (components/TextField, PhoneField): etiket alanın
/// içinde yüzmez, her zaman görünür.
class LabeledField extends StatelessWidget {
  /// Etiketli alan.
  const new({required this.label, required this.child, super.key});

  /// "Cep telefonu".
  final String label;

  /// Alan.
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: OmvilaYazi.etiketKucuk.copyWith(
          color: context.omvilaRenkler.metin,
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      child,
    ],
  );
}

/// Telefon alanının "+90" öneki ve numaradan ayıran ince dikey çizgi
/// (Giris); alan boşken de görünür (PhoneField).
InputDecoration phoneDecoration(
  BuildContext context, {
  String? hintText,
  String? errorText,
}) => InputDecoration(
  prefixIcon: Padding(
    padding: const EdgeInsets.only(
      left: OmvilaBosluk.bosluk4,
      right: OmvilaBosluk.bosluk2,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '+90',
          style: OmvilaYazi.govdeGuclu.copyWith(
            color: context.omvilaRenkler.metin,
          ),
        ),
        const SizedBox(width: OmvilaBosluk.bosluk2 + 2),
        ExcludeSemantics(
          child: SizedBox(
            height: 20,
            child: VerticalDivider(
              width: 1,
              thickness: 1,
              color: context.omvilaRenkler.cizgi,
            ),
          ),
        ),
      ],
    ),
  ),
  prefixIconConstraints: const BoxConstraints(),
  hintText: hintText,
  errorText: errorText,
  errorMaxLines: 3,
);

/// Anahtarın başparmağı kapalıyken de açıktaki boyda (BildirimAyar;
/// bundle.css `.om-switch-thumb`): Material 3 ikon verilince kapalı
/// başparmağı büyütür, boş ikon görünmez.
const switchThumbIcon = WidgetStatePropertyAll<Icon?>(Icon(null));

/// Kesik çizgili çerçeve (Takvim "Bekleme · müsait" kutusu).
class DashedBorderBox extends StatelessWidget {
  /// Kutu.
  const new({
    required this.child,
    required this.color,
    required this.background,
    this.radius = OmvilaKose.koseXs,
    super.key,
  });

  /// İçerik.
  final Widget child;

  /// Çizgi rengi.
  final Color color;

  /// Zemin.
  final Color background;

  /// Köşe.
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedBorderPainter(
      color: color,
      background: background,
      radius: radius,
    ),
    child: child,
  );
}

class _DashedBorderPainter extends CustomPainter {
  const new({
    required this.color,
    required this.background,
    required this.radius,
  });

  final Color color;
  final Color background;
  final double radius;

  static const _dash = 3.0;
  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      Radius.circular(radius),
    );
    canvas.drawRRect(rect, Paint()..color = background);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), stroke);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color ||
      old.background != background ||
      old.radius != radius;
}

/// Satır içi bağlantı ("Zaten hesabınız var mı? Giriş yapın"); büyük yazıda
/// cümle gibi kırılır.
class LinkLine extends StatefulWidget {
  /// Satır.
  const new({
    required this.lead,
    required this.link,
    required this.onTap,
    super.key,
  });

  /// Bağlantıdan önceki metin.
  final String lead;

  /// Bağlantı metni.
  final String link;

  /// Dokununca.
  final VoidCallback onTap;

  @override
  State<LinkLine> createState() => _LinkLineState();
}

class _LinkLineState extends State<LinkLine> {
  late final _recognizer = TapGestureRecognizer()..onTap = () => widget.onTap();

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk2),
      child: Text.rich(
        TextSpan(
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
          children: [
            TextSpan(text: widget.lead),
            TextSpan(
              text: widget.link,
              recognizer: _recognizer,
              style: TextStyle(
                color: r.metinMarka,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Menü satırı (Profil, Ayarlar): ikon kutusu, başlık, açıklama, chevron.
@immutable
class MenuItem {
  /// Satır.
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  /// İkon.
  final IconData icon;

  /// "İşletme bilgileri".
  final String title;

  /// "Ad, tür, adres".
  final String subtitle;

  /// Dokununca.
  final VoidCallback onTap;
}

/// Beyaz kartta alt alta menü satırları; aralarında ince çizgi.
class MenuGroup extends StatelessWidget {
  /// Grup.
  const new({required this.items, super.key});

  /// Satırlar.
  final List<MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) Divider(height: 1, color: r.cizgi),
            InkWell(
              onTap: item.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: OmvilaBosluk.bosluk4,
                  vertical: OmvilaBosluk.bosluk3,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: r.zeminIkincil,
                        borderRadius: BorderRadius.circular(OmvilaKose.koseSm),
                      ),
                      child: Icon(item.icon, size: 18, color: r.metin),
                    ),
                    const SizedBox(width: OmvilaBosluk.bosluk3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: OmvilaYazi.govdeGuclu.copyWith(
                              color: r.metin,
                            ),
                          ),
                          Text(
                            item.subtitle,
                            style: OmvilaYazi.aciklama.copyWith(
                              color: r.metinIkincil,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(LucideIcons.chevronRight, size: 18, color: r.metin),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kapat butonlu tam ekran başlığı (HizmetSablon, HizmetEkle): sol üstte
/// "Kapat", altında büyük başlık.
class CloseTitle extends StatelessWidget {
  /// Başlık.
  const new(this.title, {super.key});

  /// Başlık metni.
  final String title;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          tooltip: 'Kapat',
          onPressed: () => Navigator.of(context).maybePop(),
          style: IconButton.styleFrom(
            backgroundColor: r.zeminIkincil,
            foregroundColor: r.metin,
          ),
          icon: const Icon(LucideIcons.x, size: 20),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Semantics(
          header: true,
          child: Text(
            title,
            style: OmvilaYazi.baslik1.copyWith(color: r.metin),
          ),
        ),
      ],
    );
  }
}

/// Para alanının "₺" öneki (HizmetSablon, HizmetEkle); alan boşken de görünür.
/// Yüzde alanında [symbol] "%" (PersonelPrim).
InputDecoration moneyDecoration(
  BuildContext context, {
  String symbol = '₺',
  String? hintText,
  String? helperText,
  String? errorText,
}) {
  final r = context.omvilaRenkler;
  return InputDecoration(
    hintText: hintText,
    helperText: helperText,
    helperMaxLines: 2,
    errorText: errorText,
    errorMaxLines: 3,
    prefixIcon: Padding(
      padding: const EdgeInsets.only(
        left: OmvilaBosluk.bosluk3,
        right: OmvilaBosluk.bosluk2,
      ),
      child: Text(
        symbol,
        style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
      ),
    ),
    prefixIconConstraints: const BoxConstraints(),
  );
}
