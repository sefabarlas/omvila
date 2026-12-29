import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/industries.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "45 dk · 450 ₺ · Saç"; fiyat 0 ise "fiyat salonda".
String serviceDetail(Service s, String? category) {
  final price = s.price.amountMinor == 0
      ? 'fiyat salonda'
      : formatPrice(
          s.price.amountMinor,
          display: s.priceDisplay == ServicePriceDisplayEnum.startingFrom
              ? PriceDisplay.startingFrom
              : PriceDisplay.fixed,
        );
  return [formatDuration(s.durationMinutes), price, ?category].join(' · ');
}

/// Satır rozetleri: "Aşamalı", "Kapora %30", "Kapora 300 ₺", "Online kapalı".
List<(String, TagTone)> serviceTags(Service s) {
  final deposit = s.deposit;
  final amount = deposit.amount;
  final percent = deposit.percent;
  return [
    if (s.stages.isNotEmpty) ('Aşamalı', TagTone.marka),
    if (deposit.mode == DepositRuleModeEnum.always)
      (
        amount != null
            ? 'Kapora ${formatMoney(amount.amountMinor)}'
            : percent != null
            ? 'Kapora %${percent.round()}'
            : 'Kapora',
        TagTone.uyari,
      ),
    if (!s.isOnlineBookable) ('Online kapalı', TagTone.notr),
  ];
}

