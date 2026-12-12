import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Seçeneklerden biri: değer ve etiket.
typedef Choice<T> = ({T value, String label});

/// Seçenek listesi (Randevu kuralları, Kapora ve IBAN): başlık, radyo
/// satırları; dokununca seçilen değerle kapanır.
class ChoiceSheet<T> extends StatelessWidget {
  /// Alt sayfa.
  const new({
    required this.title,
    required this.choices,
    required this.selected,
    super.key,
  });

  /// Başlık ("Yanıt süresi").
  final String title;

  /// Seçenekler.
  final List<Choice<T>> choices;

  /// Mevcut değer.
  final T selected;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(title, style: OmvilaYazi.baslik1.copyWith(color: r.metin)),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: RadioGroup<T>(
            groupValue: selected,
            onChanged: (v) => Navigator.of(context).pop(v),
            child: Column(
              children: [
                for (final (i, c) in choices.indexed) ...[
                  if (i > 0) Divider(height: 1, color: r.cizgi),
                  RadioListTile<T>(
                    value: c.value,
                    controlAffinity: ListTileControlAffinity.trailing,
                    title: Text(
                      c.label,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Seçenek listesini açar; vazgeçilirse null.
Future<T?> pickChoice<T>(
  BuildContext context, {
  required String title,
  required List<Choice<T>> choices,
  required T selected,
}) => showOmvilaSheet<T>(
  context,
  builder: (_) =>
      ChoiceSheet<T>(title: title, choices: choices, selected: selected),
);

/// Kayıtlı değer seçeneklerde yoksa onu da sıraya ekler (panelle aynı).
List<Choice<int>> withCurrent(
  List<int> values,
  int current,
  String Function(int) label,
) => [
  for (final v in {...values, current}.toList()..sort())
    (value: v, label: label(v)),
];

/// Kart içinde açma/kapama satırı.
class SwitchRow extends StatelessWidget {
  /// Satır.
  const new({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Başlık.
  final String title;

  /// Açıklama.
  final String subtitle;

  /// Açık mı.
  final bool value;

  /// Değişince.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return SwitchListTile(
      title: Text(title, style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin)),
      subtitle: Text(
        subtitle,
        style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
      ),
      value: value,
      thumbIcon: switchThumbIcon,
      onChanged: onChanged,
    );
  }
}

/// Satırları çizgiyle ayıran kart.
class RowsCard extends StatelessWidget {
  /// Kart.
  const new({required this.rows, super.key});

  /// Satırlar.
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return SurfaceCard(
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
  }
}
