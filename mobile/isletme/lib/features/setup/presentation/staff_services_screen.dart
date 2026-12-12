import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/staff_form.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_detail_screen.dart'
    show showStaffError;
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kişinin mevcut hizmetleri ve özel ayarları.
Map<String, ServiceOverride> overridesOf(StaffDetail staff) => {
  for (final a in staff.services)
    a.serviceId: (
      durationMinutes: a.durationOverrideMinutes,
      surchargeMinor: a.surcharge?.amountMinor,
    ),
};

/// Verdiği hizmetler (PersonelHizmetler): seçim ve satırdan kişiye özel süre
/// ve ek ücret (PersonelHizmetAyar).
class StaffServicesScreen extends ConsumerStatefulWidget {
  /// Hizmetler.
  const new({required this.staffId, super.key});

  /// Personel.
  final String staffId;

  @override
  ConsumerState<StaffServicesScreen> createState() => _StaffServicesState();
}

class _StaffServicesState extends ConsumerState<StaffServicesScreen> {
  Map<String, ServiceOverride>? _selected;
  bool _saving = false;

  Future<void> _edit(StaffDetailData data, Service service) async {
    final result = await showOmvilaSheet<ServiceOverride>(
      context,
      builder: (_) => StaffServiceSheet(
        service: service,
        personName: data.staff.fullName,
        initial: _selected![service.id],
      ),
    );
    if (result != null && mounted) {
      setState(() => _selected![service.id] = result);
    }
  }

  Future<void> _save(StaffDetailData data) async {
    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(staffActionsProvider).setServices(data.staff, _selected!);
      router.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Hizmetler kaydedildi')),
      );
    } on ApiProblem catch (e) {
      showStaffError(ref, messenger, e);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final async = ref.watch(staffDetailProvider(widget.staffId));
    final data = async.value;
    if (data != null && _selected == null) {
      _selected = overridesOf(data.staff);
    }

    final selected = _selected;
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
            const CloseTitle('Verdiği hizmetler'),
            if (data != null && selected != null) ...[
              const SizedBox(height: OmvilaBosluk.bosluk1),
              Text(
                '${data.staff.fullName} · Süreyi veya fiyatı bu kişiye özel '
                'değiştirmek için satıra dokunun.',
                style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (data.services.isEmpty)
                const OmvilaBosDurum(
                  ikon: LucideIcons.tag,
                  baslik: 'Henüz hizmet yok',
                  aciklama: 'Hizmet ekleyince burada seçersiniz.',
                )
              else
                StaffServiceList(
                  services: data.services,
                  selected: selected,
                  showChevron: true,
                  onToggle: (s) => setState(
                    () => selected.containsKey(s.id)
                        ? selected.remove(s.id)
                        : selected[s.id] = (
                            durationMinutes: null,
                            surchargeMinor: null,
                          ),
                  ),
                  onEdit: (s) => _edit(data, s),
                ),
            ] else if (async.hasError)
              LoadError(
                title: 'Hizmetler yüklenemedi',
                error: async.error,
                icon: LucideIcons.tag,
                onRetry: () =>
                    ref.invalidate(staffDetailProvider(widget.staffId)),
              )
            else
              const Loading(),
          ],
        ),
      ),
      bottomNavigationBar: data == null || selected == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: OmvilaBosluk.bosluk2,
                  children: [
                    Text(
                      '${selected.length} hizmet seçili',
                      style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                    ),
                    OmvilaButon(
                      etiket: 'Kaydet',
                      tamGenislik: true,
                      yukleniyor: _saving,
                      onPressed: _saving ? null : () => _save(data),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
