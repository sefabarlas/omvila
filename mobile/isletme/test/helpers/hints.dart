import 'package:flutter_riverpod/misc.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/hints/data/hints_controller.dart';

/// Hiçbir ilk giriş ipucu görülmemiş (…Ipucu goldenleri; T-184).
final Override noHintsSeen = seenHintsProvider.overrideWith(_NoHintsSeen.new);

class _NoHintsSeen extends SeenHintsController {
  @override
  Set<HintKey> build() => {};
}
