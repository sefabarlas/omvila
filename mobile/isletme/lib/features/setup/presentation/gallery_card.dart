import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/gallery_repository.dart';
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_crop_screen.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Fotoğraf alt sayfasında seçilen işlem.
enum PhotoAction {
  /// Bir sola.
  left,

  /// Bir sağa.
  right,

  /// Galeriden çıkar.
  remove,
}

/// Galeri kartı (RezervasyonSayfasi › Galeri): fotoğraflar, "Fotoğraf
/// ekle", basılı tutup sürükleyerek sıralama; fotoğrafa dokununca
/// RezervasyonGaleriFoto alt sayfası. Her değişiklik hemen kaydedilir.
class GalleryCard extends ConsumerStatefulWidget {
  /// Kart.
  const new({super.key});

  @override
  ConsumerState<GalleryCard> createState() => _GalleryCardState();
}

class _GalleryCardState extends ConsumerState<GalleryCard> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiProblem catch (e) {
      if (e.status == 412) {
        ref.invalidate(galleryBrandProvider);
      }

      if (mounted) {
        setState(
          () => _error = e.errors['photo']?.firstOrNull == 'limit_reached'
              ? 'En fazla $galleryMaxPhotos fotoğraf eklenebilir.'
              : imageProblemMessage('Fotoğraf', 'photo', e),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _add() async {
    final picked = await pickAndCropImage(context, ref, CropTarget.gallery);
    final problem = picked.problem;
    final image = picked.image;
    if (!mounted) {
      return;
    }

    if (problem != null) {
      setState(() => _error = imageUploadMessage('Fotoğraf', problem));
      return;
    }

    if (image == null) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await ref.read(galleryActionsProvider).add(image);
      messenger.showSnackBar(const SnackBar(content: Text('Fotoğraf eklendi')));
    });
  }

  Future<void> _move(Brand brand, int from, int to) => _run(() async {
    final ids = [for (final p in brand.gallery ?? <GalleryPhoto>[]) p.id];
    await ref
        .read(galleryActionsProvider)
        .reorder(brand, movePhoto(ids, from, to));
  });

  Future<void> _open(Brand brand, int index) async {
    final photos = brand.gallery ?? <GalleryPhoto>[];
    final action = await showOmvilaSheet<PhotoAction>(
      context,
      builder: (_) => PhotoSheet(
        url: photos[index].url,
        index: index,
        count: photos.length,
      ),
    );
    if (action == null || !mounted) {
      return;
    }

    switch (action) {
      case PhotoAction.left:
        await _move(brand, index, index - 1);
      case PhotoAction.right:
        await _move(brand, index, index + 1);
      case PhotoAction.remove:
        final messenger = ScaffoldMessenger.of(context);
        await _run(() async {
          await ref
              .read(galleryActionsProvider)
              .remove(brand, photos[index].id);
          messenger.showSnackBar(
            const SnackBar(content: Text('Fotoğraf kaldırıldı')),
          );
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final async = ref.watch(galleryBrandProvider);
    final brand = async.value;
    final error = _error;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          if (brand != null)
            _grid(brand)
          else if (async.hasError)
            LoadError(
              title: 'Galeri yüklenemedi',
              error: async.error,
              icon: LucideIcons.image,
              onRetry: () => ref.invalidate(galleryBrandProvider),
            )
          else
            const Loading(),
          Text(
            'İşletme kartında görünür. Basılı tutup sürükleyerek sıralayın. '
            'Dokununca taşı veya kaldır. En çok $galleryMaxPhotos fotoğraf.',
            style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
          ),
          if (error != null)
            Text(error, style: OmvilaYazi.aciklama.copyWith(color: r.hata)),
        ],
      ),
    );
  }

