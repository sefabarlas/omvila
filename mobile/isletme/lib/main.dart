import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_isletme/app/app.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/push/data/firebase_push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // FCM; Firebase yapılandırması yoksa jetonsuz sahte push (T-134 (6)).
  final push = await createPushService();
  runApp(
    // Hatalar ekranda "Tekrar dene" ile gösterilir; otomatik tekrar yok.
    ProviderScope(
      retry: noRetry,
      overrides: [pushServiceProvider.overrideWithValue(push)],
      child: const IsletmeApp(),
    ),
  );
}

/// Riverpod'un otomatik yeniden denemesini kapatır.
Duration? noRetry(int retryCount, Object error) => null;
