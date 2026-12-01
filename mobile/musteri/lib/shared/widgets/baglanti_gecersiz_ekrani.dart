import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:omvila_musteri/shared/widgets/durum_desenleri.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Tanımsız adres, bulunamayan salon bağlantısı veya randevu bağlantısı.
class BaglantiGecersizEkrani extends StatelessWidget {
  /// Ekran.
  const BaglantiGecersizEkrani({this.tur = BaglantiTuru.salon, super.key});

  /// Bağlantının türü.
  final BaglantiTuru tur;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.omvilaRenkler.zemin,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          child: BaglantiGecersizKarti(
            tur: tur,
            onHome: () => context.go('/'),
          ),
        ),
      ),
    ),
  );
}
