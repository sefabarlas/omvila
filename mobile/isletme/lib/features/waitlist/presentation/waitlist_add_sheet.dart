import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/customers/data/customer_repository.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/special_day_sheet.dart'
    show PickerField;
import 'package:omvila_isletme/features/waitlist/data/waitlist_repository.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/customer_search_field.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Listeye ekle" (BeklemeEkle, BeklemeEkleYeni; Dilim 10): kayıtlı ya da
/// yeni müşteri (ad soyad + cep telefonu; kart kayıtla açılır), hizmet,
/// personel ("Fark etmez"), günler ve saat dilimleri. Idempotency-Key
/// tekrar denemede aynı kalır; müşteriye bildirim gitmez. Eklenirse true.
class WaitlistAddSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.branchId, this.customer, this.draft, super.key});

  /// Şube.
  final String branchId;

  /// Seçili gelen müşteri (golden).
  final CustomerSummary? customer;

  /// Doldurulmuş yeni müşteri (golden, BeklemeEkleYeni).
  final ({String fullName, String phone})? draft;

  @override
  ConsumerState<WaitlistAddSheet> createState() => _WaitlistAddSheetState();
}

class _WaitlistAddSheetState extends ConsumerState<WaitlistAddSheet> {
  String _key = newIdempotencyKey();
  late CustomerSummary? _customer = widget.customer;
  late bool _newCustomer = widget.draft != null;
  late final _name = TextEditingController(text: widget.draft?.fullName);
  late final _phone = TextEditingController(text: widget.draft?.phone);
  Service? _service;
  String? _staffId;
  Set<WaitlistDays> _days = {WaitlistDays.any};
  final Set<WaitlistTimeWindow> _windows = {};
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? get _newPhone => parseMobilePhone(_phone.text);

  bool get _customerReady =>
      _customer != null ||
      (_newCustomer && _name.text.trim().length >= 2 && _newPhone != null);

  void _toggleDay(WaitlistDays d) => setState(() {
    if (d == WaitlistDays.any) {
      _days = {WaitlistDays.any};
      return;
    }

    final next = {..._days}..remove(WaitlistDays.any);
    if (!next.remove(d)) {
      next.add(d);
    }

    _days = next.isEmpty ? {WaitlistDays.any} : next;
  });

  Future<void> _pickService(List<Service> services) async {
    final picked = await pickChoice<Service?>(
      context,
      title: 'Hizmet',
      choices: [for (final s in services) (value: s, label: s.name)],
      selected: _service,
    );
    if (picked != null) {
      setState(() => _service = picked);
    }
  }

  Future<void> _pickStaff(List<StaffSummary> staff) async {
    final picked = await pickChoice<String>(
      context,
      title: 'Personel',
      choices: [
        (value: '', label: 'Fark etmez'),
        for (final s in staff) (value: s.id, label: s.fullName),
      ],
      selected: _staffId ?? '',
    );
    if (picked != null) {
      setState(() => _staffId = picked.isEmpty ? null : picked);
    }
  }

