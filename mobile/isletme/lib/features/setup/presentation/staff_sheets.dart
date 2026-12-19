import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/staff_form.dart';
import 'package:omvila_isletme/features/setup/presentation/services_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kart içinde seçim satırı: başlık, açıklama, sağda değer ve ok
/// (PersonelEkle, PersonelDetay).
class PickRow extends StatelessWidget {
  /// Satır.
  const new({
    required this.title,
    required this.subtitle,
    this.value,
    this.marker,
    this.onTap,
    super.key,
  });

  /// Başlık.
  final String title;

  /// Açıklama.
  final String subtitle;

  /// Sağdaki değer.
  final String? value;

  /// Değerin yerine sağda gösterilen işaret (renk noktası).
  final Widget? marker;

  /// Dokunma; null ise ok çizilmez.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final value = this.value;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OmvilaBosluk.bosluk4,
          vertical: OmvilaBosluk.bosluk3,
        ),
        child: Row(
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    subtitle,
                    style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
            ?marker,
            if (value != null)
              Text(
                value,
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
            if (onTap != null)
              Icon(LucideIcons.chevronRight, size: 20, color: r.metinIkincil),
          ],
        ),
      ),
    );
  }
}

/// "90 dk", "3 sa 30 dk (özel)".
String staffServiceDuration(Service s, ServiceOverride? o) {
  final custom = o?.durationMinutes;
  return custom == null
      ? formatDuration(s.durationMinutes)
      : '${formatDuration(custom)} (özel)';
}

/// Verdiği hizmetler listesi (PersonelEkle, PersonelHizmetler): onay kutusu
/// seçer, satır kişiye özel ayarı açar.
class StaffServiceList extends StatelessWidget {
  /// Liste.
  const new({
    required this.services,
    required this.selected,
    required this.onToggle,
    required this.onEdit,
    this.showChevron = false,
    super.key,
  });

  /// Şubenin hizmetleri.
  final List<Service> services;

  /// Seçili hizmetler ve özel ayarları.
  final Map<String, ServiceOverride> selected;

  /// Onay kutusu.
  final ValueChanged<Service> onToggle;

  /// Satıra dokunma.
  final ValueChanged<Service> onEdit;

