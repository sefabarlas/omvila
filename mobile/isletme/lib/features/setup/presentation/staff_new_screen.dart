import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/setup/data/staff_form.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Personel ekle (PersonelEkle, PersonelHizmetAyar, PersonelPrim).
class StaffNewScreen extends ConsumerWidget {
  /// Personel ekle.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(staffFormProvider);
    final data = async.value;
    if (data != null) {
      return _StaffForm(data: data);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          children: [
            const CloseTitle('Personel ekle'),
            if (async.hasError)
              LoadError(
                title: 'Form yüklenemedi',
                error: async.error,
                icon: LucideIcons.users,
                onRetry: () => ref.invalidate(staffFormProvider),
              )
            else
              const Loading(),
          ],
        ),
      ),
    );
  }
}

class _StaffForm extends ConsumerStatefulWidget {
  const new({required this.data});

  final StaffFormData data;

  @override
  ConsumerState<_StaffForm> createState() => _StaffFormState();
}

class _StaffFormState extends ConsumerState<_StaffForm> {
  final String _idempotencyKey = newIdempotencyKey();
  late final StaffDraft _draft = StaffDraft(
    calendarColor: omvilaPersonelRenkleri.firstWhere(
      (c) => !widget.data.colorsInUse.contains(c.toUpperCase()),
      orElse: () => omvilaPersonelRenkleri.first,
    ),
  );
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _title = TextEditingController();
  Map<StaffField, String> _errors = const {};
  String? _phoneTaken;
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _title]) {
      c.dispose();
    }

    super.dispose();
  }

  void _update(VoidCallback change) => setState(() {
    change();
    _draft
      ..fullName = _name.text
      ..phone = _phone.text
      ..title = _title.text;
    if (_submitted) {
      _errors = _draft.validate();
    }
  });

  Future<void> _editService(Service service) async {
    final result = await showOmvilaSheet<ServiceOverride>(
      context,
      builder: (_) => StaffServiceSheet(
        service: service,
        personName: _name.text,
        initial: _draft.services[service.id],
      ),
    );
    if (result != null && mounted) {
      _update(() => _draft.services[service.id] = result);
    }
  }

  Future<void> _editCommission() async {
    final result = await showOmvilaSheet<Commission>(
      context,
      builder: (_) => CommissionSheet(
        personName: _name.text,
        initial: (
          service: _draft.serviceCommissionPercent,
          sale: _draft.saleCommissionPercent,
        ),
      ),
    );
    if (result != null && mounted) {
      _update(() {
        _draft
          ..serviceCommissionPercent = result.service
          ..saleCommissionPercent = result.sale;
      });
    }
  }

  Future<void> _submit() async {
    _update(() {
      _submitted = true;
      _phoneTaken = null;
    });
    if (_errors.isNotEmpty) {
      return;
    }

    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!ref.read(channelsProvider).smsEnabled) {
      _draft.sendInvite = false;
    }

    try {
      final staff = await ref
          .read(staffActionsProvider)
          .create(widget.data.branchId, _draft, _idempotencyKey);
      router.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('${staff.fullName} eklendi')),
      );
    } on ApiProblem catch (e) {
      final phone =
          e.errors.containsKey('phone') || e.code == 'phone_already_exists';
      if (mounted && phone) {
        setState(
          () => _phoneTaken = e.code == 'phone_already_exists'
              ? errorMessage(e.code)
              : 'Cep telefonu 10 haneli olmalı: 0538 274 19 05',
        );
        return;
      }

      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final data = widget.data;
    final smsEnabled = ref.watch(channelsProvider).smsEnabled;
    Text hint(String text) =>
        Text(text, style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil));
    final commission = _draft.serviceCommissionPercent;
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
            const CloseTitle('Personel ekle'),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            LabeledField(
              label: 'Ad soyad',
              child: TextField(
                controller: _name,
                maxLength: 120,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => _update(() {}),
                decoration: InputDecoration(
                  counterText: '',
                  errorText: _errors[StaffField.fullName],
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Cep telefonu',
              child: TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                onChanged: (_) => _update(() => _phoneTaken = null),
                decoration: phoneDecoration(
                  context,
                  hintText: '5XX XXX XX XX',
                  errorText: _phoneTaken ?? _errors[StaffField.phone],
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            hint("OMVILA İşletme'ye bu numarayla girer."),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Unvan',
              child: TextField(
                controller: _title,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _update(() {}),
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Rol'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Wrap(
              spacing: OmvilaBosluk.bosluk2,
              children: [
                for (final (role, label) in const [
                  (StaffCreateRoleEnum.staff, 'Personel'),
                  (StaffCreateRoleEnum.branchManager, 'Şube yöneticisi'),
                ])
                  SelectChip(
                    label: label,
                    selected: _draft.role == role,
                    onTap: () => _update(() => _draft.role = role),
                  ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            hint(
              _draft.role == StaffCreateRoleEnum.staff
                  ? 'Personel yalnız kendi randevularını ve primini görür.'
                  : 'Şube yöneticisi şubenin takvimini, müşterilerini ve '
                        'ekibini yönetir.',
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Takvim rengi'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            _colors(context),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Verdiği hizmetler'),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            hint('Süreyi veya fiyatı bu kişiye özel değiştirebilirsiniz.'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            if (data.services.isEmpty)
              hint('Hizmet ekleyince burada seçersiniz.')
            else
              StaffServiceList(
                services: data.services,
                selected: _draft.services,
                onToggle: (s) => _update(
                  () => _draft.services.containsKey(s.id)
                      ? _draft.services.remove(s.id)
                      : _draft.services[s.id] = (
                          durationMinutes: null,
                          surchargeMinor: null,
                        ),
                ),
                onEdit: _editService,
              ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Çalışma'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  PickRow(
                    title: '${data.branchName} çalışma saatleri',
                    subtitle:
                        'Ekledikten sonra kişiye özel değiştirebilirsiniz',
                    value: 'İşletmeyle aynı',
                  ),
                  Divider(height: 1, color: r.cizgi),
                  PickRow(
                    title: 'Hizmet primi',
                    subtitle: 'Tamamlanan randevudan',
                    value: commission == 0
                        ? 'Yok'
                        : formatPercentValue(commission),
                    onTap: _editCommission,
                  ),
                  Divider(height: 1, color: r.cizgi),
                  _switch(
                    'Online randevuya açık',
                    'Rezervasyon sayfasında görünür',
                    value: _draft.isBookableOnline,
                    onChanged: (v) => _draft.isBookableOnline = v,
                  ),
                  if (smsEnabled) ...[
                    Divider(height: 1, color: r.cizgi),
                    _switch(
                      "Davet SMS'i gönder",
                      "OMVILA İşletme'nin indirme bağlantısı gider",
                      value: _draft.sendInvite,
                      onChanged: (v) => _draft.sendInvite = v,
                    ),
                  ],
                ],
              ),
            ),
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
            etiket: 'Personeli ekle',
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _submit,
          ),
        ),
      ),
    );
  }

  Widget _switch(
    String title,
    String subtitle, {
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final r = context.omvilaRenkler;
    return SwitchListTile(
      title: Text(title, style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin)),
      subtitle: Text(
        subtitle,
        style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
      ),
      value: value,
      thumbIcon: switchThumbIcon,
      onChanged: (v) => _update(() => onChanged(v)),
    );
  }

  Widget _colors(BuildContext context) {
    final r = context.omvilaRenkler;
    return Wrap(
      spacing: OmvilaBosluk.bosluk3,
      children: [
        for (final (i, hex) in omvilaPersonelRenkleri.indexed)
          Semantics(
            button: true,
            selected: _draft.calendarColor == hex,
            label: 'Renk ${i + 1}',
            child: InkResponse(
              onTap: () => _update(() => _draft.calendarColor = hex),
              radius: 22,
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _draft.calendarColor == hex
                            ? r.metin
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: staffColor(context, hex),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
