import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Sahip ekranının yükleniyor ve hata hâli; veri gelince [form] çizilir.
class OwnerLoader<T> extends ConsumerWidget {
  /// Yükleyici.
  const new({
    required this.title,
    required this.provider,
    required this.errorTitle,
    required this.icon,
    required this.form,
    super.key,
  });

  /// Ekran başlığı.
  final String title;

  /// Veri.
  final ProviderListenable<AsyncValue<T>> provider;

  /// "Ayarlar yüklenemedi".
  final String errorTitle;

  /// Hata ikonu.
  final IconData icon;

  /// Form.
  final Widget Function(T value) form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);
    final value = async.value;
    if (value != null) {
      return form(value);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          children: [
            ScreenTitle(title: title, showBack: true),
            if (async.hasError)
              LoadError(
                title: errorTitle,
                error: async.error,
                icon: icon,
                onRetry: () => ref.invalidate(provider as ProviderOrFamily),
              )
            else
              const Loading(),
          ],
        ),
      ),
    );
  }
}

/// Başlık, bağlam satırı, içerik ve altta "Değişiklikleri kaydet".
class OwnerForm extends StatelessWidget {
  /// Form.
  const new({
    required this.title,
    required this.context_,
    required this.children,
    required this.saving,
    required this.onSave,
    super.key,
  });

  /// Başlık.
  final String title;

  /// "Bütün personel için".
  final String context_;

  /// İçerik.
  final List<Widget> children;

  /// Kaydediliyor mu.
  final bool saving;

  /// Kaydet.
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            ScreenTitle(title: title, showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              context_,
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            ...children,
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4,
          ),
          child: OmvilaButon(
            etiket: 'Değişiklikleri kaydet',
            ikon: LucideIcons.check,
            tamGenislik: true,
            yukleniyor: saving,
            onPressed: saving ? null : onSave,
          ),
        ),
      ),
    );
  }
}

/// Kaydı çalıştırır: başarıda geri döner ve bildirir; 412'de [onStale]
/// (güncel kaydı yeniden okur); diğer hatada sözlük metni.
Future<void> runOwnerSave(
  BuildContext context,
  Future<Object?> Function() save, {
  required VoidCallback onStale,
}) async {
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await save();
    router.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Değişiklikler kaydedildi')),
    );
  } on ApiProblem catch (e) {
    if (e.status == 412) {
      onStale();
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          e.status == 412 ? staleRecordMessage : errorMessage(e.code),
        ),
      ),
    );
  }
}

/// Bilgi notu (ikon + metin, ikincil zemin).
class OwnerNote extends StatelessWidget {
  /// Not.
  const new(this.text, {this.icon = LucideIcons.info, super.key});

  /// Metin.
  final String text;

  /// İkon.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: r.zeminIkincil,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Icon(icon, size: 20, color: r.metinIkincil),
            Expanded(
              child: Text(
                text,
                style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
