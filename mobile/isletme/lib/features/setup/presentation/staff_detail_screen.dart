import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/setup/data/staff_form.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/setup/data/time_off.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_info_sheet.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart';
import 'package:omvila_isletme/features/setup/presentation/time_off_sheet.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Personel detayı (PersonelDetay, PersonelBilgi, PersonelPrim, PersonelRol,
/// PersonelUnvan, PersonelPasif): haftalık sayılar, saat özeti, yaklaşan
/// izinler, verdiği hizmetler, kişi bilgileri, prim, rol, unvan, online ve
/// pasifleştirme.
class StaffDetailScreen extends ConsumerWidget {
  /// Personel detayı.
  const new({required this.staffId, super.key});

  /// Personel.
  final String staffId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(staffDetailProvider(staffId));
    final data = async.value;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(staffDetailProvider(staffId).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Geri',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(LucideIcons.arrowLeft),
                ),
              ),
              if (data != null)
                _Body(data: data)
              else if (async.hasError)
                LoadError(
                  title: 'Personel yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.users,
                  onRetry: () => ref.invalidate(staffDetailProvider(staffId)),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kayıt hatası: 412'de kayıt yeniden okunur.
void showStaffError(WidgetRef ref, ScaffoldMessengerState m, ApiProblem e) {
  if (e.status == 412) {
    ref.invalidate(staffDetailProvider);
  }

  m.showSnackBar(
    SnackBar(
      content: Text(
        e.status == 412 ? staleRecordMessage : errorMessage(e.code),
      ),
    ),
  );
}

class _Body extends ConsumerWidget {
  const new({required this.data});

  final StaffDetailData data;

  Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    Future<StaffDetail> Function(StaffActions actions) change,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await change(ref.read(staffActionsProvider));
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiProblem catch (e) {
      showStaffError(ref, messenger, e);
    }
  }

  Future<void> _role(BuildContext context, WidgetRef ref) async {
    final role = await showOmvilaSheet<StaffUpdateRoleEnum>(
      context,
      builder: (_) => RoleSheet(
        staffName: data.staff.fullName,
        initial: data.staff.role == StaffDetailRoleEnum.branchManager
            ? StaffUpdateRoleEnum.branchManager
            : StaffUpdateRoleEnum.staff,
      ),
    );
    if (role != null && context.mounted) {
      await _update(
        context,
        ref,
        (a) => a.update(data.staff, role: role),
        'Rol kaydedildi',
      );
    }
  }

  Future<void> _title(BuildContext context, WidgetRef ref) async {
    final title = await showOmvilaSheet<String>(
      context,
      builder: (_) => TitleSheet(
        staffName: data.staff.fullName,
        initial: data.staff.title ?? '',
      ),
    );
    if (title != null && context.mounted) {
      await _update(
        context,
        ref,
        (a) => a.update(data.staff, title: () => title.isEmpty ? null : title),
        'Unvan kaydedildi',
      );
    }
  }

  Future<void> _info(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showOmvilaSheet<StaffInfoResult>(
      context,
      builder: (_) => StaffInfoSheet(staff: data.staff),
    );
    switch (result) {
      case (done: final done?, error: _):
        messenger.showSnackBar(SnackBar(content: Text(done)));
      case (done: _, error: final error?):
        showStaffError(ref, messenger, error);
      case _:
        break;
    }
  }

  Future<void> _commission(BuildContext context, WidgetRef ref) async {
    final staff = data.staff;
    final commission = await showOmvilaSheet<Commission>(
      context,
      builder: (_) => CommissionSheet(
        personName: staff.fullName,
        initial: (
          service: staff.serviceCommissionPercent,
          sale: staff.saleCommissionPercent,
        ),
      ),
    );
    if (commission != null && context.mounted) {
      await _update(
        context,
        ref,
        (a) => a.update(staff, commission: commission),
        'Prim kaydedildi',
      );
    }
  }

  Future<void> _deactivate(BuildContext context, WidgetRef ref) async {
    final name = data.staff.fullName;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => DeactivateDialog(staffName: name),
    );
    if (ok != true || !context.mounted) {
      return;
    }

    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(staffActionsProvider).update(data.staff, isActive: false);
      router.pop();
      messenger.showSnackBar(SnackBar(content: Text('$name pasifleştirildi')));
    } on ApiProblem catch (e) {
      showStaffError(ref, messenger, e);
    }
  }

  Future<void> _removeTimeOff(
    BuildContext context,
    WidgetRef ref,
    TimeOff t,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(staffActionsProvider).removeTimeOff(data.staff.id, t.id);
      messenger.showSnackBar(const SnackBar(content: Text('İzin silindi')));
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final staff = data.staff;
    final session = ref.watch(authControllerProvider).value;
    final owner = staff.role == StaffDetailRoleEnum.owner;
    final self = session?.membership.staffId == staff.id;
    Widget card(List<Widget> rows) => SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: r.cizgi),
            row,
          ],
        ],
      ),
    );
    final subtitle = [
      if (staff.title?.trim() case final t? when t.isNotEmpty) t,
      staffRoleLabel(staff.role?.value),
      ?switch (staff.phone) {
        final p? => formatPhone(p),
        null => staff.phoneMasked,
      },
    ].join(' · ');
    final stats = data.stats;
    final names = {for (final s in data.services) s.id: s.name};
    final given = [for (final a in staff.services) ?names[a.serviceId]];
    final hours = staffHoursIn(staff, data.branchId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: OmvilaBosluk.bosluk3,
          children: [
            InitialsAvatar(name: staff.fullName, size: 56),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      staff.fullName,
                      style: OmvilaYazi.baslik1.copyWith(color: r.metin),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        Row(
          spacing: OmvilaBosluk.bosluk2,
          children: [
            Expanded(
              child: StatTile(
                label: 'Bu hafta',
                value: '${stats?.weekAppointments ?? '—'}',
                tone: BentoTonu.kum,
              ),
            ),
            Expanded(
              child: StatTile(
                label: 'Doluluk',
                value: switch (stats?.occupancyPercent) {
                  final p? => '%$p',
                  null => '—',
                },
              ),
            ),
            Expanded(
              child: StatTile(
                label: 'Prim',
                value: staff.serviceCommissionPercent == 0
                    ? 'Yok'
                    : formatPercentValue(staff.serviceCommissionPercent),
              ),
            ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk6),
        const SectionHeader('Çalışma saatleri'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        card([
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OmvilaBosluk.bosluk4,
              vertical: OmvilaBosluk.bosluk1,
            ),
            child: LabelValueRows(
              rows: [
                for (final (day, value) in weekSummary(hours))
                  LabelValue(day, value),
              ],
            ),
          ),
          PickRow(
            title: 'Saatleri düzenle',
            subtitle: 'İşletme saatlerinden farklı',
            onTap: () => context.push(Routes.staffHours(staff.id)),
          ),
        ]),
        const SizedBox(height: OmvilaBosluk.bosluk6),
        const SectionHeader('İzinler'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        card([
          for (final t in data.timeOff) _timeOffRow(context, ref, t),
          if (data.timeOff.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OmvilaBosluk.bosluk4,
                OmvilaBosluk.bosluk3,
                OmvilaBosluk.bosluk4,
                0,
              ),
              child: Text(
                'Yaklaşan izin yok.',
                style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk2),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => showOmvilaSheet<bool>(
                  context,
                  builder: (_) => TimeOffSheet(
                    branchId: data.branchId,
                    staffId: staff.id,
                    staffName: staff.fullName,
                    today: data.today,
                  ),
                ),
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('İzin ekle'),
              ),
            ),
          ),
        ]),
        const SizedBox(height: OmvilaBosluk.bosluk6),
        const SectionHeader('Verdiği hizmetler'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        card([
          Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            child: given.isEmpty
                ? Text(
                    'Henüz hizmet seçilmedi.',
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  )
                : Wrap(
                    spacing: OmvilaBosluk.bosluk2,
                    runSpacing: OmvilaBosluk.bosluk2,
                    children: [
                      for (final name in given)
                        TagPill(name, tone: TagTone.notr),
                    ],
                  ),
          ),
          PickRow(
            title: 'Hizmetleri düzenle',
            subtitle: '${given.length} hizmet',
            onTap: () => context.push(Routes.staffServices(staff.id)),
          ),
        ]),
        const SizedBox(height: OmvilaBosluk.bosluk6),
        const SectionHeader('Ayarlar'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        card([
          PickRow(
            title: 'Kişi bilgileri',
            subtitle: 'Ad, telefon, takvim rengi',
            marker: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: staffColor(context, staff.calendarColor),
                shape: BoxShape.circle,
              ),
            ),
            onTap: () => _info(context, ref),
          ),
          PickRow(
            title: 'Prim',
            subtitle: 'Hizmet ve paket satışı',
            value: [
              staff.serviceCommissionPercent,
              staff.saleCommissionPercent,
            ].map((p) => p == 0 ? 'Yok' : formatPercentValue(p)).join(' · '),
            onTap: () => _commission(context, ref),
          ),
          if (!owner)
            PickRow(
              title: 'Rol',
              subtitle: 'Ne görebileceği',
              value: staffRoleLabel(staff.role?.value),
              onTap: () => _role(context, ref),
            ),
          PickRow(
            title: 'Unvan',
            subtitle: 'Rezervasyon sayfasında görünür',
            value: staff.title?.trim().isEmpty ?? true ? 'Yok' : staff.title,
            onTap: () => _title(context, ref),
          ),
          SwitchListTile(
            title: Text(
              'Online randevuya açık',
              style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
            ),
            subtitle: Text(
              'Rezervasyon sayfasında görünür',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
            value: staff.isBookableOnline,
            thumbIcon: switchThumbIcon,
            onChanged: (v) => _update(
              context,
              ref,
              (a) => a.update(data.staff, isBookableOnline: v),
              v ? 'Online randevuya açıldı' : 'Online randevuya kapatıldı',
            ),
          ),
        ]),
        if (!owner && !self) ...[
          const SizedBox(height: OmvilaBosluk.bosluk5),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: r.hata),
            onPressed: () => _deactivate(context, ref),
            icon: const Icon(LucideIcons.userX, size: 20),
            label: const Text('Personeli pasifleştir'),
          ),
        ],
      ],
    );
  }

  Widget _timeOffRow(BuildContext context, WidgetRef ref, TimeOff t) {
    final r = context.omvilaRenkler;
    final label = timeOffLabel(t, defaultTimeZone);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OmvilaBosluk.bosluk4,
        OmvilaBosluk.bosluk2,
        OmvilaBosluk.bosluk2,
        OmvilaBosluk.bosluk2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.title,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  label.detail,
                  style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '${label.title} iznini sil',
            onPressed: () => _removeTimeOff(context, ref, t),
            icon: Icon(LucideIcons.trash2, color: r.metinIkincil),
          ),
        ],
      ),
    );
  }
}

