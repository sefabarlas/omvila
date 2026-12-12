import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/special_day_sheet.dart'
    show PickerField;
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Seans sayısı sınırı (sözleşme: PackageItemWrite.sessionCount 1–100).
const _maxSessions = 100;

/// Paket içeriğinin en çok kalemi (sözleşme: PackageWrite.items 1–10).
const _maxItems = 10;

class _Line {
  new(this.serviceId, this.serviceName, int sessions)
    : sessions = TextEditingController(text: '$sessions');

  final String serviceId;
  final String serviceName;
  final TextEditingController sessions;
}

/// Paket oluştur ve düzenle (PaketOlustur, Dilim 10). [package] null ise
/// yeni paket. Değişiklik satılmış paketleri etkilemez.
class PackageEditScreen extends ConsumerStatefulWidget {
  /// Form.
  const new({this.package, this.template, super.key});

  /// Düzenlenen tanım.
  final PackageDefinition? package;

  /// Yeni paketin ön dolgusu (golden).
  @visibleForTesting
  final PackageDefinition? template;

  @override
  ConsumerState<PackageEditScreen> createState() => _PackageEditState();
}

class _PackageEditState extends ConsumerState<PackageEditScreen> {
  final String _idempotencyKey = newIdempotencyKey();
  late final PackageDefinition? _p = widget.package;
  late final PackageDefinition? _seed = _p ?? widget.template;
  late final _name = TextEditingController(text: _seed?.name);
  late final _price = TextEditingController(
    text: _seed == null ? null : moneyInputValue(_seed.price.amountMinor),
  );
  late final _commission = TextEditingController(
    text: _seed?.saleCommissionPercent?.toString(),
  );
  late final List<_Line> _lines = [
    for (final i in _seed?.items ?? const <PackageDefinitionItemsInner>[])
      _Line(i.serviceId, i.serviceName, i.sessionCount),
  ];
  late int _validityDays = _seed?.validityDays ?? 90;
  late bool _allBranches = _seed?.isAvailableAllBranches ?? true;
  late bool _transferable = _seed?.isTransferable ?? false;
  late bool _active = _p?.isActive ?? true;
  Map<String, String> _errors = const {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _commission.dispose();
    for (final l in _lines) {
      l.sessions.dispose();
    }
    super.dispose();
  }

  Future<void> _addService() async {
    final services = await ref.read(catalogServicesProvider.future);
    if (!mounted) {
      return;
    }

    final taken = {for (final l in _lines) l.serviceId};
    final choices = [
      for (final s in services.services)
        if (s.isActive && !taken.contains(s.id)) (value: s, label: s.name),
    ];
    if (choices.isEmpty) {
      return;
    }

    final picked = await pickChoice<Service?>(
      context,
      title: 'Hizmet ekle',
      choices: choices,
      selected: null,
    );
    if (picked != null) {
      setState(() => _lines.add(_Line(picked.id, picked.name, 1)));
    }
  }

  /// Panelle aynı denetim; geçerliyse gövde.
  PackageWrite? _validate() {
    final errors = <String, String>{};
    final name = _name.text.trim();
    if (name.length < 2 || name.length > 80) {
      errors['name'] = 'Paket adı 2–80 karakter olmalı.';
    }

    final price = parseMoneyInput(_price.text.trim());
    if (price == null || price <= 0) {
      errors['price'] = 'Fiyatı yazın: 1.700';
    }

    final counts = [for (final l in _lines) int.tryParse(l.sessions.text)];
    if (_lines.isEmpty ||
        counts.any((c) => c == null || c < 1 || c > _maxSessions)) {
      errors['items'] =
          'En az bir hizmet ekleyin; her birinde 1–$_maxSessions seans.';
    }

    final text = _commission.text.trim().replaceAll(',', '.');
    final percent = text.isEmpty ? null : num.tryParse(text);
    if (text.isNotEmpty && (percent == null || percent < 0 || percent > 100)) {
      errors['commission'] = 'Satış primi 0 ile 100 arasında olmalı.';
    }

    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      return null;
    }

