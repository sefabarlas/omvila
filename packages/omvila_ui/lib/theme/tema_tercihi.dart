import 'package:flutter/material.dart';

/// Kullanıcının tema seçimi (müşteri Profil › Tema, işletme Ayarlar › Tema).
/// Tercih yalnız cihazda saklanır; kayıt yoksa [sistem].
enum OmvilaTemaTercihi {
  /// Her zaman açık tema.
  acik('acik', 'Açık', ThemeMode.light),

  /// Her zaman koyu tema.
  koyu('koyu', 'Koyu', ThemeMode.dark),

  /// Telefonun açık/koyu ayarını izler.
  sistem('sistem', 'Sistem', ThemeMode.system);

  const OmvilaTemaTercihi(this.kod, this.etiket, this.themeMode);

  /// Cihaz deposundaki değer.
  final String kod;

  /// Seçicideki etiket.
  final String etiket;

  /// `MaterialApp.themeMode` karşılığı.
  final ThemeMode themeMode;

  /// Depodaki değerden; bilinmeyen veya boş değer [sistem].
  static OmvilaTemaTercihi fromKod(String? kod) => values.firstWhere(
    (t) => t.kod == kod,
    orElse: () => OmvilaTemaTercihi.sistem,
  );

  /// Seçicinin altındaki açıklama.
  static const aciklama = 'Sistem, telefonunuzun açık veya koyu ayarını izler.';
}
