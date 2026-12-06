import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_isletme/app/app.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/presentation/splash_intro.dart';
import 'package:omvila_isletme/features/push/data/firebase_push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // FCM; Firebase yapılandırması yoksa jetonsuz sahte push (T-134 (6)).
  final push = await createPushService();
  // Açılış amblemi ilk karede çizilsin: sistem açılış ekranındaki amblem
  // Flutter açılışına boşluksuz geçer (omvila_ui AcilisGirisi).
  final splashMark = await loadSplashMark();
  runApp(
    // Hatalar ekranda "Tekrar dene" ile gösterilir; otomatik tekrar yok.
    ProviderScope(
      retry: noRetry,
      overrides: [
        pushServiceProvider.overrideWithValue(push),
        splashMarkProvider.overrideWithValue(splashMark),
      ],
      child: const IsletmeApp(),
    ),
  );
}

/// Riverpod'un otomatik yeniden denemesini kapatır.
Duration? noRetry(int retryCount, Object error) => null;
