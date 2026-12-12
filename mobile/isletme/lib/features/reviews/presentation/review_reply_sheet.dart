import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/reviews/data/review_repository.dart';
import 'package:omvila_isletme/features/reviews/presentation/review_widgets.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Yanıt uzunluğu (sözleşme: ReviewReplyRequest.text 2–1000).
const _replyMin = 2;
const _replyMax = 1000;

/// "Yanıtla" (DegerlendirmeYanit, Dilim 10): değerlendirme özeti ve yanıt.
/// Müşteriye bildirim gitmez; yanıt yorumun altında görünür. Kaydedilirse
/// true döner.
class ReviewReplySheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.review, super.key});

  /// Değerlendirme.
  final ReviewView review;

  @override
  ConsumerState<ReviewReplySheet> createState() => _ReviewReplySheetState();
}

class _ReviewReplySheetState extends ConsumerState<ReviewReplySheet> {
  final _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await replyReview(
        ref.read(apiProvider),
        widget.review.id,
        _text.text.trim(),
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Yanıtınız yayımlandı.')),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      setState(() => _error = errorMessage(e.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final ready = _text.text.trim().length >= _replyMin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Yanıtla',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        SurfaceCard(
          color: r.zeminIkincil,
          child: ReviewSummary(
            review: widget.review,
            meta: reviewMeta(widget.review),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        LabeledField(
          label: 'Yanıtınız',
          child: TextField(
            controller: _text,
            autofocus: true,
            minLines: 1,
            maxLines: 5,
            maxLength: _replyMax,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Yanıtınızı yazın',
              helperText: 'Müşteri ve rezervasyon sayfasını açanlar görür',
              helperMaxLines: 2,
              errorText: _error,
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Yanıtı gönder',
          ikon: LucideIcons.send,
          boyut: OmvilaButonBoyutu.lg,
          tamGenislik: true,
          yukleniyor: _busy,
          yukleniyorEtiketi: 'Gönderiliyor…',
          onPressed: ready && !_busy ? _send : null,
        ),
      ],
    );
  }
}
