import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';

// Kural: hizmet adları her yerde olduğu gibi ve "ve" ile birleşir
// (tasarım eşitleme RandevuDetay 3, MusteriKarti 5; karar 1 Ara 2026).
void main() {
  test('hizmet adları: tek, iki, üç ve üstü', () {
    expect(joinServiceNames(['Saç kesimi']), 'Saç kesimi');
    expect(joinServiceNames(['Boya', 'Fön']), 'Boya ve Fön');
    expect(
      joinServiceNames(['Boya', 'Fön', 'Keratin']),
      'Boya, Fön ve Keratin',
    );
    expect(joinServiceNames(const []), '');
  });
}
