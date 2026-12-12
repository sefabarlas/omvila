import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Aşama ekle/düzenle (AsamaEkle): ad, süre (5–600 dk), personel boşta.
/// Kaydedilen aşamayla kapanır.
class StageSheet extends StatefulWidget {
  /// Aşama alt sayfası; [initial] verilirse düzenlenir.
  const new({this.initial, super.key});

  /// Düzenlenen aşama.
  final ServiceStage? initial;

  @override
  State<StageSheet> createState() => _StageState();
}

class _StageState extends State<StageSheet> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _minutes = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.durationMinutes}',
  );
  late bool _idle = !(widget.initial?.staffBusy ?? true);
  String? _nameError;
  String? _minutesError;

  @override
  void dispose() {
    _name.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final minutes = int.tryParse(_minutes.text.trim());
    final valid = minutes != null && minutes >= 5 && minutes <= 600;
    setState(() {
      _nameError = name.isEmpty ? 'Aşama adını girin.' : null;
      _minutesError = valid ? null : 'Süre 5 ile 600 dakika arasında olmalı.';
    });
    if (name.isEmpty || !valid) {
      return;
    }

    Navigator.of(context).pop(
      ServiceStage(name: name, durationMinutes: minutes, staffBusy: !_idle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final editing = widget.initial != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(
          editing ? 'Aşamayı düzenle' : 'Aşama ekle',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        LabeledField(
          label: 'Aşama adı',
          child: TextField(
            controller: _name,
            autofocus: !editing,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Bekleme',
              counterText: '',
              errorText: _nameError,
            ),
          ),
        ),
        LabeledField(
          label: 'Süre',
          child: TextField(
            controller: _minutes,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              suffixText: 'dk',
              errorText: _minutesError,
            ),
          ),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            title: Text(
              'Personel boşta',
              style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
            ),
            subtitle: Text(
              'Bu sürede personel başka müşteri alabilir',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
            value: _idle,
            thumbIcon: switchThumbIcon,
            onChanged: (v) => setState(() => _idle = v),
          ),
        ),
        OmvilaButon(
          etiket: editing ? 'Aşamayı kaydet' : 'Aşamayı ekle',
          tamGenislik: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
