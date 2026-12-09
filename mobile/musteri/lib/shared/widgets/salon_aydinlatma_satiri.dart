import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Verileriniz Kuaför Defne tarafından işlenir; ayrıntılar aydınlatma
/// metninde." (YROnay, BeklemeKatil). Randevu verisinin veri sorumlusu
/// salondur; bağlantı salonun aydınlatma metnini rezervasyon sayfasında açar
/// (rezervasyon-sayfasi/Aydinlatma.png). `BOOKING_URL` yoksa bağlantısız.
class SalonAydinlatmaSatiri extends ConsumerStatefulWidget {
  /// Satır.
  const new({
    required this.brandSlug,
    required this.brandName,
    this.textAlign = TextAlign.start,
    super.key,
  });

  /// Salonun bağlantı adı.
  final String brandSlug;

  /// "Kuaför Defne".
  final String brandName;

  /// Hizalama.
  final TextAlign textAlign;

  @override
  ConsumerState<SalonAydinlatmaSatiri> createState() =>
      _SalonAydinlatmaSatiriState();
}

class _SalonAydinlatmaSatiriState extends ConsumerState<SalonAydinlatmaSatiri> {
  late final TapGestureRecognizer _tap = TapGestureRecognizer()..onTap = _open;

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  void _open() {
    final uri = ref
        .read(configProvider)
        .salonPrivacyNoticeUri(widget.brandSlug);
    if (uri != null) {
      unawaited(ref.read(externalActionsProvider).openUrl(uri));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final linked =
        ref.watch(configProvider).salonPrivacyNoticeUri(widget.brandSlug) !=
        null;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text:
                'Verileriniz ${widget.brandName} tarafından işlenir; '
                'ayrıntılar ',
          ),
          TextSpan(
            text: 'aydınlatma metninde',
            recognizer: linked ? _tap : null,
            style: linked
                ? TextStyle(
                    color: r.metinMarka,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  )
                : null,
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: widget.textAlign,
      style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
    );
  }
}
