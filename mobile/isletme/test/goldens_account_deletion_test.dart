import 'package:flutter_riverpod/misc.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/profile/data/account_deletion_repository.dart';
import 'package:omvila_isletme/features/profile/presentation/account_deletion_screens.dart';
import 'package:omvila_ui/omvila_ui.dart';

import 'helpers/fixtures.dart';
import 'helpers/screen_golden.dart';

// Kural: R1 (T-179) — HesapSil, HesapSilKod, HesapSilindi, IsletmeKapat,
// IsletmeKapatTalep açık/koyu ve 1.3× yazı ölçeğinde golden
// (design/ekranlar/isletme-uygulamasi/ ile karşılaştırma).
void main() {
  final clock = FixedClock.parse('2026-11-25T09:10:00Z');

  List<Override> base({
    Map<String, Object?> sessionJson = ownerSessionJson,
    BrandClosureRequest? pending,
  }) => [
    clockProvider.overrideWithValue(clock),
    authControllerProvider.overrideWith(() => FixedAuth(session(sessionJson))),
    brandClosureRequestProvider.overrideWith((ref) => pending),
    brandClosureTermsProvider.overrideWith(
      (ref) => BrandClosureTerms(archiveAfterDays: 30),
    ),
  ];

  final challenge = OtpChallengeResponse.fromJson(otpChallengeJson);

  screenGoldenTest(
    'Hesabı sil (personel)',
    fileName: 'hesap_sil',
    overrides: base(sessionJson: staffSessionJson),
    builder: (_) => const AccountDeletionScreen(),
  );

  screenGoldenTest(
    'Hesabı sil kodu',
    fileName: 'hesap_sil_kod',
    overrides: base(sessionJson: staffSessionJson),
    builder: (_) => AccountDeletionCodeScreen(
      step: DeletionCodeStep(challenge: challenge, owner: false),
    ),
  );

  screenGoldenTest(
    'Hesabınız silindi',
    fileName: 'hesap_silindi',
    builder: (_) => const AccountDeletedScreen(brandName: 'Kuaför Defne'),
  );

  screenGoldenTest(
    'İşletmeyi kapatma talebi',
    fileName: 'isletme_kapat',
    overrides: base(),
    builder: (_) => const AccountDeletionScreen(),
  );

  screenGoldenTest(
    'Kapatma talebi alındı',
    fileName: 'isletme_kapat_talep',
    overrides: base(
      pending: BrandClosureRequest.fromJson(const {
        'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb101',
        'status': 'Pending',
        'requestedUtc': '2026-11-25T08:20:00Z',
        'notifyEmail': 'info@kuafordefne.com',
        'archiveAfterDays': 30,
      }),
    ),
    builder: (_) => const AccountDeletionScreen(),
  );
}
