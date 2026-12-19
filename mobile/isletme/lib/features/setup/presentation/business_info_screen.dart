import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/industries.dart';
import 'package:omvila_isletme/features/setup/data/business_repository.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "+902164187705" → "216 418 77 05" (alanın "+90" öneki ayrı çizilir).
String nationalPhone(String? e164) {
  if (e164 == null) {
    return '';
  }

  final formatted = formatPhone(e164);
  return formatted.startsWith('0') ? formatted.substring(1) : formatted;
}

/// Yazılan numara → "+902164187705"; boşsa null, 10 hane değilse "".
String? branchPhoneInput(String text) {
  var digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) {
    return null;
  }

  if (digits.startsWith('90') && digits.length == 12) {
    digits = digits.substring(2);
  } else if (digits.startsWith('0')) {
    digits = digits.substring(1);
  }

  return digits.length == 10 ? '+90$digits' : '';
}

/// İşletme bilgileri (IsletmeBilgileri, Dilim 10): marka adı ve türü,
/// seçili şubenin adı, adresi ve telefonu; "Şube ekle" (#492). Değişen
/// kayıt If-Match ile kaydedilir.
class BusinessInfoScreen extends ConsumerStatefulWidget {
  /// İşletme bilgileri.
  const new({super.key});

  @override
  ConsumerState<BusinessInfoScreen> createState() => _BusinessInfoState();
}

class _BusinessInfoState extends ConsumerState<BusinessInfoScreen> {
  final _name = TextEditingController();
  final _branchName = TextEditingController();
  final _address = TextEditingController();
  final _district = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  IndustryCode? _industry;
  BusinessInfo? _loaded;

  /// Sağlayıcıdan forma son doldurulan kayıt. Form yalnız sağlayıcı yeni
  /// sürümlü bir kayıt getirince yeniden doldurulur; kaydetten sonra
  /// önbellekteki eski kayıt formu eski değerlerle ve eski sürümle ezmez.
  BusinessInfo? _seen;
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _branchName, _address, _district, _city, _phone]) {
      c.dispose();
    }

    super.dispose();
  }

  void _fill(BusinessInfo info) {
    _loaded = info;
    _name.text = info.brand.name;
    _industry = info.brand.industryCode;
    _branchName.text = info.branch.name;
    _address.text = info.branch.addressLine;
    _district.text = info.branch.district;
    _city.text = info.branch.city;
    _phone.text = nationalPhone(info.branch.phone);
  }

  String? _required(TextEditingController c, String message, [int min = 1]) =>
      _submitted && c.text.trim().length < min ? message : null;

  String? get _phoneError => _submitted && branchPhoneInput(_phone.text) == ''
      ? 'Telefon numarasını kontrol edin.'
      : null;

  bool get _valid =>
      _name.text.trim().length >= 2 &&
      _branchName.text.trim().length >= 2 &&
      _address.text.trim().isNotEmpty &&
      _district.text.trim().isNotEmpty &&
      _city.text.trim().isNotEmpty &&
      branchPhoneInput(_phone.text) != '';

  Future<void> _save() async {
    final info = _loaded;
    setState(() => _submitted = true);
    if (info == null || !_valid) {
      return;
    }

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await ref.read(saveBusinessInfoProvider)(info, (
        name: _name.text.trim(),
        industryCode: _industry ?? info.brand.industryCode,
        branchName: _branchName.text.trim(),
        addressLine: _address.text.trim(),
        district: _district.text.trim(),
        city: _city.text.trim(),
        phone: branchPhoneInput(_phone.text),
      ));
      if (!mounted) {
        return;
      }

      setState(() => _fill(saved));
      messenger.showSnackBar(const SnackBar(content: Text('Kaydedildi')));
    } on ApiProblem catch (e) {
      if (!mounted) {
        return;
      }

      if (e.status == 412) {
        // Başka oturumda değişti: güncel kayıt okunur.
        setState(() {
          _loaded = null;
          _seen = null;
        });
        ref.invalidate(businessInfoProvider);
        messenger.showSnackBar(
          const SnackBar(content: Text(staleRecordMessage)),
        );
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
    final async = ref.watch(businessInfoProvider);
    final value = async.value;
    // Yeniden okunurken önbellekteki eski kayıt beklenir; yeni sürüm gelince
    // form güncellenir (412 sonrası ya da oturum yenilenince).
    if (value != null &&
        !async.isLoading &&
        (value.branch.version != _seen?.branch.version ||
            value.brand.version != _seen?.brand.version)) {
      _seen = value;
      _fill(value);
    }

    final info = _loaded;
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
            const ScreenTitle(title: 'İşletme bilgileri', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Rezervasyon sayfanızda ve mesajlarda görünür.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            if (info != null)
              ..._form(context, info)
            else if (async.hasError)
              LoadError(
                title: 'İşletme bilgileri yüklenemedi',
                error: async.error,
                icon: LucideIcons.store,
                onRetry: () => ref.invalidate(businessInfoProvider),
              )
            else
              const Loading(),
          ],
        ),
      ),
      bottomNavigationBar: info == null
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
                  etiket: 'Kaydet',
                  tamGenislik: true,
                  yukleniyor: _saving,
                  onPressed: _saving ? null : _save,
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
    TextInputType? keyboard,
    InputDecoration? decoration,
  }) => LabeledField(
    label: label,
    child: TextField(
      controller: controller,
      keyboardType: keyboard,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      onChanged: (_) => setState(() {}),
      decoration: (decoration ?? const InputDecoration()).copyWith(
        errorText: error,
        errorMaxLines: 2,
        helperText: helper,
        helperMaxLines: 2,
      ),
    ),
  );

  List<Widget> _form(BuildContext context, BusinessInfo info) {
    final r = context.omvilaRenkler;
    const gap = SizedBox(height: OmvilaBosluk.bosluk4);
    return [
      _field(
        'İşletme adı',
        _name,
        error: _required(_name, 'İşletme adı en az 2 harf olmalı.', 2),
      ),
      gap,
      LabeledField(
        label: 'Ne tür bir işletme?',
        child: Wrap(
          spacing: OmvilaBosluk.bosluk2,
          runSpacing: OmvilaBosluk.bosluk2,
          children: [
            for (final MapEntry(key: code, value: label)
                in industryLabels.entries)
              SelectChip(
                label: label,
                selected: code == _industry,
                onTap: () => setState(() => _industry = code),
              ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk6),
      SectionHeader('${info.branch.name} şubesi'),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      _field(
        'Şube adı',
        _branchName,
        error: _required(_branchName, 'Şube adı en az 2 harf olmalı.', 2),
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
            hintText: '216 418 77 05',
            errorText: _phoneError,
          ),
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      Text(
        "Logo Menü › Ayarlar'da.",
        style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      OmvilaButon(
        etiket: 'Şube ekle',
        ikon: LucideIcons.plus,
        tur: OmvilaButonTuru.ikincil,
        tamGenislik: true,
        onPressed: () => context.push(Routes.branchNew),
      ),
    ];
  }
}
