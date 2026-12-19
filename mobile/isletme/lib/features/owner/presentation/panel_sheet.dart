import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Webde kalan işler (S-31): seyrek yapılır, büyük ekran ister.
const panelOnlyTasks = <(IconData, String)>[
  (LucideIcons.users, 'Müşteri birleştirme'),
  (LucideIcons.list, 'CSV içe ve dışa aktarma'),
  (LucideIcons.lock, 'KVKK silme talebi ve veri dışa aktarma'),
  (LucideIcons.calendar, _googleCalendarTask),
  (LucideIcons.shieldCheck, 'Rol izinleri ve kullanıcı daveti'),
  (LucideIcons.store, 'Şube ekleme'),
];

/// Gösterilecek satırlar: takvim sağlayıcısı kapalıyken (canlıda açılışta;
/// `ManageSession.googleCalendarEnabled` false, T-181) Google Takvim satırı
/// yok. Alan yoksa (eski sunucu) açık kabul edilir.
List<(IconData, String)> panelTasks({required bool googleCalendarEnabled}) => [
  for (final task in panelOnlyTasks)
    if (googleCalendarEnabled || task.$2 != _googleCalendarTask) task,
];

const _googleCalendarTask = 'Google Takvim bağlantısı';

/// "Salon panelinden yapılır" alt sayfasını açar (Menü › Salon paneli).
Future<void> showPanelSheet(BuildContext context) =>
    showOmvilaSheet<void>(context, builder: (_) => const PanelSheet());

/// Salon panelinden yapılır (PanelGerekli): webde kalan işler, adres
/// (kopyalanır) ve "Paneli aç".
class PanelSheet extends ConsumerWidget {
  /// Alt sayfa.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final host = Uri.parse(panelUrl).host;
    final tasks = panelTasks(
      googleCalendarEnabled:
          ref.watch(authControllerProvider).value?.googleCalendarEnabled !=
          false,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Salon panelinden yapılır',
          style: OmvilaYazi.baslik2.copyWith(color: r.metin),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Text(
          'Bu işlemler seyrek yapılır ve büyük ekran ister. Bilgisayardan '
          'veya telefonun tarayıcısından aynı hesapla girin.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        DecoratedBox(
          decoration: BoxDecoration(
            color: r.zeminIkincil,
            borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          ),
          child: Column(
            children: [
              for (final (i, (icon, label)) in tasks.indexed) ...[
                if (i > 0) Divider(height: 1, color: r.cizgi),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OmvilaBosluk.bosluk4,
                    vertical: OmvilaBosluk.bosluk3,
                  ),
                  child: Row(
                    spacing: OmvilaBosluk.bosluk3,
                    children: [
                      Icon(icon, size: 20, color: r.metinIkincil),
                      Expanded(
                        child: Text(
                          label,
                          style: OmvilaYazi.govde.copyWith(color: r.metin),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: r.cizgi),
            borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: OmvilaBosluk.bosluk4),
            child: Row(
              spacing: OmvilaBosluk.bosluk3,
              children: [
                Icon(LucideIcons.globe, size: 20, color: r.metinIkincil),
                Expanded(
                  child: Text(
                    host,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                ),
                IconButton(
                  tooltip: 'Adresi kopyala',
                  icon: Icon(LucideIcons.copy, size: 20, color: r.metin),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      const ClipboardData(text: panelUrl),
                    );
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Adres kopyalandı')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Paneli aç',
          ikon: LucideIcons.arrowRight,
          tamGenislik: true,
          onPressed: () =>
              ref.read(externalLauncherProvider).open(Uri.parse(panelUrl)),
        ),
      ],
    );
  }
}
