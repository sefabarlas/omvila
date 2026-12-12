import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/checkout.dart'
    show methodLabel;
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/customer_search_field.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Müşteriye paket sat (PaketSat, Dilim 10): müşteri, satıştaki paket,
/// satan personel, özet ve ödeme yöntemi. Uygulama ödeme almaz, yalnız
/// kaydeder; satış primi satan personele yazılır. İzin: `package.sell`.
class PackageSellScreen extends ConsumerStatefulWidget {
  /// Satış.
  const new({
    required this.branchId,
    this.customer,
    this.initialPackage,
    super.key,
  });

  /// Satış şubesi (kasaya bu şubede yazılır).
  final String branchId;

  /// Önceden seçili müşteri (müşteri kartından).
  final CustomerSummary? customer;

  /// Önceden seçili paket (golden).
  @visibleForTesting
  final PackageDefinition? initialPackage;

  @override
  ConsumerState<PackageSellScreen> createState() => _PackageSellState();
}

class _PackageSellState extends ConsumerState<PackageSellScreen> {
  final String _idempotencyKey = newIdempotencyKey();
  late CustomerSummary? _customer = widget.customer;
  late PackageDefinition? _package = widget.initialPackage;
  String? _staffId;
  CollectedPaymentMethod _method = CollectedPaymentMethod.card;
  bool _busy = false;

  /// Seçilmediyse oturumdaki personel (kendisi satıyorsa).
  String? get _seller =>
      _staffId ?? ref.watch(authControllerProvider).value?.membership.staffId;

  Future<void> _pickPackage(List<PackageDefinition> packages) async {
    final picked = await pickChoice<PackageDefinition?>(
      context,
      title: 'Paket',
      choices: [for (final p in packages) (value: p, label: p.name)],
      selected: _package,
    );
    if (picked != null) {
      setState(() => _package = picked);
    }
  }

  Future<void> _pickStaff(List<StaffSummary> staff) async {
    final picked = await pickChoice<String>(
      context,
      title: 'Satan personel',
      choices: [for (final s in staff) (value: s.id, label: s.fullName)],
      selected: _seller ?? '',
    );
    if (picked != null) {
      setState(() => _staffId = picked);
    }
  }

  Future<void> _submit() async {
    final customer = _customer;
    final package = _package;
    final staffId = _seller;
    if (customer == null || package == null || staffId == null) {
      return;
    }

    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await sellPackage(
        ref.read(apiProvider),
        customerId: customer.id,
        idempotencyKey: _idempotencyKey,
        body: PackageSaleRequest(
          packageId: package.id,
          branchId: widget.branchId,
          soldByStaffId: staffId,
          paymentMethod: _method,
        ),
      );
      ref.invalidate(packagesProvider);
      navigator.pop(true);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${package.name} ${customer.fullName} için tanımlandı.',
          ),
        ),
      );
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final packages = [
      for (final p
          in ref.watch(packagesProvider(widget.branchId)).value?.items ??
              const <PackageDefinition>[])
        if (p.isActive) p,
    ];
    final staff = ref.watch(staffProvider(widget.branchId)).value ?? const [];
    final staffName = staff.where((s) => s.id == _seller).firstOrNull?.fullName;
    final package = _package;
    final ready =
        _customer != null && package != null && staffName != null && !_busy;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Müşteriye paket sat'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            LabeledField(label: 'Müşteri', child: _customerField(context)),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Paket',
              child: _picker(
                context,
                icon: LucideIcons.package,
                label: 'Paket',
                value: package?.name,
                onTap: () => _pickPackage(packages),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Satan personel',
              child: _picker(
                context,
                icon: LucideIcons.user,
                label: 'Satan personel',
                value: staffName,
                onTap: () => _pickStaff(staff),
              ),
            ),
            if (package != null) ...[
              const SizedBox(height: OmvilaBosluk.bosluk4),
              SurfaceCard(
                child: LabelValueRows(
                  rows: [
                    LabelValue('İçerik', contentsLabel(package)),
                    LabelValue(
                      'Geçerlilik',
                      untilLabel(
                        addDays(
                          branchToday(
                            ref.watch(clockProvider),
                            defaultTimeZone,
                          ),
                          package.validityDays,
                        ),
                      ),
                    ),
                    LabelValue(
                      'Tutar',
                      formatMoney(package.price.amountMinor),
                      strong: true,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Ödeme yöntemi'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Wrap(
              spacing: OmvilaBosluk.bosluk2,
              children: [
                for (final m in const [
                  CollectedPaymentMethod.card,
                  CollectedPaymentMethod.cash,
                  CollectedPaymentMethod.transfer,
                ])
                  SelectChip(
                    label: methodLabel(m),
                    selected: _method == m,
                    onTap: () => setState(() => _method = m),
                  ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Text(
              'Satış primi satan personele yazılır. Seanslar kullanıldıkça '
              'gelir sayılır.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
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
            etiket: package == null
                ? 'Paketi tanımla'
                : '${formatMoney(package.price.amountMinor)} al ve paketi '
                      'tanımla',
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            yukleniyor: _busy,
            onPressed: ready ? _submit : null,
          ),
        ),
      ),
    );
  }

  Widget _picker(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    final r = context.omvilaRenkler;
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
        child: InputDecorator(
          decoration: InputDecoration(prefixIcon: Icon(icon, size: 20)),
          child: Text(
            value ?? 'Seçin',
            style: OmvilaYazi.govde.copyWith(
              color: value == null ? r.metinIkincil : r.metin,
            ),
          ),
        ),
      ),
    );
  }

  Widget _customerField(BuildContext context) {
    final r = context.omvilaRenkler;
    final c = _customer;
    if (c == null) {
      return CustomerSearchField(
        onPicked: (picked) => setState(() => _customer = picked),
      );
    }

    final phone = c.phone;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          InitialsAvatar(name: c.fullName, size: 36),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.fullName,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  [
                    if (phone != null) formatPhone(phone) else ?c.phoneMasked,
                    '${c.visitCount} ziyaret',
                  ].join(' · '),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _customer = null),
            child: const Text('Değiştir'),
          ),
        ],
      ),
    );
  }
}
