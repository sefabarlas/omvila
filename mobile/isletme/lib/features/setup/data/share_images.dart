import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/setup/data/rules_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';
import 'package:qr/qr.dart';
import 'package:share_plus/share_plus.dart';

/// Paylaşım görselleri (salon panelindeki `qr-card.ts` ve `story-image.ts`
/// ile aynı düzen): QR masa kartı (design/ekranlar/bildirim-dagitim/QrKart.png)
/// ve Hikâye görseli (Hikaye.png). Renkler semantik tokenlardan, temadan
/// bağımsız açık tema değerleriyle okunur. QR ve kutudaki adres yalnız
/// sunucunun verdiği tam adresi taşır; adres kodda yazılmaz.

/// QR kartı başlığı.
const qrCardTitle = 'Sıradaki randevunuzu şimdi alın';

/// QR kartı alt satırı.
const qrCardHint = 'Kameranızı koda tutun · uygulama gerekmez';

/// Hikâye başlığı.
const storyTitle = 'Online randevu açıldı';

/// Bağlantı çıkartmasının yeri.
const storyStickerHint = 'Bağlantı çıkartmasını buraya koyun';

/// Hikâye alt satırı.
const storyFooter = 'Randevular OMVILA ile';

/// QR kartının birim boyutu (yazdırmada keskin kalsın diye [qrCardScale] katı).
const qrCardSize = Size(420, 595);

/// QR kartı ölçeği.
const qrCardScale = 4.0;

/// Hikâye görselinin boyutu (piksel).
const storySize = Size(1080, 1920);

/// "https://omvila.com/kuafor-defne" → "kuafor-defne"
String bookingSlug(String url) =>
    displayUrl(url).split('/').where((p) => p.isNotEmpty).lastOrNull ??
    'rezervasyon';

/// "kuafor-defne-qr-kart.png"
String qrCardFileName(String url) => '${bookingSlug(url)}-qr-kart.png';

/// "kuafor-defne-hikaye.png"
String storyFileName(String url) => '${bookingSlug(url)}-hikaye.png';

/// QR modülleri (hata düzeltme M: masa kartı kirlenebilir; sessiz bölgeyi
/// kartın beyaz kutusu sağlar).
List<List<bool>> qrModules(String url) {
  final image = QrImage(
    QrCode.fromData(data: url, errorCorrectLevel: QrErrorCorrectLevel.M),
  );
  final n = image.moduleCount;
  return [
    for (var y = 0; y < n; y++)
      [for (var x = 0; x < n; x++) image.isDark(y, x)],
  ];
}

/// Metni [maxWidth]e sığacak satırlara böler (kelime bazında).
List<String> wrapText(
  double Function(String) measure,
  String text,
  double maxWidth,
) {
  final lines = <String>[];
  var line = '';
  for (final word in text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
    final candidate = line.isEmpty ? word : '$line $word';
    if (line.isNotEmpty && measure(candidate) > maxWidth) {
      lines.add(line);
      line = word;
    } else {
      line = candidate;
    }
  }

  if (line.isNotEmpty) {
    lines.add(line);
  }

  return lines;
}

/// Sığmayan metni sonuna "…" koyarak kısaltır.
String fitText(double Function(String) measure, String text, double maxWidth) {
  if (measure(text) <= maxWidth) {
    return text;
  }

  var end = text.length;
  while (end > 1 &&
      measure('${text.substring(0, end).trimRight()}…') > maxWidth) {
    end -= 1;
  }

  return '${text.substring(0, end).trimRight()}…';
}

enum _Baseline { alphabetic, middle }

/// Tuvale yazı çizen küçük yardımcı (tuval `textBaseline` ve `textAlign`
/// davranışıyla).
class _Pen {
  new(this.canvas);

  final Canvas canvas;

  TextPainter _painter(
    String text,
    double size,
    FontWeight weight,
    Color color,
    double letterSpacing,
  ) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: OmvilaYazi.aile,
        fontFamilyFallback: OmvilaYazi.yedekAileler,
        package: OmvilaYazi.paket,
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  double Function(String) measurer(
    double size,
    FontWeight weight, {
    double letterSpacing = 0,
  }) =>
      (text) => _painter(
        text,
        size,
        weight,
        OmvilaRenkler.acik.metin,
        letterSpacing,
      ).width;

