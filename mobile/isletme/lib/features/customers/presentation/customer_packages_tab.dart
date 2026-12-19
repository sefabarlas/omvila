import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';
import 'package:omvila_isletme/features/packages/presentation/package_sell_screen.dart';
import 'package:omvila_isletme/shared/customer_search_field.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Paket durumu rozeti.
(String, TagTone) _statusTag(CustomerPackageStatus s) => switch (s) {
  CustomerPackageStatus.active => ('Etkin', TagTone.basari),
  CustomerPackageStatus.expired => ('Süresi doldu', TagTone.notr),
  CustomerPackageStatus.refunded => ('İade edildi', TagTone.notr),
  CustomerPackageStatus.transferred => ('Devredildi', TagTone.notr),
  _ => ('', TagTone.notr),
};

/// Paketler sekmesi (MusteriKartiPaketler): etkin paket kartı (Seans geri
/// ver, Devret; `package.sell`), diğerleri kısa satır, altta "Paket sat".
class CustomerPackagesTab extends ConsumerWidget {
  /// Sekme.
  const new({required this.customer, super.key});

  /// Müşteri.
  final CustomerSummary customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final session = ref.watch(authControllerProvider).value;
    final canSell = session?.can('package.sell') ?? false;
    final async = ref.watch(customerPackagesProvider(customer.id));
    final items = async.value;
    if (items == null) {
      return async.hasError
          ? LoadError(
              title: 'Paketler yüklenemedi',
              error: async.error,
              onRetry: () =>
                  ref.invalidate(customerPackagesProvider(customer.id)),
            )
          : const Loading();
    }

    final branch = ref.watch(currentBranchProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        if (items.isEmpty)
          Text(
            'Henüz paketi yok.',
            style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
          ),
        for (final p in items)
          if (p.status == CustomerPackageStatus.active)
            _ActivePackage(package: p, canManage: canSell)
          else
            _PastPackage(package: p),
        if (canSell && branch != null)
          OmvilaButon(
            etiket: 'Paket sat',
            ikon: LucideIcons.badgeDollarSign,
            tamGenislik: true,
            boyut: OmvilaButonBoyutu.lg,
            onPressed: () async {
              final sold = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => PackageSellScreen(
                    branchId: branch.id,
                    customer: customer,
                  ),
                ),
              );
              if (sold ?? false) {
                ref.invalidate(customerPackagesProvider(customer.id));
              }
            },
          ),
      ],
    );
  }
}

class _ActivePackage extends ConsumerWidget {
  const new({required this.package, required this.canManage});

  final CustomerPackage package;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final p = package;
    final branches = ref.watch(authControllerProvider).value?.branches ?? [];
    final branch = branches.where((b) => b.id == p.branchId).firstOrNull;
    final (tag, tone) = _statusTag(p.status);
    final burned = burnedSessions(p);
    final expires = formatDate(localDateOf(p.expiresOn), DateStyle.dayMonth);
    final canTransfer = p.isTransferable && p.remainingSessions > 0;
    void refresh() =>
        ref.invalidate(customerPackagesProvider(p.customer.brandCustomerId));
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk2,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.packageName,
                  style: OmvilaYazi.baslik3.copyWith(color: r.metin),
                ),
              ),
              TagPill(tag, tone: tone),
            ],
          ),
          Text(
            ['Son gün $expires', ?branch?.name].join(' · '),
            style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${p.remainingSessions}/${p.totalSessions}',
                  style: OmvilaYazi.baslik1.copyWith(color: r.metin),
                ),
                const TextSpan(text: '  seans kaldı'),
              ],
            ),
            style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(OmvilaKose.koseTam),
            child: LinearProgressIndicator(
              value: p.totalSessions == 0
                  ? 0
                  : p.remainingSessions / p.totalSessions,
              minHeight: 8,
              color: r.metinMarka,
              backgroundColor: r.zeminIkincil,
              semanticsLabel: 'Kalan seans',
            ),
          ),
          if (canManage && (burned.isNotEmpty || canTransfer))
            Padding(
              padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk2),
              child: Row(
                spacing: OmvilaBosluk.bosluk2,
                children: [
                  if (burned.isNotEmpty)
                    Expanded(
                      child: OmvilaButon(
                        etiket: 'Seans geri ver',
                        ikon: LucideIcons.refreshCw,
                        tur: OmvilaButonTuru.ikincil,
                        tamGenislik: true,
                        onPressed: () async {
                          final done = await showOmvilaSheet<bool>(
                            context,
                            builder: (_) =>
                                RestoreSessionSheet(package: p, usages: burned),
                          );
                          if (done ?? false) {
                            refresh();
                          }
                        },
                      ),
                    ),
                  if (canTransfer)
                    Expanded(
                      child: OmvilaButon(
                        etiket: 'Devret',
                        ikon: LucideIcons.arrowRight,
                        tur: OmvilaButonTuru.ikincil,
                        tamGenislik: true,
                        onPressed: () async {
                          final done = await showOmvilaSheet<bool>(
                            context,
                            builder: (_) => TransferPackageSheet(package: p),
                          );
                          if (done ?? false) {
                            refresh();
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PastPackage extends StatelessWidget {
  const new({required this.package});

  final CustomerPackage package;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = package;
    final (tag, tone) = _statusTag(p.status);
    return SurfaceCard(
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.packageName,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  [
                    '${p.remainingSessions}/${p.totalSessions} seans',
                    formatDate(
                      localDateOf(p.expiresOn),
                      DateStyle.dayMonthShort,
                    ),
                    money(p.price),
                  ].join(' · '),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          TagPill(tag, tone: tone),
        ],
      ),
    );
  }
}

/// "Seans geri ver" (PaketSeansGeriVer): Gelmedi randevulardan biri seçilir.
class RestoreSessionSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.package, required this.usages, super.key});

  /// Paket.
  final CustomerPackage package;

  /// Yanmış seanslar.
  final List<PackageSessionUsageView> usages;

  @override
  ConsumerState<RestoreSessionSheet> createState() => _RestoreState();
}

