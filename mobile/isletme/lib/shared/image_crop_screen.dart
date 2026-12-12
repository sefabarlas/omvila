import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kırpma sayfasını açar; "Kaydet" ile kırpılmış görsel, "Vazgeç" veya geri
/// ile `null` döner.
Future<PickedImage?> showImageCropScreen(
  BuildContext context, {
  required ui.Image image,
  required CropTarget target,
  required String fileName,
}) => Navigator.of(context).push<PickedImage>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (context) =>
        ImageCropScreen(image: image, target: target, fileName: fileName),
  ),
);

/// Seçim ve kırpmanın sonucu: vazgeçildiyse ikisi de `null`; istemci
/// denetimine takıldıysa `problem` (`invalid_format`, `too_large`).
typedef CroppedPick = ({PickedImage? image, String? problem});

/// Galeriden seçer, biçimi denetler, çözer ve kırpma sayfasını açar; kırpılan
/// sonuç istemci denetiminden (imza, 2 MB) geçer.
Future<CroppedPick> pickAndCropImage(
  BuildContext context,
  WidgetRef ref,
  CropTarget target,
) async {
  const none = (image: null, problem: null);
  final picked = await ref.read(imagePickerProvider)();
  if (picked == null || !context.mounted) {
    return none;
  }

  if (imageKindOf(picked.bytes) == null) {
    return (image: null, problem: 'invalid_format');
  }

  final ui.Image decoded;
  try {
    decoded = await ref.read(imageCropperProvider).decode(picked.bytes);
  } on Object {
    return (image: null, problem: 'invalid_format');
  }

  if (!context.mounted) {
    decoded.dispose();
    return none;
  }

  final cropped = await showImageCropScreen(
    context,
    image: decoded,
    target: target,
    fileName: picked.name,
  );
  if (cropped == null) {
    return none;
  }

  return (image: cropped, problem: localImageProblem(cropped));
}

/// Fotoğrafı / logoyu kırpın (isletme-uygulamasi/FotografKirp, LogoKirp,
/// GaleriKirp): fotoğraf ve logoda kare, galeride 4:3 çerçeve; sürükleyerek
/// konumlama, iki parmakla yakınlaştırma. Fotoğraf çerçeveyi doldurur ve
/// yuvarlak önizlenir; logo uzaklaştırılabilir, boş alan saydam (dama deseni);
/// galeri fotoğrafı çerçeveyi doldurur.
class ImageCropScreen extends ConsumerStatefulWidget {
  /// Kırpma sayfası.
  const new({
    required this.image,
    required this.target,
    required this.fileName,
    super.key,
  });

  /// Çözülmüş kaynak; sayfa kapanınca (geçiş bitince) bırakılır.
  final ui.Image image;

  /// Fotoğraf veya logo.
  final CropTarget target;

  /// Seçilen dosyanın adı (uzantı içerikten yeniden yazılır).
  final String fileName;