  void text(
    String text,
    double x,
    double y, {
    required double size,
    required FontWeight weight,
    required Color color,
    bool center = false,
    _Baseline baseline = _Baseline.alphabetic,
    double letterSpacing = 0,
  }) {
    final p = _painter(text, size, weight, color, letterSpacing);
    final dx = center ? x - p.width / 2 : x;
    final dy = baseline == _Baseline.middle
        ? y - p.height / 2
        : y - p.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    p
      ..paint(canvas, Offset(dx, dy))
      ..dispose();
  }
}

RRect _rrect(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

/// QR kartını tuvale çizer; tuval [qrCardSize] birimine göre ölçeklenmiş
/// olmalıdır.
void drawQrCard(Canvas canvas, {required String url, required String brand}) {
  const r = OmvilaRenkler.acik;
  final pen = _Pen(canvas);
  final w = qrCardSize.width;
  canvas.drawRect(Offset.zero & qrCardSize, Paint()..color = r.zemin);

  // Kapak: alt köşeleri yuvarlak petrol alan ve sağ üstte eğik mercan şekil.
  final cover = RRect.fromRectAndCorners(
    Rect.fromLTWH(0, 0, w, 250),
    bottomLeft: const Radius.circular(36),
    bottomRight: const Radius.circular(36),
  );
  canvas
    ..save()
    ..drawRRect(cover, Paint()..color = r.kapakPetrol)
    ..clipRRect(cover)
    ..translate(372, 112)
    ..rotate(14 * math.pi / 180)
    ..drawRRect(_rrect(-62, -78, 150, 156, 40), Paint()..color = r.kapakMercan)
    ..restore()
    // Marka rozeti ve adı.
    ..drawRRect(_rrect(32, 36, 40, 40, 10), Paint()..color = r.blokKum);
  pen
    ..text(
      initials(brand),
      52,
      57,
      size: 15,
      weight: FontWeight.w800,
      color: r.blokKumMetin,
      center: true,
      baseline: _Baseline.middle,
    )
    ..text(
      fitText(pen.measurer(16, FontWeight.w700), brand, 300),
      84,
      57,
      size: 16,
      weight: FontWeight.w700,
      color: r.metinTers,
      baseline: _Baseline.middle,
    );
  final title = wrapText(pen.measurer(28, FontWeight.w800), qrCardTitle, 300);
  for (final (i, line) in title.indexed) {
    pen.text(
      line,
      32,
      140 + i * 34.0,
      size: 28,
      weight: FontWeight.w800,
      color: r.metinTers,
    );
  }

  // QR kutusu.
  canvas.drawRRect(
    _rrect(80, 282, 260, 258, 24),
    Paint()..color = r.zeminYukseltilmis,
  );
  final modules = qrModules(url);
  const qrSide = 176.0;
  final cell = qrSide / modules.length;
  final qrX = (w - qrSide) / 2;
  const qrY = 300.0;
  // Modüller tek yol: ayrı karelerin arasında kenar yumuşatma çizgisi kalmaz.
  final path = Path();
  for (final (y, row) in modules.indexed) {
    for (final (x, dark) in row.indexed) {
      if (dark) {
        path.addRect(Rect.fromLTWH(qrX + x * cell, qrY + y * cell, cell, cell));
      }
    }
  }

  canvas.drawPath(path, Paint()..color = r.kapakPetrol);

  // Adres: kutuya sığmazsa yazı küçülür.
  final address = displayUrl(url);
  var size = 16.0;
  while (size > 10 && pen.measurer(size, FontWeight.w700)(address) > 236) {
    size -= 1;
  }

  pen
    ..text(
      fitText(pen.measurer(size, FontWeight.w700), address, 236),
      w / 2,
      526,
      size: size,
      weight: FontWeight.w700,
      color: r.metin,
      center: true,
    )
    ..text(
      qrCardHint,
      w / 2,
      557,
      size: 12,
      weight: FontWeight.w500,
      color: r.metinIkincil,
      center: true,
    );
}

/// Hikâye görselini tuvale çizer ([storySize]). [branch] yalnız tek şubeli
/// markada verilir (bağlantı marka düzeyindedir); [emblem] OMVILA amblemidir
/// (200 birimlik kutu).
void drawStoryImage(
  Canvas canvas, {
  required String url,
  required String brand,
  String? branch,
  ui.Picture? emblem,
}) {
  const r = OmvilaRenkler.acik;
  final pen = _Pen(canvas);
  final hasBranch = branch != null && branch.isNotEmpty;
  canvas
    ..drawRect(Offset.zero & storySize, Paint()..color = r.blokKum)
    // Sağ üstte eğik mercan, sağ altta eğik petrol şekil; kenardan taşar.
    ..save()
    ..translate(1010, 110)
    ..rotate(-13 * math.pi / 180)
    ..drawRRect(
      _rrect(-210, -260, 440, 460, 90),
      Paint()..color = r.kapakMercan,
    )
    ..restore()
    ..save()
    ..translate(1000, 1380)
    ..rotate(15 * math.pi / 180)
    ..drawRRect(
      _rrect(-360, -400, 760, 800, 190),
      Paint()..color = r.kapakPetrol,
    )
    ..restore()
    // Marka rozeti ve adı.
    ..drawRRect(_rrect(96, 220, 110, 110, 28), Paint()..color = r.kapakPetrol);
  pen
    ..text(
      initials(brand),
      151,
      277,
      size: 40,
      weight: FontWeight.w800,
      color: r.metinTers,
      center: true,
      baseline: _Baseline.middle,
    )
    ..text(
      fitText(pen.measurer(44, FontWeight.w700), brand, 540),
      230,
      hasBranch ? 272 : 290,
      size: 44,
      weight: FontWeight.w700,
      color: r.blokKumMetin,
    );
  if (hasBranch) {
    pen.text(
      fitText(pen.measurer(32, FontWeight.w400), branch, 540),
      230,
      315,
      size: 32,
      weight: FontWeight.w400,
      color: r.metinIkincil,
    );
  }

  // Başlık.
  final title = wrapText(
    pen.measurer(132, FontWeight.w800, letterSpacing: -5),
    storyTitle,
    640,
  );
  for (final (i, line) in title.indexed) {
    pen.text(
      line,
      96,
      565 + i * 130.0,
      size: 132,
      weight: FontWeight.w800,
      color: r.blokKumMetin,
      letterSpacing: -5,
    );
  }

  // Bağlantı çıkartmasının yeri: gölgeli beyaz kutu.
  final box = _rrect(96, 1422, 888, 138, 69);
  final shadow = OmvilaGolgeler.acik.golgeLg.first.color;
  canvas
    ..drawRRect(
      box.shift(const Offset(0, 24)),
      Paint()
        ..color = shadow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    )
    ..drawRRect(box, Paint()..color = r.zeminYukseltilmis);
  pen.text(
    storyStickerHint,
    145,
    1484,
    size: 30,
    weight: FontWeight.w500,
    color: r.metinIkincil,
  );
  final address = displayUrl(url);
  var size = 44.0;
  while (size > 28 && pen.measurer(size, FontWeight.w800)(address) > 790) {
    size -= 1;
  }

  pen.text(
    fitText(pen.measurer(size, FontWeight.w800), address, 790),
    145,
    1526,
    size: size,
    weight: FontWeight.w800,
    color: r.blokKumMetin,
  );

  // Alt satır: OMVILA amblemi.
  if (emblem != null) {
    canvas
      ..save()
      ..translate(94, 1722)
      ..scale(50 / 200)
      ..drawPicture(emblem)
      ..restore();
  }

  pen.text(
    storyFooter,
    160,
    1758,
    size: 30,
    weight: FontWeight.w700,
    color: r.blokKumMetin,
  );
}

Future<Uint8List> _png(
  Size size,
  double scale,
  void Function(Canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  draw(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (size.width * scale).round(),
    (size.height * scale).round(),
  );
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// QR kartı PNG'si (420 × 595 × [qrCardScale]).
Future<Uint8List> renderQrCard(String url, String brand) =>
    _png(qrCardSize, qrCardScale, (c) => drawQrCard(c, url: url, brand: brand));

/// Hikâye görseli PNG'si (1080 × 1920).
Future<Uint8List> renderStoryImage(
  String url,
  String brand, {
  String? branch,
}) async {
  final emblem = await vg.loadPicture(
    const SvgAssetLoader('assets/omvila-amblem.svg'),
    null,
  );
  try {
    return await _png(
      storySize,
      1,
      (c) => drawStoryImage(
        c,
        url: url,
        brand: brand,
        branch: branch,
        emblem: emblem.picture,
      ),
    );
  } finally {
    emblem.picture.dispose();
  }
}

/// Görseli sistem paylaşımıyla gönderir (testte sahte).
typedef ShareImage = Future<void> Function(Uint8List png, String fileName);

/// Görsel paylaşımı.
final shareImageProvider = Provider<ShareImage>(
  (ref) => (png, fileName) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png', name: fileName)],
        fileNameOverrides: [fileName],
      ),
    );
  },
);
