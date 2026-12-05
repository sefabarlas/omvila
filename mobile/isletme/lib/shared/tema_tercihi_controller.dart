import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Tema tercihi (Ayarlar › Tema). Yalnız bu cihazda saklanır; kayıt yoksa
/// Sistem. Okunana kadar uygulama sistem temasıyla açılır.
final temaTercihiProvider =
    AsyncNotifierProvider<TemaTercihiController, OmvilaTemaTercihi>(
      TemaTercihiController.new,
    );

/// Tema tercihini okur ve yazar.
class TemaTercihiController extends AsyncNotifier<OmvilaTemaTercihi> {
  static const _key = 'tema';

  @override
  Future<OmvilaTemaTercihi> build() async => OmvilaTemaTercihi.fromKod(
    await ref.read(keyValueStoreProvider).read(_key),
  );

  /// Seçimi hemen uygular, sonra cihaza yazar.
  Future<void> sec(OmvilaTemaTercihi tercih) async {
    state = AsyncData(tercih);
    await ref.read(keyValueStoreProvider).write(_key, tercih.kod);
  }
}