  @override
  ConsumerState<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends ConsumerState<ImageCropScreen> {
  /// Çerçeve eni (mantıksal piksel); düzen değişince konum orantılanır.
  double? _side;
  double _scale = 1;
  Offset _offset = Offset.zero;
  double _startScale = 1;
  Offset _startImagePoint = Offset.zero;
  String? _error;
  bool _saving = false;

  static const _stageInset = 36.0;

  @override
  void dispose() {
    widget.image.dispose();
    super.dispose();
  }

  CropTarget get _target => widget.target;

  bool get _isLogo => _target == CropTarget.logo;

  String get _subject => _isLogo ? 'Logo' : 'Fotoğraf';

  Size get _source =>
      Size(widget.image.width.toDouble(), widget.image.height.toDouble());

  void _layout(double side) {
    final previous = _side;
    if (previous == side) {
      return;
    }

    if (previous == null) {
      _scale = cropMinScale(_source, side, _target);
      _offset = centeredCropOffset(_source, _scale, side, _target);
    } else {
      final ratio = side / previous;
      _scale *= ratio;
      _offset *= ratio;
    }

    _side = side;
  }

  void _apply(double scale, Offset offset) {
    final side = _side!;
    final s = scale.clamp(
      cropMinScale(_source, side, _target),
      cropMaxScale(_source, side, _target),
    );
    setState(() {
      _scale = s;
      _offset = clampCropOffset(offset, _source, s, side, _target);
      _error = null;
    });
  }

  /// Çerçevenin ortasına göre yakınlaştırma (ekran okuyucu eylemleri).
  void _zoomBy(double factor) {
    final center = Offset(_side! / 2, _side! / _target.aspect / 2);
    final point = (center - _offset) / _scale;
    final s = _scale * factor;
    _apply(s, center - point * s);
  }

  Future<void> _save() async {
    final plan = planCrop(
      source: _source,
      side: _side!,
      scale: _scale,
      offset: _offset,
      target: _target,
    );
    if (plan.tooSmall) {
      setState(() => _error = imageUploadMessage(_subject, 'too_small'));
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    final navigator = Navigator.of(context);
    try {
      final bytes = await ref
          .read(imageCropperProvider)
          .render(widget.image, plan, _target);
      final name = widget.fileName;
      final base = name.contains('.')
          ? name.substring(0, name.lastIndexOf('.'))
          : name;
      navigator.pop(
        PickedImage(
          bytes: bytes,
          name: '${base.isEmpty ? 'image' : base}.${_isLogo ? 'png' : 'jpg'}',
        ),
      );
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = unknownErrorMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final error = _error;
    return Scaffold(
      backgroundColor: r.zemin,
      appBar: AppBar(
        backgroundColor: r.zemin,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: true,
        leadingWidth: 96,
        leading: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: OmvilaBosluk.bosluk1),
            child: TextButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
              child: const Text('Vazgeç'),
            ),
          ),
        ),
        title: Text(
          _isLogo ? 'Logoyu kırpın' : 'Fotoğrafı kırpın',
          style: OmvilaYazi.ustBarBasligi.copyWith(color: r.metin),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final aspect = _target.aspect;
          final side = math
              .max(
                160,
                math.min(
                  constraints.maxWidth - 2 * OmvilaBosluk.bosluk4,
                  (constraints.maxHeight - 2 * _stageInset - 120) * aspect,
                ),
              )
              .toDouble();
          _layout(side);
          final frame = Rect.fromLTWH(
            (constraints.maxWidth - side) / 2,
            _stageInset,
            side,
            side / aspect,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                label: 'Kırpma alanı',
                hint: 'Sürükleyerek konumlayın, iki parmakla yakınlaştırın.',
                onIncrease: _saving ? null : () => _zoomBy(1.25),
                onDecrease: _saving ? null : () => _zoomBy(1 / 1.25),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: (d) {
                    _startScale = _scale;
                    _startImagePoint =
                        (d.localFocalPoint - frame.topLeft - _offset) / _scale;
                  },
                  onScaleUpdate: (d) {
                    if (_saving) {
                      return;
                    }

                    final s = _startScale * d.scale;
                    _apply(
                      s,
                      d.localFocalPoint - frame.topLeft - _startImagePoint * s,
                    );
                  },
                  child: SizedBox(
                    height: frame.height + 2 * _stageInset,
                    child: ClipRect(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _CropStagePainter(
                          image: widget.image,
                          frame: frame,
                          imageRect: Rect.fromLTWH(
                            frame.left + _offset.dx,
                            frame.top + _offset.dy,
                            _source.width * _scale,
                            _source.height * _scale,
                          ),
                          round: _target == CropTarget.photo,
                          checker: _isLogo,
                          stage: r.zeminIkincil,
                          checkerLight: r.zeminYukseltilmis,
                          checkerDark: r.zeminIkincil,
                          scrim: r.ustKatman,
                          border: r.metinTers,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk6,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk6,
                  0,
                ),
                child: Text(
                  switch (_target) {
                    CropTarget.photo =>
                      'Sürükleyerek konumlayın, iki parmakla yakınlaştırın. '
                          'Fotoğrafınız yuvarlak görünür.',
                    CropTarget.logo =>
                      'Sürükleyerek konumlayın, iki parmakla yakınlaştırın. '
                          'Geniş logo sığsın diye uzaklaştırabilirsiniz; boş '
                          'kalan alan saydam olur.',
                    CropTarget.gallery =>
                      'Sürükleyerek konumlayın, iki parmakla yakınlaştırın. '
                          'Rezervasyon sayfasında bu oranla görünür.',
                  },
                  textAlign: TextAlign.center,
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OmvilaBosluk.bosluk6,
                    OmvilaBosluk.bosluk2,
                    OmvilaBosluk.bosluk6,
                    0,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: OmvilaYazi.ikincil.copyWith(color: r.hata),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4,
          ),
          child: OmvilaButon(
            etiket: 'Kaydet',
            tamGenislik: true,
            boyut: OmvilaButonBoyutu.lg,
            yukleniyor: _saving,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }
}

class _CropStagePainter extends CustomPainter {
  new({
    required this.image,
    required this.frame,
    required this.imageRect,
    required this.round,
    required this.checker,
    required this.stage,
    required this.checkerLight,
    required this.checkerDark,
    required this.scrim,
    required this.border,
  });

  final ui.Image image;
  final Rect frame;
  final Rect imageRect;
  final bool round;
  final bool checker;
  final Color stage;
  final Color checkerLight;
  final Color checkerDark;
  final Color scrim;
  final Color border;

  static const _cell = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..color = stage);
    if (checker) {
      // Saydam alan: dama deseni yalnız çerçevede.
      canvas
        ..save()
        ..clipRect(frame)
        ..drawRect(frame, Paint()..color = checkerLight);
      final dark = Paint()..color = checkerDark;
      for (var y = 0; y * _cell < frame.height; y++) {
        for (var x = 0; x * _cell < frame.width; x++) {
          if ((x + y).isOdd) {
            canvas.drawRect(
              Rect.fromLTWH(
                frame.left + x * _cell,
                frame.top + y * _cell,
                _cell,
                _cell,
              ),
              dark,
            );
          }
        }
      }

      canvas.restore();
    }

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      imageRect,
      Paint()..filterQuality = FilterQuality.medium,
    );
    final hole = Path();
    if (round) {
      hole.addOval(frame);
    } else {
      hole.addRect(frame);
    }

    canvas
      ..drawPath(
        Path.combine(PathOperation.difference, Path()..addRect(all), hole),
        Paint()..color = scrim,
      )
      ..drawPath(
        hole,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_CropStagePainter old) =>
      old.image != image ||
      old.frame != frame ||
      old.imageRect != imageRect ||
      old.round != round ||
      old.checker != checker ||
      old.stage != stage ||
      old.scrim != scrim ||
      old.border != border ||
      old.checkerLight != checkerLight ||
      old.checkerDark != checkerDark;
}