  Future<void> _submit() async {
    final customer = _customer;
    final service = _service;
    if (!_customerReady || service == null) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final today = branchToday(ref.read(clockProvider), defaultTimeZone);
    try {
      await ref
          .read(waitlistActionsProvider)
          .add(
            ManageWaitlistCreate(
              branchId: widget.branchId,
              brandCustomerId: customer?.id,
              newCustomer: customer == null
                  ? ManageAppointmentCreateNewCustomer(
                      fullName: _name.text.trim(),
                      phone: _newPhone!,
                    )
                  : null,
              preferences: WaitlistPreferences(
                serviceIds: [service.id],
                preferredStaffId: _staffId,
                acceptOtherStaff: _staffId == null,
                dates: [
                  for (final d in waitlistDates(_days, today))
                    parseLocalDate(d),
                ],
                timeWindows: [
                  for (final w in WaitlistTimeWindow.values)
                    if (_windows.contains(w)) w,
                ],
              ),
            ),
            key: _key,
          );
      final name = customer?.fullName ?? _name.text.trim();
      messenger.showSnackBar(SnackBar(content: Text('$name listeye eklendi.')));
      navigator.pop(true);
    } on ApiProblem catch (e) {
      final existingId = e.meta['brandCustomerId'];
      if (e.code == 'phone_already_exists' && existingId is String) {
        await _pickExisting(existingId);
      } else {
        setState(() => _error = errorMessage(e.code));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  /// Numara kayıtlıysa o müşteri seçilir (paneldeki gibi); gövde değiştiği
  /// için yeni anahtar.
  Future<void> _pickExisting(String id) async {
    try {
      final existing = await ref.read(customerProvider(id).future);
      if (!mounted) {
        return;
      }

      setState(() {
        _customer = existing;
        _newCustomer = false;
        _key = newIdempotencyKey();
        _error =
            'Bu numara kayıtlı; kayıtlı müşteri seçildi. Bilgileri kontrol '
            'edip ekleyin.';
      });
    } on ApiProblem catch (e) {
      if (mounted) {
        setState(() => _error = errorMessage(e.code));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final services =
        ref.watch(servicesProvider(widget.branchId)).value ?? const [];
    final staff = ref.watch(staffProvider(widget.branchId)).value ?? const [];
    final staffName = _staffId == null
        ? 'Fark etmez'
        : staff.where((s) => s.id == _staffId).firstOrNull?.fullName;
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Listeye ekle',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        if (_newCustomer && _customer == null)
          ..._newCustomerFields(context)
        else
          LabeledField(label: 'Müşteri', child: _customerField(context)),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: LabeledField(
                label: 'Hizmet',
                child: PickerField(
                  label: 'Hizmet',
                  value: _service?.name,
                  onTap: () => _pickService(services),
                ),
              ),
            ),
            Expanded(
              child: LabeledField(
                label: 'Personel',
                child: PickerField(
                  label: 'Personel',
                  value: staffName,
                  onTap: () => _pickStaff(staff),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const SectionLabel('Günler'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Wrap(
          spacing: OmvilaBosluk.bosluk2,
          runSpacing: OmvilaBosluk.bosluk2,
          children: [
            for (final (d, label) in const [
              (WaitlistDays.any, 'Herhangi bir gün'),
              (WaitlistDays.weekdays, 'Hafta içi'),
              (WaitlistDays.saturday, 'Cmt'),
            ])
              SelectChip(
                label: label,
                selected: _days.contains(d),
                onTap: () => _toggleDay(d),
              ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const SectionLabel('Saat'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Wrap(
          spacing: OmvilaBosluk.bosluk2,
          runSpacing: OmvilaBosluk.bosluk2,
          children: [
            for (final (w, label) in const [
              (WaitlistTimeWindow.morning, 'Sabah'),
              (WaitlistTimeWindow.afternoon, 'Öğleden sonra'),
              (WaitlistTimeWindow.evening, 'Akşam'),
            ])
              SelectChip(
                label: label,
                selected: _windows.contains(w),
                onTap: () => setState(() {
                  if (!_windows.remove(w)) {
                    _windows.add(w);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          'Saat boşalınca müşteriye teklif gider; ilk onaylayan saati '
          'alır.',
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
        if (error != null) ...[
          const SizedBox(height: OmvilaBosluk.bosluk3),
          Text(error, style: OmvilaYazi.aciklama.copyWith(color: r.hata)),
        ],
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Listeye ekle',
          boyut: OmvilaButonBoyutu.lg,
          tamGenislik: true,
          yukleniyor: _busy,
          yukleniyorEtiketi: 'Ekleniyor…',
          onPressed: _customerReady && _service != null && !_busy
              ? _submit
              : null,
        ),
      ],
    );
  }

  Widget _customerField(BuildContext context) {
    final r = context.omvilaRenkler;
    final customer = _customer;
    if (customer != null) {
      return InputDecorator(
        decoration: InputDecoration(
          prefixIcon: const Icon(LucideIcons.user, size: 20),
          suffixIcon: IconButton(
            tooltip: 'Müşteriyi değiştir',
            onPressed: () => setState(() => _customer = null),
            icon: const Icon(LucideIcons.x, size: 18),
          ),
        ),
        child: Text(
          customer.fullName,
          style: OmvilaYazi.govde.copyWith(color: r.metin),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomerSearchField(onPicked: (c) => setState(() => _customer = c)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _newCustomer = true),
            icon: const Icon(LucideIcons.userPlus, size: 18),
            label: const Text('Yeni müşteri ekle'),
          ),
        ),
      ],
    );
  }

  /// BeklemeEkleYeni: ad soyad, cep telefonu; "Kayıtlı müşteri ara" geri
  /// döner.
  List<Widget> _newCustomerFields(BuildContext context) {
    final r = context.omvilaRenkler;
    return [
      const SectionLabel('Yeni müşteri'),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Ad soyad'),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      TextField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\d\s+]')),
        ],
        decoration: const InputDecoration(
          labelText: 'Cep telefonu',
          hintText: '0532 123 45 67',
          prefixIcon: Icon(LucideIcons.phone, size: 20),
        ),
        onChanged: (_) => setState(() {}),
      ),
      Row(
        children: [
          Expanded(
            child: Text(
              'Müşteri kartı kayıtla birlikte açılır.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _newCustomer = false),
            icon: const Icon(LucideIcons.search, size: 16),
            label: const Text('Kayıtlı müşteri ara'),
          ),
        ],
      ),
    ];
  }
}
