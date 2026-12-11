import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/industries.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Hazır liste (HizmetSablon): işletme türünün sık eklenen hizmetleri. Seçili
/// ve fiyatı girilen hizmetler eklenir; fiyatı boş olan eklenmez.
class ServiceTemplatesScreen extends ConsumerStatefulWidget {
  /// Hazır liste.
  const new({super.key});

  @override
  ConsumerState<ServiceTemplatesScreen> createState() => _TemplatesState();
}

class _TemplatesState extends ConsumerState<ServiceTemplatesScreen> {
  final String _idempotencyKey = newIdempotencyKey();
  final _prices = <String, TextEditingController>{};
  Set<String>? _selected;
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _prices.values) {
      c.dispose();
    }

    super.dispose();
  }

  TextEditingController _price(String id) =>
      _prices.putIfAbsent(id, TextEditingController.new);

  /// null: boş; -1: geçersiz.
  int? _amount(String id) {
    final text = _price(id).text.trim();
    if (text.isEmpty) {
      return null;
    }

    final amount = parseMoneyInput(text);
    return amount == null || amount <= 0 ? -1 : amount;
  }

  List<TemplatePick> _picks(List<ServiceTemplate> items) => [
    for (final t in items)
      if (_selected!.contains(t.id) && (_amount(t.id) ?? 0) > 0)
        (templateId: t.id, priceMinor: _amount(t.id)!),
  ];

  Future<void> _submit(List<ServiceTemplate> items) async {
    setState(() => _submitted = true);
    final invalid = items.any(
      (t) => _selected!.contains(t.id) && _amount(t.id) == -1,
    );
    final picks = _picks(items);
    if (invalid || picks.isEmpty) {
      return;
    }

    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final added = await ref
          .read(catalogActionsProvider)
          .addFromTemplates(picks, _idempotencyKey);
      router.pop();
      messenger.showSnackBar(SnackBar(content: Text('$added hizmet eklendi')));
    } on ApiProblem catch (e) {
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
    final async = ref.watch(templatesProvider);
    final data = async.value;
    if (data != null) {
      _selected ??= {for (final t in data.items) t.id};
    }

    final selected = _selected;
    final picks = data == null ? const <TemplatePick>[] : _picks(data.items);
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
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Kapat',
                onPressed: () => context.pop(),
                style: IconButton.styleFrom(
                  backgroundColor: r.zeminIkincil,
                  foregroundColor: r.metin,
                ),
                icon: const Icon(LucideIcons.x, size: 20),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Semantics(
              header: true,
              child: Text(
                'Hazır liste',
                style: OmvilaYazi.baslik1.copyWith(color: r.metin),
              ),
            ),
            if (data != null && selected != null)
              ..._body(context, data.industry, data.items, selected)
            else if (async.hasError)
              LoadError(
                title: 'Hazır liste yüklenemedi',
                error: async.error,
                icon: LucideIcons.sparkles,
                onRetry: () => ref.invalidate(templatesProvider),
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
                      '${selected.length} seçili · fiyatı girilen '
                      '${picks.length}',
                      style: OmvilaYazi.aciklama.copyWith(
                        color: r.metinIkincil,
                      ),
                    ),
                    OmvilaButon(
                      etiket: '${picks.length} hizmeti ekle',
                      tamGenislik: true,
                      yukleniyor: _saving,
                      onPressed: _saving || picks.isEmpty
                          ? null
                          : () => _submit(data.items),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    IndustryCode industry,
    List<ServiceTemplate> items,
    Set<String> selected,
  ) {
    final r = context.omvilaRenkler;
    final label = industryLabels[industry];
    final categories = {for (final t in items) t.categoryName}.toList();
    return [
      const SizedBox(height: OmvilaBosluk.bosluk1),
      Text(
        '${label == null ? 'İşletmeniz' : '$label için'} sık eklenen '
        'hizmetler. Fiyatı boş bıraktığınız hizmet eklenmez; sonra '
        'girebilirsiniz.',
        style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
      ),
      for (final category in categories) ...[
        const SizedBox(height: OmvilaBosluk.bosluk5),
        SectionHeader(category),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (n, t)
                  in items
                      .where((t) => t.categoryName == category)
                      .indexed) ...[
                if (n > 0) Divider(height: 1, color: r.cizgi),
                _row(context, t, selected.contains(t.id)),
              ],
            ],
          ),
        ),
      ],
    ];
  }

  Widget _row(BuildContext context, ServiceTemplate t, bool checked) {
    final r = context.omvilaRenkler;
    final error = _submitted && checked && _amount(t.id) == -1
        ? 'Fiyatı kontrol edin.'
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OmvilaBosluk.bosluk2,
        OmvilaBosluk.bosluk3,
        OmvilaBosluk.bosluk4,
        OmvilaBosluk.bosluk3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: checked,
            semanticLabel: t.name,
            onChanged: (value) => setState(
              () => value ?? false
                  ? _selected!.add(t.id)
                  : _selected!.remove(t.id),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.name,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    formatDuration(t.defaultDurationMinutes),
                    style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 112,
            child: TextField(
              controller: _price(t.id),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.end,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Fiyat',
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(
                    left: OmvilaBosluk.bosluk3,
                    right: OmvilaBosluk.bosluk2,
                  ),
                  child: Text(
                    '₺',
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(),
                errorText: error,
                errorMaxLines: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