  Widget _grid(Brand brand) {
    final photos = brand.gallery ?? <GalleryPhoto>[];
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = OmvilaBosluk.bosluk2;
        final side = (constraints.maxWidth - 2 * gap) / 3;
        Widget tile(int i) {
          final photo = _PhotoTile(url: photos[i].url, side: side);
          return Semantics(
            button: true,
            label: 'İşletme fotoğrafı ${i + 1} / ${photos.length}',
            customSemanticsActions: {
              if (i > 0)
                const CustomSemanticsAction(label: 'Sola taşı'): () =>
                    _move(brand, i, i - 1),
              if (i < photos.length - 1)
                const CustomSemanticsAction(label: 'Sağa taşı'): () =>
                    _move(brand, i, i + 1),
            },
            excludeSemantics: true,
            child: DragTarget<int>(
              onWillAcceptWithDetails: (d) => d.data != i && !_busy,
              onAcceptWithDetails: (d) => _move(brand, d.data, i),
              builder: (context, candidates, _) => LongPressDraggable<int>(
                data: i,
                maxSimultaneousDrags: _busy ? 0 : 1,
                feedback: Material(
                  type: MaterialType.transparency,
                  child: Opacity(opacity: 0.9, child: photo),
                ),
                childWhenDragging: Opacity(opacity: 0.3, child: photo),
                child: GestureDetector(
                  onTap: _busy ? null : () => _open(brand, i),
                  child: AnimatedScale(
                    scale: candidates.isEmpty ? 1 : 0.94,
                    duration: OmvilaHareket.sureHizli,
                    child: photo,
                  ),
                ),
              ),
            ),
          );
        }

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < photos.length; i++) tile(i),
            if (photos.length < galleryMaxPhotos)
              _AddTile(side: side, busy: _busy, onTap: _add),
          ],
        );
      },
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const new({required this.url, required this.side});

  final String url;
  final double side;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return ClipRRect(
      borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
      child: SizedBox.square(
        dimension: side,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => ColoredBox(color: r.zeminIkincil),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const new({required this.side, required this.busy, required this.onTap});

  final double side;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Semantics(
      button: true,
      label: 'Fotoğraf ekle',
      excludeSemantics: true,
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
        child: CustomPaint(
          painter: _DashedBorder(color: r.cizgiGuclu),
          child: SizedBox.square(
            dimension: side,
            child: Center(
              child: busy
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(LucideIcons.camera, size: 24, color: r.metinMarka),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kesikli köşeli çerçeve ("Fotoğraf ekle").
class _DashedBorder extends CustomPainter {
  const new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(OmvilaKose.koseMd),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// Fotoğraf alt sayfası (RezervasyonGaleriFoto): önizleme, Sola taşı,
/// Sağa taşı, Fotoğrafı kaldır.
class PhotoSheet extends StatelessWidget {
  /// Alt sayfa.
  const new({
    required this.url,
    required this.index,
    required this.count,
    super.key,
  });

  /// Fotoğraf adresi.
  final String url;

  /// Sırası (0'dan).
  final int index;

  /// Fotoğraf sayısı.
  final int count;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    Widget row(String label, IconData icon, PhotoAction? action, Color color) =>
        ListTile(
          enabled: action != null,
          leading: Icon(icon, color: action == null ? r.metinDevreDisi : color),
          title: Text(
            label,
            style: OmvilaYazi.govdeGuclu.copyWith(
              color: action == null ? r.metinDevreDisi : color,
            ),
          ),
          onTap: () => Navigator.of(context).pop(action),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(
          'Fotoğraf ${index + 1} / $count',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ColoredBox(color: r.zeminIkincil),
            ),
          ),
        ),
        Text(
          'Rezervasyon sayfasında 4:3 kırpılarak görünür.',
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              row(
                'Sola taşı',
                LucideIcons.arrowLeft,
                index > 0 ? PhotoAction.left : null,
                r.metin,
              ),
              Divider(height: 1, color: r.cizgi),
              row(
                'Sağa taşı',
                LucideIcons.arrowRight,
                index < count - 1 ? PhotoAction.right : null,
                r.metin,
              ),
              Divider(height: 1, color: r.cizgi),
              row(
                'Fotoğrafı kaldır',
                LucideIcons.trash2,
                PhotoAction.remove,
                r.hata,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