/// Rol (PersonelRol): Personel veya Şube yöneticisi.
class RoleSheet extends StatefulWidget {
  /// Alt sayfa.
  const new({required this.staffName, required this.initial, super.key});

  /// Personelin adı.
  final String staffName;

  /// Mevcut rol.
  final StaffUpdateRoleEnum initial;

  @override
  State<RoleSheet> createState() => _RoleState();
}

class _RoleState extends State<RoleSheet> {
  late StaffUpdateRoleEnum _role = widget.initial;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(
          'Rol · ${widget.staffName}',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: RadioGroup<StaffUpdateRoleEnum>(
            groupValue: _role,
            onChanged: (v) => setState(() => _role = v ?? _role),
            child: Column(
              children: [
                for (final (i, (role, title, sub)) in const [
                  (
                    StaffUpdateRoleEnum.staff,
                    'Personel',
                    'Yalnız kendi randevularını ve primini görür',
                  ),
                  (
                    StaffUpdateRoleEnum.branchManager,
                    'Şube yöneticisi',
                    'Şubenin takvimini, müşterilerini ve ekibini yönetir',
                  ),
                ].indexed) ...[
                  if (i > 0) Divider(height: 1, color: r.cizgi),
                  RadioListTile<StaffUpdateRoleEnum>(
                    value: role,
                    controlAffinity: ListTileControlAffinity.trailing,
                    title: Text(
                      title,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    subtitle: Text(
                      sub,
                      style: OmvilaYazi.aciklama.copyWith(
                        color: r.metinIkincil,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        OmvilaButon(
          etiket: 'Kaydet',
          tamGenislik: true,
          onPressed: () => Navigator.of(context).pop(_role),
        ),
      ],
    );
  }
}

/// Unvan (PersonelUnvan); boş bırakılırsa unvan kalkar.
class TitleSheet extends StatefulWidget {
  /// Alt sayfa.
  const new({required this.staffName, required this.initial, super.key});

  /// Personelin adı.
  final String staffName;

  /// Mevcut unvan.
  final String initial;

  @override
  State<TitleSheet> createState() => _TitleState();
}

class _TitleState extends State<TitleSheet> {
  late final _title = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_title.text.trim());

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(
          'Unvan · ${widget.staffName}',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        LabeledField(
          label: 'Unvan',
          child: TextField(
            controller: _title,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              counterText: '',
              helperText: 'Rezervasyon sayfasında adının altında görünür',
              helperMaxLines: 2,
            ),
          ),
        ),
        OmvilaButon(etiket: 'Kaydet', tamGenislik: true, onPressed: _save),
      ],
    );
  }
}

/// Pasifleştirme onayı (PersonelPasif).
class DeactivateDialog extends StatelessWidget {
  /// Diyalog.
  const new({required this.staffName, super.key});

  /// Personelin adı.
  final String staffName;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('$staffName pasifleştirilsin mi?'),
    content: const Text(
      'Uygulamaya giremez, rezervasyon sayfasında görünmez. Gelecek '
      'randevuları yerinde kalır; takvimden başka personele aktarın veya '
      'iptal edin.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Vazgeç'),
      ),
      OmvilaButon(
        etiket: 'Pasifleştir',
        tur: OmvilaButonTuru.tehlike,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  );
}