    return PackageWrite(
      name: name,
      price: Money(
        amountMinor: price!,
        currency: _p?.price.currency ?? MoneyCurrencyEnum.TRY,
      ),
      items: [
        for (final (i, l) in _lines.indexed)
          PackageItemWrite(serviceId: l.serviceId, sessionCount: counts[i]!),
      ],
      validityDays: _validityDays,
      saleCommissionPercent: percent,
      isAvailableAllBranches: _allBranches,
      isActive: _active,
      isTransferable: _transferable,
    );
  }

  Future<void> _submit() async {
    final body = _validate();
    if (body == null) {
      return;
    }

    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await savePackage(
        ref.read(apiProvider),
        body,
        idempotencyKey: _idempotencyKey,
        existing: _p,
      );
      ref.invalidate(packagesProvider);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(_p == null ? 'Paket oluşturuldu' : 'Paket kaydedildi'),
        ),
      );
    } on ApiProblem catch (e) {
      if (e.status == 412) {
        ref.invalidate(packagesProvider);
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.status == 412 ? staleRecordMessage : errorMessage(e.code),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    Text hint(String text) =>
        Text(text, style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil));
    final title = _p == null ? 'Paket oluştur' : 'Paketi düzenle';
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            LabeledField(
              label: 'Paket adı',
              child: TextField(
                controller: _name,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'Manikür · 6 seans',
                  errorText: _errors['name'],
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Fiyat',
              child: TextField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: moneyDecoration(
                  context,
                  errorText: _errors['price'],
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            _contents(context, hint),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: OmvilaBosluk.bosluk3,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Geçerlilik',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: OmvilaBosluk.bosluk1,
                      children: [
                        PickerField(
                          label: 'Geçerlilik',
                          value: validityLabel(_validityDays),
                          onTap: _pickValidity,
                        ),
                        hint('Satış tarihinden itibaren'),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: LabeledField(
                    label: 'Satış primi',
                    child: TextField(
                      controller: _commission,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: moneyDecoration(
                        context,
                        symbol: '%',
                        helperText: 'Boşsa personelin oranı',
                        errorText: _errors['commission'],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (_p != null) ...[
                    _switch(
                      'Satışta',
                      _active,
                      (v) => setState(() => _active = v),
                    ),
                    Divider(height: 1, color: r.cizgi),
                  ],
                  _switch(
                    'Bütün şubelerde kullanılabilir',
                    _allBranches,
                    (v) => setState(() => _allBranches = v),
                  ),
                  Divider(height: 1, color: r.cizgi),
                  _switch(
                    'Başka müşteriye devredilebilir',
                    _transferable,
                    (v) => setState(() => _transferable = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            hint(
              'Açıksa kalan seanslar müşteri kartından aynı işletmedeki başka '
              'bir müşteriye devredilebilir.',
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
            etiket: _p == null ? 'Paketi oluştur' : 'Kaydet',
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _submit,
          ),
        ),
      ),
    );
  }

  Future<void> _pickValidity() async {
    final picked = await pickChoice<int>(
      context,
      title: 'Geçerlilik',
      choices: withCurrent(
        [for (final (d, _) in validityOptions) d],
        _validityDays,
        validityLabel,
      ),
      selected: _validityDays,
    );
    if (picked != null) {
      setState(() => _validityDays = picked);
    }
  }

  Widget _switch(String title, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        title: Text(
          title,
          style: OmvilaYazi.govdeGuclu.copyWith(
            color: context.omvilaRenkler.metin,
          ),
        ),
        value: value,
        thumbIcon: switchThumbIcon,
        onChanged: onChanged,
      );

  Widget _contents(BuildContext context, Text Function(String) hint) {
    final r = context.omvilaRenkler;
    final error = _errors['items'];
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('İçerik', style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin)),
          hint(
            'Bir pakette birden fazla hizmet olabilir; kalan seans hizmet '
            'başına izlenir.',
          ),
          for (final (i, l) in _lines.indexed) ...[
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Divider(height: 1, color: r.cizgi),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Row(
              spacing: OmvilaBosluk.bosluk2,
              children: [
                Expanded(
                  child: Text(
                    l.serviceName,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                ),
                SizedBox(
                  width: 64,
                  child: Semantics(
                    label: '${l.serviceName} seans sayısı',
                    child: TextField(
                      controller: l.sessions,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: OmvilaBosluk.bosluk3,
                        ),
                      ),
                    ),
                  ),
                ),
                hint('seans'),
                IconButton(
                  tooltip: 'Kaldır: ${l.serviceName}',
                  onPressed: () => setState(() {
                    _lines.removeAt(i).sessions.dispose();
                  }),
                  icon: Icon(LucideIcons.x, size: 20, color: r.metin),
                ),
              ],
            ),
          ],
          if (_lines.length < _maxItems)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addService,
                icon: const Icon(LucideIcons.plus, size: 20),
                label: const Text('Hizmet ekle'),
              ),
            ),
          if (error != null)
            Text(error, style: OmvilaYazi.aciklama.copyWith(color: r.hata)),
        ],
      ),
    );
  }
}