class _RestoreState extends ConsumerState<RestoreSessionSheet> {
  late String _usageId = widget.usages.first.usageId;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await restorePackageSession(
        ref.read(apiProvider),
        widget.package,
        _usageId,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Seans pakete geri döndü.')),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      setState(() => _error = errorMessage(e.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = widget.package;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Seans geri ver',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'Gelmedi olarak işaretlenen randevuda yanan seans ',
              ),
              TextSpan(
                text: p.packageName,
                style: TextStyle(color: r.metin, fontWeight: FontWeight.w700),
              ),
              const TextSpan(text: ' paketine geri döner.'),
            ],
          ),
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const SectionLabel('Gelmedi randevular'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        RadioGroup<String>(
          groupValue: _usageId,
          onChanged: (v) => setState(() => _usageId = v ?? _usageId),
          child: Column(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              for (final u in widget.usages)
                _UsageOption(usage: u, selected: u.usageId == _usageId),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        SurfaceCard(
          color: r.zeminIkincil,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Geri verilince kalan',
                  style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
                ),
              ),
              Text(
                '${p.remainingSessions + 1}/${p.totalSessions} seans',
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          _error ?? 'İşlem seans defterine adınızla ve saatiyle yazılır.',
          style: OmvilaYazi.aciklama.copyWith(
            color: _error == null ? r.metinIkincil : r.hata,
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Seansı geri ver',
          tamGenislik: true,
          boyut: OmvilaButonBoyutu.lg,
          yukleniyor: _busy,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }
}

class _UsageOption extends StatelessWidget {
  const new({required this.usage, required this.selected});

  final PackageSessionUsageView usage;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final u = usage;
    final start = u.appointmentStartUtc;
    return Material(
      color: selected ? r.zeminMarkaYumusak : r.zeminYukseltilmis,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
        side: BorderSide(
          color: selected ? r.metinMarka : r.cizgi,
          width: selected ? 2 : 1,
        ),
      ),
      child: RadioListTile<String>(
        value: u.usageId,
        title: Text(
          [
            formatDate(
              toBranchDate(start, defaultTimeZone),
              DateStyle.dayMonth,
            ),
            formatTime(start, defaultTimeZone),
          ].join(' '),
          style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
        ),
        subtitle: Text(
          [u.serviceName, ?u.staffName].join(' · '),
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        secondary: const TagPill('Gelmedi', tone: TagTone.hata),
      ),
    );
  }
}

/// "Paketi devret" (PaketDevret): kalan seanslar seçilen müşteriye geçer.
class TransferPackageSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.package, this.initialTo, super.key});

  /// Paket.
  final CustomerPackage package;

  /// Seçili gelen devralan (golden).
  @visibleForTesting
  final CustomerSummary? initialTo;

  @override
  ConsumerState<TransferPackageSheet> createState() => _TransferState();
}

class _TransferState extends ConsumerState<TransferPackageSheet> {
  final String _key = newIdempotencyKey();
  late CustomerSummary? _to = widget.initialTo;
  bool _busy = false;
  String? _error;

  Future<void> _submit(CustomerSummary to) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await transferCustomerPackage(
        ref.read(apiProvider),
        widget.package,
        to.id,
        idempotencyKey: _key,
      );
      messenger.showSnackBar(
        SnackBar(content: Text('Paket ${to.fullName} adına devredildi.')),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      setState(() => _error = errorMessage(e.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = widget.package;
    final to = _to;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Paketi devret',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        SurfaceCard(
          color: r.zeminIkincil,
          child: LabelValueRows(
            rows: [
              LabelValue('Paket', p.packageName),
              LabelValue('Devredilecek', remainingContents(p)),
              LabelValue(
                'Son gün',
                formatDate(localDateOf(p.expiresOn), DateStyle.dayMonth),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const SectionLabel('Devralacak müşteri'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        if (to != null)
          Material(
            color: r.zeminMarkaYumusak,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
              side: BorderSide(color: r.metinMarka, width: 2),
            ),
            child: ListTile(
              leading: InitialsAvatar(name: to.fullName, size: 32),
              title: Text(
                to.fullName,
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
              trailing: TextButton(
                onPressed: _busy ? null : () => setState(() => _to = null),
                child: const Text('Değiştir'),
              ),
            ),
          )
        else
          CustomerSearchField(
            onPicked: (c) => setState(() {
              _error = c.id == p.customer.brandCustomerId
                  ? 'Paket aynı müşteriye devredilemez.'
                  : null;
              _to = _error == null ? c : null;
            }),
          ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          _error ??
              (to == null
                  ? 'Kalan seanslar seçtiğiniz müşterinin kartına geçer, son '
                        'gün değişmez. İşlem geri alınmaz.'
                  : "Kalan seanslar ${to.fullName}'in kartına geçer, son gün "
                        'değişmez. Bu kartta paket "Devredildi" olarak kalır; '
                        'işlem geri alınmaz.'),
          style: OmvilaYazi.aciklama.copyWith(
            color: _error == null ? r.metinIkincil : r.hata,
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Paketi devret',
          tamGenislik: true,
          boyut: OmvilaButonBoyutu.lg,
          yukleniyor: _busy,
          onPressed: to == null || _busy ? null : () => _submit(to),
        ),
      ],
    );
  }
}
