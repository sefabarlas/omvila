import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_repository.dart';
import 'package:omvila_isletme/features/branches/presentation/branch_new_screen.dart';
import 'package:omvila_isletme/features/branches/presentation/branch_picker_sheet.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import 'features/branches/branch_selection_test.dart' show twoBranchSessionJson;
import 'helpers/fixtures.dart';
import 'helpers/screen_fixtures.dart';
import 'helpers/screen_golden.dart';

// Kural: #492 — SubeSec, SubeEkle, SubeEkleSinir açık/koyu ve 1.3× yazı
// ölçeğinde golden (design/ekranlar/isletme-uygulamasi/ ile karşılaştırma).
void main() {
  final clock = FixedClock.parse('2026-11-25T09:10:00Z');

  List<Override> base() => [
    clockProvider.overrideWithValue(clock),
    authControllerProvider.overrideWith(
      () => FixedAuth(session(twoBranchSessionJson)),
    ),
    branchListProvider.overrideWith(
      (ref) => [
        Branch.fromJson(branchJson()),
        Branch.fromJson({
          ...branchJson(name: 'Nişantaşı'),
          'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a02',
          'addressLine': 'Teşvikiye Cad. 18',
          'district': 'Şişli',
        }),
      ],
    ),
  ];

  screenGoldenTest(
    'Şube seç',
    fileName: 'sube_sec',
    overrides: base(),
    builder: (context) {
      final r = context.omvilaRenkler;
      return ColoredBox(
        color: r.ustKatman,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: r.zeminYukseltilmis,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(OmvilaKose.koseXl),
              ),
            ),
            child: const SheetBody(child: BranchPickerSheet()),
          ),
        ),
      );
    },
  );

  screenGoldenTest(
    'Şube ekle',
    fileName: 'sube_ekle',
    overrides: base(),
    builder: (_) => const BranchNewScreen(),
  );

  screenGoldenTest(
    'Şube ekle: plan sınırı',
    fileName: 'sube_ekle_sinir',
    overrides: base(),
    builder: (_) => const BranchNewScreen(limitReached: true),
  );
}