  /// Satır sonunda ok (PersonelHizmetler).
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, s) in services.indexed) ...[
            if (i > 0) Divider(height: 1, color: r.cizgi),
            InkWell(
              onTap: () => onEdit(s),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                ),
                child: Row(
                  spacing: OmvilaBosluk.bosluk2,
                  children: [
                    Checkbox(
                      value: selected.containsKey(s.id),
                      semanticLabel: s.name,
                      onChanged: (_) => onToggle(s),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: OmvilaYazi.govdeGuclu.copyWith(
                              color: r.metin,
                            ),
                          ),
                          Text(
                            staffServiceDuration(s, selected[s.id]),
                            style: OmvilaYazi.aciklama.copyWith(
                              color: r.metinIkincil,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected[s.id]?.surchargeMinor case final surcharge?)
                      Text(
                        '+${formatMoney(surcharge)}',
                        style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                      ),
                    if (showChevron)
                      Icon(
                        LucideIcons.chevronRight,
                        size: 20,
                        color: r.metinIkincil,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Hizmete özel ayar (PersonelHizmetAyar): süre ve ek ücret. Kaydedince ayar,
/// "Özel ayarı kaldır" ile iki alanı boş ayar döner.
class StaffServiceSheet extends StatefulWidget {
  /// Alt sayfa.
  const new({
    required this.service,
    required this.personName,
    this.initial,
    super.key,
  });

  /// Hizmet.
  final Service service;

  /// Kişinin adı (başlıkta; boşsa yalnız hizmet).
  final String personName;

  /// Mevcut ayar.
  final ServiceOverride? initial;

  @override
  State<StaffServiceSheet> createState() => _StaffServiceState();
}

class _StaffServiceState extends State<StaffServiceSheet> {
  late final _duration = TextEditingController(
    text: widget.initial?.durationMinutes?.toString() ?? '',
  );
  late final _surcharge = TextEditingController(
    text: switch (widget.initial?.surchargeMinor) {
      final m? => moneyInputValue(m),
      null => '',
    },
  );
  String? _durationError;
  String? _surchargeError;

  @override
  void dispose() {
    _duration.dispose();
    _surcharge.dispose();
    super.dispose();
  }

  void _save() {
    final durationText = _duration.text.trim();
    final surchargeText = _surcharge.text.trim();
    final duration = int.tryParse(durationText);
    final surcharge = parseMoneyInput(surchargeText);
    setState(() {
      _durationError =
          durationText.isNotEmpty &&
              (duration == null || duration < 5 || duration > 720)
          ? 'Süre 5 ile 720 dakika arasında olmalı.'
          : null;
      _surchargeError = surchargeText.isNotEmpty && surcharge == null
          ? 'Ek ücreti girin: 300 veya 85,50 gibi.'
          : null;
    });
    if (_durationError != null || _surchargeError != null) {
      return;
    }

    Navigator.of(context).pop<ServiceOverride>((
      durationMinutes: durationText.isEmpty ? null : duration,
      surchargeMinor: surcharge == 0 ? null : surcharge,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final s = widget.service;
    final name = widget.personName.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: OmvilaBosluk.bosluk1,
          children: [
            Text(
              name.isEmpty ? s.name : '${s.name} · $name',
              style: OmvilaYazi.baslik1.copyWith(color: r.metin),
            ),
            Text(
              'Hizmetin süresi ${formatDuration(s.durationMinutes)}, '
              'fiyatı ${serviceDetail(s, null).split(' · ').last}. Boş '
              'bırakırsanız hizmetinki geçerli olur.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
          ],
        ),
        LabeledField(
          label: 'Bu kişide süre',
          child: TextField(
            controller: _duration,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '${s.durationMinutes}',
              suffixText: 'dk',
              errorText: _durationError,
              errorMaxLines: 2,
            ),
          ),
        ),
        LabeledField(
          label: 'Ek ücret',
          child: TextField(
            controller: _surcharge,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: moneyDecoration(
              context,
              helperText: 'Bu kişiyi seçen müşteri fiyata ek olarak öder',
              errorText: _surchargeError,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: OmvilaBosluk.bosluk2,
          children: [
            OmvilaButon(etiket: 'Kaydet', tamGenislik: true, onPressed: _save),
            if (widget.initial
                case ServiceOverride(
                  :final durationMinutes,
                  :final surchargeMinor,
                )
                when durationMinutes != null || surchargeMinor != null)
              OmvilaButon(
                etiket: 'Özel ayarı kaldır',
                tur: OmvilaButonTuru.hayalet,
                tamGenislik: true,
                onPressed: () => Navigator.of(context).pop<ServiceOverride>((
                  durationMinutes: null,
                  surchargeMinor: null,
                )),
              ),
          ],
        ),
      ],
    );
  }
}

/// Prim alt sayfası.
class CommissionSheet extends StatefulWidget {
  /// Alt sayfa.
  const new({required this.personName, required this.initial, super.key});

  /// Kişinin adı (başlıkta).
  final String personName;

  /// Mevcut primler.
  final Commission initial;

  @override
  State<CommissionSheet> createState() => _CommissionState();
}

class _CommissionState extends State<CommissionSheet> {
  late final _service = TextEditingController(
    text: _text(widget.initial.service),
  );
  late final _sale = TextEditingController(text: _text(widget.initial.sale));
  String? _serviceError;
  String? _saleError;

  static String _text(num value) =>
      value == 0 ? '' : formatPercentValue(value).substring(1);

  @override
  void dispose() {
    _service.dispose();
    _sale.dispose();
    super.dispose();
  }

  num? _parse(String text, void Function(String?) setError) {
    try {
      setError(null);
      return parsePercentInput(text) ?? 0;
    } on FormatException catch (e) {
      setError(e.message);
      return null;
    }
  }

  void _save() {
    String? serviceError;
    String? saleError;
    final service = _parse(_service.text, (e) => serviceError = e);
    final sale = _parse(_sale.text, (e) => saleError = e);
    setState(() {
      _serviceError = serviceError;
      _saleError = saleError;
    });
    if (service != null && sale != null) {
      Navigator.of(context).pop<Commission>((service: service, sale: sale));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final name = widget.personName.trim();
    InputDecoration percent(String helper, String? error) => moneyDecoration(
      context,
      symbol: '%',
      hintText: '0',
      helperText: helper,
      errorText: error,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(
          name.isEmpty ? 'Prim' : 'Prim · $name',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        LabeledField(
          label: 'Hizmet primi',
          child: TextField(
            controller: _service,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: percent(
              'Tamamlanan randevunun hizmet tutarından',
              _serviceError,
            ),
          ),
        ),
        LabeledField(
          label: 'Satış primi',
          child: TextField(
            controller: _sale,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: percent('Kasada sattığı ürün ve paketten', _saleError),
          ),
        ),
        OmvilaButon(etiket: 'Kaydet', tamGenislik: true, onPressed: _save),
      ],
    );
  }
}

/// Takvim rengi seçimi (PersonelEkle, PersonelBilgi): personel paletinden.
class StaffColorPicker extends StatelessWidget {
  /// Seçici.
  const new({required this.value, required this.onChanged, super.key});

  /// Seçili renk (hex).
  final String value;

  /// Seçim.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Wrap(
      spacing: OmvilaBosluk.bosluk3,
      children: [
        for (final (i, hex) in omvilaPersonelRenkleri.indexed)
          Semantics(
            button: true,
            selected: value == hex,
            label: 'Renk ${i + 1}',
            child: InkResponse(
              onTap: () => onChanged(hex),
              radius: 22,
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: value == hex ? r.metin : Colors.transparent,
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