/// Hizmetler (Hizmetler, HizmetlerBos, Dilim 10): seçili şubenin fiyatlarıyla
/// liste, kategori süzgeci, kategori ekleme; boşsa hazır liste daveti. Pasif
/// hizmetler "Pasif · N" süzgecinde (HizmetlerPasif, B8).
class ServicesScreen extends ConsumerStatefulWidget {
  /// Hizmetler.
  const new({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesState();
}

class _ServicesState extends ConsumerState<ServicesScreen> {
  String? _category;
  bool _showInactive = false;
  String? _activating;

  void _select({String? category, bool inactive = false}) => setState(() {
    _category = category;
    _showInactive = inactive;
  });

  Future<void> _activate(Service service) async {
    setState(() => _activating = service.id);
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      await ref
          .read(catalogActionsProvider)
          .setServiceActive(service.id, active: true);
      message = '${service.name} etkinleştirildi';
    } on ApiProblem catch (e) {
      message = e.errors['name']?.firstOrNull == 'already_exists'
          ? 'Bu adda bir hizmet zaten var.'
          : e.status == 412
          ? staleRecordMessage
          : errorMessage(e.code);
    }

    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (mounted) {
      setState(() => _activating = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(catalogServicesProvider);
    final data = async.value;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(catalogServicesProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              const ScreenTitle(title: 'Hizmetler', showBack: true),
              if (data != null)
                ...data.services.isEmpty && data.inactive.isEmpty
                    ? _empty(context, data)
                    : _list(context, data)
              else if (async.hasError)
                LoadError(
                  title: 'Hizmetler yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.tag,
                  onRetry: () => ref.invalidate(catalogServicesProvider),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _subtitle(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk1),
    child: Text(
      text,
      style: OmvilaYazi.govde.copyWith(
        color: context.omvilaRenkler.metinIkincil,
      ),
    ),
  );

  List<Widget> _empty(BuildContext context, ServicesData data) {
    final industry = ref.watch(brandIndustryProvider).value;
    final label = industry == null ? null : industryLabels[industry];
    return [
      _subtitle(context, data.branchName),
      const SizedBox(height: OmvilaBosluk.bosluk8),
      OmvilaBosDurum(
        ikon: LucideIcons.tag,
        baslik: 'Henüz hizmet yok',
        aciklama:
            'Hizmetleriniz rezervasyon sayfasında ve yeni randevuda görünür. '
            '${label == null ? 'Türünüz' : '$label için'} hazır bir liste '
            'önerdik; süre ve fiyatları sonra değiştirebilirsiniz.',
      ),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      OmvilaButon(
        etiket: 'Hazır listeden seç',
        ikon: LucideIcons.sparkles,
        tamGenislik: true,
        onPressed: () => context.push(Routes.serviceTemplates),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      OmvilaButon(
        etiket: 'Kendim ekleyeyim',
        tur: OmvilaButonTuru.ikincil,
        tamGenislik: true,
        onPressed: () => context.push(Routes.serviceNew),
      ),
    ];
  }

  List<Widget> _list(BuildContext context, ServicesData data) {
    final names = {for (final c in data.categories) c.id: c.name};
    final showInactive = _showInactive && data.inactive.isNotEmpty;
    final selected = _category;
    final shown = [
      for (final s in data.services)
        if (selected == null || s.categoryId == selected) s,
    ];
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: _subtitle(
              context,
              '${data.services.length} hizmet · '
              '${data.categories.length} kategori'
              ' · ${data.branchName} fiyatları',
            ),
          ),
          FilledButton.icon(
            onPressed: () => context.push(Routes.serviceNew),
            style: FilledButton.styleFrom(
              backgroundColor: context.omvilaRenkler.metin,
              foregroundColor: context.omvilaRenkler.zemin,
              minimumSize: const Size(0, 44),
            ),
            icon: const Icon(LucideIcons.plus, size: 20),
            label: const Text('Hizmet'),
          ),
        ],
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      Wrap(
        spacing: OmvilaBosluk.bosluk2,
        runSpacing: OmvilaBosluk.bosluk2,
        children: [
          SelectChip(
            label: 'Tümü',
            selected: !showInactive && selected == null,
            onTap: _select,
          ),
          for (final c in data.categories)
            SelectChip(
              label: c.name,
              selected: !showInactive && selected == c.id,
              onTap: () => _select(category: c.id),
            ),
          if (data.inactive.isNotEmpty)
            SelectChip(
              label: 'Pasif · ${data.inactive.length}',
              selected: showInactive,
              onTap: () => _select(inactive: true),
            ),
        ],
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      if (showInactive)
        ..._inactive(context, data, names)
      else
        ..._active(context, shown, names),
    ];
  }

  List<Widget> _inactive(
    BuildContext context,
    ServicesData data,
    Map<String, String> names,
  ) => [
    for (final s in data.inactive) ...[
      _InactiveCard(
        service: s,
        category: names[s.categoryId],
        saving: _activating == s.id,
        onActivate: _activating == null ? () => _activate(s) : null,
      ),
      const SizedBox(height: OmvilaBosluk.bosluk2),
    ],
    Text(
      'Pasif hizmet yeni randevuda ve rezervasyon sayfasında görünmez. '
      'Geçmiş randevular, tahsilat ve primler değişmez.',
      style: OmvilaYazi.ikincil.copyWith(
        color: context.omvilaRenkler.metinIkincil,
      ),
    ),
  ];

  List<Widget> _active(
    BuildContext context,
    List<Service> shown,
    Map<String, String> names,
  ) => [
    for (final s in shown) ...[
      _ServiceCard(service: s, category: names[s.categoryId]),
      const SizedBox(height: OmvilaBosluk.bosluk2),
    ],
    const SizedBox(height: OmvilaBosluk.bosluk2),
    OmvilaButon(
      etiket: 'Kategori ekle',
      ikon: LucideIcons.plus,
      tur: OmvilaButonTuru.ikincil,
      tamGenislik: true,
      onPressed: () =>
          showOmvilaSheet<void>(context, builder: (_) => const CategorySheet()),
    ),
  ];
}

/// Pasif hizmet satırı: ad, ayrıntı ve Etkinleştir.
class _InactiveCard extends StatelessWidget {
  const new({
    required this.service,
    required this.category,
    required this.saving,
    required this.onActivate,
  });

  final Service service;
  final String? category;
  final bool saving;
  final VoidCallback? onActivate;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return SurfaceCard(
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  serviceDetail(service, category),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Semantics(
            label: '${service.name} hizmetini etkinleştir',
            button: true,
            enabled: onActivate != null,
            onTap: onActivate,
            excludeSemantics: true,
            child: OmvilaButon(
              etiket: 'Etkinleştir',
              tur: OmvilaButonTuru.ikincil,
              boyut: OmvilaButonBoyutu.sm,
              yukleniyor: saving,
              onPressed: onActivate,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const new({required this.service, required this.category});

  final Service service;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final tags = serviceTags(service);
    return SurfaceCard(
      onTap: () => context.push(Routes.serviceEdit(service.id)),
      child: Row(
        children: [
          Expanded(child: _body(r, tags)),
          Icon(LucideIcons.chevronRight, size: 20, color: r.metinIkincil),
        ],
      ),
    );
  }

  Widget _body(OmvilaRenkler r, List<(String, TagTone)> tags) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(service.name, style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin)),
      Text(
        serviceDetail(service, category),
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
      if (tags.isNotEmpty) ...[
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Wrap(
          spacing: OmvilaBosluk.bosluk2,
          runSpacing: OmvilaBosluk.bosluk1,
          children: [
            for (final (label, tone) in tags) TagPill(label, tone: tone),
          ],
        ),
      ],
    ],
  );
}

/// Kategori ekle (KategoriEkle).
class CategorySheet extends ConsumerStatefulWidget {
  /// Kategori ekle.
  const new({super.key});

  @override
  ConsumerState<CategorySheet> createState() => _CategoryState();
}

class _CategoryState extends ConsumerState<CategorySheet> {
  final _name = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Kategori adını girin.');
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(catalogActionsProvider).addCategory(name);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Kategori eklendi')));
    } on ApiProblem catch (e) {
      if (!mounted) {
        return;
      }

      setState(
        () => _error = e.status == 409
            ? 'Bu adda bir kategori zaten var.'
            : errorMessage(e.code),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(
          'Kategori ekle',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        LabeledField(
          label: 'Kategori adı',
          child: TextField(
            controller: _name,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Tırnak',
              counterText: '',
              helperText:
                  'Rezervasyon sayfasında hizmetler bu başlıklarla gruplanır',
              helperMaxLines: 2,
              errorText: _error,
              errorMaxLines: 2,
            ),
          ),
        ),
        OmvilaButon(
          etiket: 'Kategoriyi ekle',
          tamGenislik: true,
          yukleniyor: _saving,
          onPressed: _saving ? null : _submit,
        ),
      ],
    );
  }
}
