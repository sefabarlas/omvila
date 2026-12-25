import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/suspension/presentation/brand_suspended_screen.dart';

import 'helpers/fixtures.dart';
import 'helpers/screen_golden.dart';

// Kural: dilim-13 KK11 — HesapAskida, HesapAskidaPersonel açık/koyu ve 1.3×
// (design/ekranlar/isletme-uygulamasi/ ile karşılaştırma).
void main() {
  void golden(String name, String file, Map<String, Object?> json) =>
      screenGoldenTest(
        name,
        fileName: file,
        overrides: [
          authControllerProvider.overrideWith(() => FixedAuth(session(json))),
        ],
        builder: (_) => const BrandSuspendedScreen(),
      );

  golden('Hesabınız askıda (sahip)', 'hesap_askida', {
    ...ownerSessionJson,
    'suspension': {
      'suspendedUtc': '2026-11-20T11:10:00Z',
      'messageToBrand':
          'Kaporası alınan randevuların verilmediğine dair şikâyetler aldık. '
          'Görüşmek için bize yazın.',
    },
  });

  golden('İşletme hesabı askıda (personel)', 'hesap_askida_personel', {
    ...staffSessionJson,
    'suspension': {'suspendedUtc': '2026-11-20T11:10:00Z'},
  });
}
