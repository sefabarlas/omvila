import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/branches/data/branch_repository.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/setup/presentation/business_info_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Şube ekle (SubeEkle, SubeEkleSinir; #492, `settings.manage`): ad, adres,
/// ilçe, il, telefon; çalışma saatleri ve şube fiyatları seçili şubeden
/// kopyalanır veya sonra girilir (bağ tutulmaz). Plan sınırında (403
/// `planLimit`) uyarı şeridi çıkar, buton pasifleşir. Eklenen şube seçilir.
class BranchNewScreen extends ConsumerStatefulWidget {
  /// Şube ekle. [limitReached] yalnız golden için (SubeEkleSinir).
  const new({@visibleForTesting this.limitReached = false, super.key});

  /// Plan sınırı şeridiyle açılır.
  final bool limitReached;

  @override
  ConsumerState<BranchNewScreen> createState() => _BranchNewState();
}

class _BranchNewState extends ConsumerState<BranchNewScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _district = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final String _key = newIdempotencyKey();
  bool _copyHours = true;
  bool _copyPrices = true;
  bool _submitted = false;
  bool _saving = false;
  late bool _limitReached = widget.limitReached;

  @override
  void dispose() {
    for (final c in [_name, _address, _district, _city, _phone]) {
      c.dispose();
    }

    super.dispose();
  }

  String? _required(TextEditingController c, String message, [int min = 1]) =>
      _submitted && c.text.trim().length < min ? message : null;

  String? get _phoneError => _submitted && branchPhoneInput(_phone.text) == ''
      ? 'Telefon numarasını kontrol edin.'
      : null;

  bool get _valid =>
      _name.text.trim().length >= 2 &&
      _address.text.trim().isNotEmpty &&
      _district.text.trim().isNotEmpty &&
      _city.text.trim().isNotEmpty &&
      branchPhoneInput(_phone.text) != '';

  Future<void> _save(String sourceId) async {
    setState(() => _submitted = true);
    if (!_valid) {
      return;
    }

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final branch = await ref.read(createBranchProvider)((
        name: _name.text.trim(),
        addressLine: _address.text.trim(),
        district: _district.text.trim(),
        city: _city.text.trim(),
        phone: branchPhoneInput(_phone.text),
        copyWorkingHoursFromBranchId: _copyHours ? sourceId : null,
        copyServicePricesFromBranchId: _copyPrices ? sourceId : null,
      ), _key);
      if (!mounted) {
        return;
      }

      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('${branch.name} şubesi eklendi')),
      );
    } on ApiProblem catch (e) {
      if (!mounted) {
        return;
      }

      if (isPlanLimit(e)) {
        setState(() => _limitReached = true);
        return;
      }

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
    final source = ref.watch(currentBranchProvider);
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
            const ScreenTitle(title: 'Şube ekle', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Yeni şubenin takvimi, kasası ve stoğu ayrı tutulur.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            if (source == null) const Loading() else ..._form(source.name),
          ],
        ),
      ),
      bottomNavigationBar: source == null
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
                child: OmvilaButon(
                  etiket: 'Şubeyi ekle',
                  tamGenislik: true,
                  yukleniyor: _saving,
                  onPressed: _saving || _limitReached
                      ? null
                      : () => _save(source.id),
                ),
              ),
            ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    String? error,
    String? helper,
  }) => LabeledField(
    label: label,
    child: TextField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        errorText: error,
        errorMaxLines: 2,
        helperText: helper,
        helperMaxLines: 2,
      ),
    ),
  );

  List<Widget> _form(String source) {
    const gap = SizedBox(height: OmvilaBosluk.bosluk4);
    final from = withAblative(source) ?? '$source şubesinden';
    return [
      _field(
        'Şube adı',
        _name,
        error: _required(_name, 'Şube adı en az 2 harf olmalı.', 2),
      ),
      gap,
      _field(
        'Adres',
        _address,
        error: _required(_address, 'Adresi girin.'),
        helper: 'Müşteri yol tarifini bu adresten alır',
      ),
      gap,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: _field(
              'İlçe',
              _district,
              error: _required(_district, 'İlçeyi girin.'),
            ),
          ),
          Expanded(
            child: _field('İl', _city, error: _required(_city, 'İli girin.')),
          ),
        ],
      ),
      gap,
      LabeledField(
        label: 'Şube telefonu',
        child: TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d ]')),
          ],
          onChanged: (_) => setState(() {}),
          decoration: phoneDecoration(
            context,
            hintText: '212 330 40 40',
            errorText: _phoneError,
          ),
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk6),
      const SectionHeader('Çalışma saatleri'),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      _CopyChoice(
        value: _copyHours,
        onChanged: (v) => setState(() => _copyHours = v),
        copyLabel: '$source saatleriyle aynı',
        copyHint: "Sonra Menü › Çalışma saatleri'nden değiştirebilirsiniz",
        laterLabel: 'Sonra gireceğim',
        laterHint: "Saatleri Menü › Çalışma saatleri'nden girersiniz",
      ),
      const SizedBox(height: OmvilaBosluk.bosluk6),
      const SectionHeader('Hizmet ve fiyatlar'),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      _CopyChoice(
        value: _copyPrices,
        onChanged: (v) => setState(() => _copyPrices = v),
        copyLabel: '$from kopyala',
        copyHint: '$source şube fiyatları yeni şubeye kopyalanır',
        laterLabel: 'Fiyatları sonra gireceğim',
      ),
      if (_limitReached) ...[
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const _PlanLimitBanner(),
      ],
    ];
  }
}

/// İki seçenekli kart: kopyala / sonra gir.
class _CopyChoice extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.copyLabel,
    required this.copyHint,
    required this.laterLabel,
    this.laterHint,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String copyLabel;
  final String copyHint;
  final String laterLabel;
  final String? laterHint;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    Widget tile(bool v, String label, String? hint) => RadioListTile<bool>(
      value: v,
      title: Text(label, style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin)),
      subtitle: hint == null
          ? null
          : Text(
              hint,
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
    );
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: RadioGroup<bool>(
        groupValue: value,
        onChanged: (v) => onChanged(v ?? value),
        child: Column(
          children: [
            tile(true, copyLabel, copyHint),
            Divider(height: 1, color: r.cizgi),
            tile(false, laterLabel, laterHint),
          ],
        ),
      ),
    );
  }
}

/// SubeEkleSinir: plan şube sınırında. Uygulamada abonelik değiştirilmez
/// (mağaza R2); salon paneline bağlantı verilmez.
class _PlanLimitBanner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final style = OmvilaYazi.ikincil.copyWith(color: r.metin);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
        decoration: BoxDecoration(
          color: r.uyariZemin,
          borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(LucideIcons.triangleAlert, size: 18, color: r.uyari),
            ),
            const SizedBox(width: OmvilaBosluk.bosluk3),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Planınızın şube sınırına ulaştınız. ',
                      style: style.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(
                      text:
                          'Yeni şube için planınızı yükseltmeniz gerekir. '
                          'Kontör ve abonelik salon panelinden yönetilir.',
                    ),
                  ],
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
