import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/owner/data/owner_settings_repository.dart';
import 'package:omvila_isletme/features/owner/presentation/owner_scaffold.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Personele ek yetkiler (PersonelYetkileri; settings.roles, S-07, T-162):
/// marka düzeyinde, bütün personele; rol izin tablosu panelde (S-31).
class StaffPermissionsScreen extends StatelessWidget {
  /// Ekran.
  const new({super.key});

  @override
  Widget build(BuildContext context) => OwnerLoader<StaffPermissionSettings>(
    title: 'Personele ek yetkiler',
    provider: staffPermissionSettingsProvider,
    errorTitle: 'Yetkiler yüklenemedi',
    icon: LucideIcons.shieldCheck,
    form: (s) => _Form(key: ValueKey(s.version), settings: s),
  );
}

class _Form extends ConsumerStatefulWidget {
  const new({required this.settings, super.key});

  final StaffPermissionSettings settings;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late bool _cancel = widget.settings.staffCanCancelOwnAppointments;
  late bool _deposit = widget.settings.staffCanMarkDeposit;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await runOwnerSave(
      context,
      () => ref
          .read(ownerSettingsActionsProvider)
          .savePermissions(
            widget.settings.version,
            cancelOwn: _cancel,
            markDeposit: _deposit,
          ),
      onStale: () => ref.invalidate(staffPermissionSettingsProvider),
    );
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => OwnerForm(
    title: 'Personele ek yetkiler',
    context_: 'Bütün personel için',
    saving: _saving,
    onSave: _save,
    children: [
      RowsCard(
        rows: [
          SwitchRow(
            title: 'Personel kendi randevusunu iptal edebilir',
            subtitle:
                'Kapalıyken iptali şube yöneticisi veya işletme sahibi '
                'yapar. Gelmiş randevu yine yalnızca yöneticiler tarafından '
                'iptal edilir.',
            value: _cancel,
            onChanged: (v) => setState(() => _cancel = v),
          ),
          SwitchRow(
            title: 'Personel kapora işaretleyebilir',
            subtitle:
                'Kendi randevusunda havaleyi görünce "Kapora geldi" '
                'diyebilir. Kaporasız onay ve iade yöneticilerde kalır.',
            value: _deposit,
            onChanged: (v) => setState(() => _deposit = v),
          ),
        ],
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      const OwnerNote(
        'Yalnızca kendi randevularında kullanılır. Rol izinlerinin '
        'tamamını salon panelindeki Roller ve yetkiler sayfasında '
        'görürsünüz.',
        icon: LucideIcons.shieldCheck,
      ),
    ],
  );
}
