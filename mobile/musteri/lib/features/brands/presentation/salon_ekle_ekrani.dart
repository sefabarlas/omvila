import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_musteri/app/router.dart';
import 'package:omvila_musteri/features/appointments/presentation/home_provider.dart';
import 'package:omvila_musteri/features/booking/presentation/salon_secimi_ekrani.dart';
import 'package:omvila_musteri/features/brands/data/brands_repository.dart';
import 'package:omvila_musteri/shared/widgets/baglanti_gecersiz_ekrani.dart';
import 'package:omvila_musteri/shared/widgets/durum_desenleri.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Salon bağlantısıyla eklenen salon (derin bağlantı `/{brandSlug}`).
// Aile türü riverpod'un dışa açık API'sinde yok.
// ignore: specify_nonobvious_property_types
final _saveBrandProvider = FutureProvider.autoDispose.family<MeBrand, String>(
  (ref, slug) =>
      ref.read(brandsRepositoryProvider).save(slug, BrandSource.link),
);

/// Derin bağlantı `omvila.com.tr/{brandSlug}`: salonu ekler ve randevu
/// akışını hizmet adımından açar; geri tuşu Randevularım'a döner. Online
/// randevu kapalıysa veya şube seçilmezse yalnız ekler. Bilinmeyen bağlantıda
/// "Bu bağlantı geçersiz".
class SalonEkleEkrani extends ConsumerWidget {
  /// Ekran.
  const new({required this.brandSlug, super.key});

  /// Bağlantı adı.
  final String brandSlug;

  Future<void> _ac(BuildContext context, WidgetRef ref, MeBrand brand) async {
    final started = await taslakBaslat(context, ref, brand);
    if (!context.mounted) {
      return;
    }

    final router = GoRouter.of(context);
    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${brand.name} İşletmelerim listesine eklendi.'),
        ),
      );
    }

    router.go(Routes.randevularim);
    if (started) {
      unawaited(router.push<void>(Routes.yrHizmet));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(_saveBrandProvider(brandSlug), (_, next) {
      if (next case AsyncData(:final value)) {
        ref.invalidate(homeProvider);
        unawaited(_ac(context, ref, value));
      }
    });
    final state = ref.watch(_saveBrandProvider(brandSlug));
    return switch (state) {
      AsyncError(:final error)
          when error is ApiProblem && error.code == ErrorCode.notFound.value =>
        const BaglantiGecersizEkrani(),
      AsyncError(:final error) => Scaffold(
        backgroundColor: context.omvilaRenkler.zemin,
        body: HataDurumu(
          error: error,
          onRetry: () => ref.invalidate(_saveBrandProvider(brandSlug)),
        ),
      ),
      // Eklendi: akış açılırken (veya şube sorulurken) gösterge dönmez.
      AsyncData() => Scaffold(backgroundColor: context.omvilaRenkler.zemin),
      _ => Scaffold(
        backgroundColor: context.omvilaRenkler.zemin,
        body: const YukleniyorDurumu(),
      ),
    };
  }
}
