import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_musteri/app/app.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_musteri/features/auth/presentation/acilis_girisi.dart';
import 'package:omvila_musteri/features/notifications/data/firebase_push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // FCM; Firebase yapılandırması yoksa jetonsuz sahte push (T-134 (6)).
  final push = await createPushService();
  // Açılış amblemi ilk karede çizilsin: sistem açılış ekranındaki amblem
  // Flutter açılışına boşluksuz geçer (omvila_ui AcilisGirisi).
  final amblem = await acilisAmbleminiYukle();
  // Riverpod'un kendiliğinden yeniden denemesi kapalı: hata ekranında
  // "Tekrar dene" kullanıcıdadır.
  runApp(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        pushServiceProvider.overrideWithValue(push),
        acilisAmblemiProvider.overrideWithValue(amblem),
      ],
      child: const OmvilaMusteriApp(),
    ),
  );
}
