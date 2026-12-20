import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/setup/data/rules_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/special_day_sheet.dart'
    show PickerField;
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart'
    show PickRow;
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Önizlemedeki örnek tutar ve kod (panelle aynı; gerçek tutar hizmetten).
const previewAmountMinor = 15000;

/// Önizlemedeki örnek açıklama kodu.
const previewCode = '7K2X';

const _ibanInvalid = 'IBAN’ı kontrol edin: TR ile başlayan 26 karakter olmalı.';
const _ibanRequired = 'IBAN girin: TR ile başlayan 26 karakter.';
const _prefixInvalid = 'Önek 2–5 Latin harfi olmalı: OMV';

/// Kapora istenecek durumların etiketi.
String depositPolicyLabel(BrandSettingsDepositPolicyEnum p) => switch (p) {
  BrandSettingsDepositPolicyEnum.always => 'Her zaman',
  BrandSettingsDepositPolicyEnum.riskyCustomersOnly => 'Riskli müşteride',
  _ => 'Hiçbir zaman',
};

/// Önizlemede dar IBAN: "TR12 … 6789 01".
String previewIban(BankAccount account, String typed) {
  if (typed.trim().isNotEmpty &&
      typed != account.ibanMasked &&
      isValidIban(typed)) {
    final groups = formatIban(typed).split(' ');
    return '${groups.first} … ${groups.skip(groups.length - 2).join(' ')}';
  }

  return account.ibanMasked?.replaceAll('••••', '…') ?? '—';
}

/// Formdaki hatalar.
typedef DepositErrors = ({
  String? holder,
  String? bank,
  String? iban,
  String? prefix,
});

/// Form denetimi (panelle aynı metinler). Kayıtlı IBAN maskeli durursa
/// IBAN gönderilmez ve kayıtlı olan korunur.
DepositErrors validateDeposit(
  BankAccount account, {
  required String holder,
  required String bank,
  required String iban,
  required String prefix,
}) {
  final typed = iban.trim();
  final keeps =
      account.configured && (typed.isEmpty || typed == account.ibanMasked);
  return (
    holder: holder.trim().length < 2
        ? 'Alıcı adını girin: hesap sahibinin adı.'
        : null,
    bank: bank.trim().length < 2 ? 'Banka adını girin.' : null,
    iban: keeps
        ? null
        : typed.isEmpty
        ? _ibanRequired
        : isValidIban(typed)
        ? null
        : _ibanInvalid,
    prefix: RegExp(r'^[A-Z]{2,5}$').hasMatch(prefix) ? null : _prefixInvalid,
  );
}

/// Kapora ve IBAN (KaporaIban): kaporanın gideceği hesap, havale süresi ve
/// kapora kuralları. OMVILA ödeme almaz; hesap yalnız müşteriye gösterilir.
class DepositAccountScreen extends ConsumerWidget {
  /// Ekran.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(depositDataProvider);
    final data = async.value;
    if (data != null) {
      return _DepositForm(
        key: ValueKey('${data.account.version}${data.settings.version}'),
        data: data,
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          children: [
            const ScreenTitle(title: 'Kapora ve IBAN', showBack: true),
            if (async.hasError)
              LoadError(
                title: 'Hesap yüklenemedi',
                error: async.error,
                icon: LucideIcons.banknote,
                onRetry: () => ref.invalidate(depositDataProvider),
              )
            else
              const Loading(),
          ],
        ),
      ),
    );
  }
}

class _DepositForm extends ConsumerStatefulWidget {
  const new({required this.data, super.key});

  final DepositData data;

  @override
  ConsumerState<_DepositForm> createState() => _DepositFormState();
}

class _DepositFormState extends ConsumerState<_DepositForm> {
  late final BankAccount _account = widget.data.account;
  late final BrandSettings _settings = widget.data.settings;
  late final _holder = TextEditingController(
    text: _account.accountHolderName ?? '',
  );
  late final _bank = TextEditingController(text: _account.bankName ?? '');
  late final _iban = TextEditingController(text: _account.ibanMasked ?? '');
  late final _ibanFocus = FocusNode()..addListener(_ibanFocusChanged);
  late final _prefix = TextEditingController(text: _account.transferCodePrefix);
  late int _window = int.parse(_account.transferWindowMinutes.value);
  late BrandSettingsDepositPolicyEnum _policy = _settings.depositPolicy;
  late int _risky = _settings.riskyCustomerNoShowThreshold;
  DepositErrors? _errors;
  bool _saving = false;

  @override
  void dispose() {
    _holder.dispose();
    _bank.dispose();
    _iban.dispose();
    _ibanFocus.dispose();
    _prefix.dispose();
    super.dispose();
  }

  /// Maskeli kayıtlı IBAN dokununca boşalır ki yeni IBAN yazılıp
  /// yapıştırılabilsin; boş bırakılıp çıkılınca maskeli değer geri gelir
  /// (boş IBAN kayıtlı olanı korur).
  void _ibanFocusChanged() {
    final masked = _account.ibanMasked;
    if (masked == null) {
      return;
    }

    if (_ibanFocus.hasFocus && _iban.text == masked) {
      setState(_iban.clear);
    } else if (!_ibanFocus.hasFocus && _iban.text.trim().isEmpty) {
      setState(() => _iban.text = masked);
    }
  }

  Future<void> _save() async {
    final errors = validateDeposit(
      _account,
      holder: _holder.text,
      bank: _bank.text,
      iban: _iban.text,
      prefix: _prefix.text,
    );
    setState(() => _errors = errors);
    if ([
      errors.holder,
      errors.bank,
      errors.iban,
      errors.prefix,
    ].any((e) => e != null)) {
      return;
    }

    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(rulesActionsProvider);
    final typed = _iban.text.trim();
    try {
      await actions.saveAccount(
        _account,
        BankAccountWrite(
          accountHolderName: _holder.text.trim(),
          bankName: _bank.text.trim(),
          iban: typed.isEmpty || typed == _account.ibanMasked
              ? null
              : normalizeIban(typed),
          transferCodePrefix: _prefix.text,
          transferWindowMinutes: BankAccountWriteTransferWindowMinutesEnum
              .values
              .firstWhere((e) => e.value == '$_window'),
        ),
      );
      if (_policy != _settings.depositPolicy ||
          _risky != _settings.riskyCustomerNoShowThreshold) {
        await actions.saveRules(_settings, (
          requiresApproval: null,
          approvalTimeoutMinutes: null,
          allowStaffSelection: null,
          allowAnyStaffOption: null,
          cancellationCutoffHours: null,
          rescheduleCutoffHours: null,
          noShowAfterMinutes: null,
          maskCustomerPhoneFromStaff: null,
          depositPolicy: _policy.value,
          riskyCustomerNoShowThreshold: _risky,
        ));
      }

      router.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Kapora hesabı kaydedildi')),
      );
    } on ApiProblem catch (e) {
      if (e.status == 412) {
        ref.invalidate(depositDataProvider);
      }

      final iban = e.errors['iban'];
      if (iban != null && iban.isNotEmpty && mounted) {
        setState(
          () => _errors = (
            holder: null,
            bank: null,
            iban: iban.first == 'required' ? _ibanRequired : _ibanInvalid,
            prefix: null,
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e.status == 412 ? staleRecordMessage : errorMessage(e.code),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _pickWindow() async {
    final v = await pickChoice<int>(
      context,
      title: 'Havale süresi',
      choices: [
        for (final m in [60, 120, 240]) (value: m, label: '${m ~/ 60} saat'),
      ],
      selected: _window,
    );
    if (v != null && mounted) {
      setState(() => _window = v);
    }
  }

  Future<void> _pickPolicy() async {
    final v = await pickChoice<BrandSettingsDepositPolicyEnum>(
      context,
      title: 'Kapora istenecek durumlar',
      choices: [
        for (final p in [
          BrandSettingsDepositPolicyEnum.none,
          BrandSettingsDepositPolicyEnum.riskyCustomersOnly,
          BrandSettingsDepositPolicyEnum.always,
        ])
          (value: p, label: depositPolicyLabel(p)),
      ],
      selected: _policy,
    );
    if (v != null && mounted) {
      setState(() => _policy = v);
    }
  }

  Future<void> _pickRisky() async {
    final v = await pickChoice<int>(
      context,
      title: 'Riskli müşteri',
      choices: withCurrent([1, 2, 3, 4, 5], _risky, (n) => '$n kez'),
      selected: _risky,
    );
    if (v != null && mounted) {
      setState(() => _risky = v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final errors = _errors;
    final prefix = RegExp(r'^[A-Z]{2,5}$').hasMatch(_prefix.text)
        ? _prefix.text
        : _account.transferCodePrefix;
    final holder = _holder.text.trim();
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
            const ScreenTitle(title: 'Kapora ve IBAN', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            Container(
              padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
              decoration: BoxDecoration(
                color: r.zeminMarkaYumusak,
                borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  Icon(LucideIcons.info, size: 20, color: r.metinMarka),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'OMVILA ödeme almaz. ',
                            style: OmvilaYazi.govdeGuclu.copyWith(
                              color: r.metinMarka,
                            ),
                          ),
                          const TextSpan(
                            text:
                                'Kaporayı müşteri doğrudan sizin IBAN’ınıza '
                                'havale eder; havaleyi görünce randevuda '
                                '"Kapora geldi" diye işaretlersiniz.',
                          ),
                        ],
                      ),
                      style: OmvilaYazi.govde.copyWith(color: r.metinMarka),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Kaporanın gideceği hesap'),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            LabeledField(
              label: 'Alıcı adı',
              child: TextField(
                controller: _holder,
                maxLength: 120,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  counterText: '',
                  helperText:
                      'Müşterinin bankasında görünecek ad; hesap sahibiyle '
                      'aynı olmalı',
                  helperMaxLines: 2,
                  errorText: errors?.holder,
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            LabeledField(
              label: 'Banka',
              child: TextField(
                controller: _bank,
                maxLength: 80,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'Ziraat Bankası',
                  errorText: errors?.bank,
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            LabeledField(
              label: 'IBAN',
              child: TextField(
                controller: _iban,
                focusNode: _ibanFocus,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [IbanInputFormatter()],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'TR00 0000 0000 0000 0000 0000 00',
                  helperText: _account.configured
                      ? 'Kayıtlı IBAN maskeli görünür; değiştirmek için '
                            'yenisini yazın'
                      : 'Müşteriye tam hâli gösterilir',
                  helperMaxLines: 2,
                  errorText: errors?.iban,
                  errorMaxLines: 2,
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: OmvilaBosluk.bosluk3,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Açıklama kodu öneki',
                    child: TextField(
                      controller: _prefix,
                      maxLength: 5,
                      autocorrect: false,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [_UpperCase()],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        counterText: '',
                        helperText: '$prefix-$previewCode gibi',
                        errorText: errors?.prefix,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: LabeledField(
                    label: 'Havale süresi',
                    child: PickerField(
                      value: '${_window ~/ 60} saat',
                      label: 'Havale süresi',
                      onTap: _pickWindow,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Kapora kuralları'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            RowsCard(
              rows: [
                PickRow(
                  title: 'Kapora istenecek durumlar',
                  subtitle: 'Tutar her hizmette ayrıca belirlenir',
                  value: depositPolicyLabel(_policy),
                  onTap: _pickPolicy,
                ),
                if (_policy ==
                    BrandSettingsDepositPolicyEnum.riskyCustomersOnly)
                  PickRow(
                    title: 'Riskli müşteri',
                    subtitle: 'Bu kadar kez gelmeyen',
                    value: '$_risky kez',
                    onTap: _pickRisky,
                  ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Müşteri ne görür?'),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Aynı bilgiler ${ref.watch(channelsProvider).alsoVia} gider. '
              'Müşteri "Havaleyi yaptım" '
              'derse size bildirim düşer.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            SurfaceCard(
              child: LabelValueRows(
                rows: [
                  LabelValue('Alıcı', holder.isEmpty ? '—' : holder),
                  LabelValue('IBAN', previewIban(_account, _iban.text)),
                  LabelValue('Tutar', formatMoney(previewAmountMinor)),
                  LabelValue('Açıklama', '$prefix-$previewCode'),
                ],
              ),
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
            etiket: 'Kaydet',
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }
}

/// Öneki büyük Latin harfine çevirir.
class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

/// IBAN alanı: yazılanı ve yapıştırılanı temizler ("IBAN:" öneki, bölünmez
/// boşluk, görünmez işaretler), büyük harfe çevirir, 26 karaktere keser ve
/// dörtlü gruplar. İmleç yazılan karakterin ardında kalır.
class IbanInputFormatter extends TextInputFormatter {
  static final _alnum = RegExp('[A-Z0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final end = newValue.selection.end.clamp(0, text.length);
    var chars = _clean(text);
    var before = _clean(text.substring(0, end)).length;

    // Grup boşluğunu silen geri tuşu, boşluktan önceki karakteri siler.
    if (text.length < oldValue.text.length &&
        chars == _clean(oldValue.text) &&
        before > 0) {
      chars = chars.substring(0, before - 1) + chars.substring(before);
      before--;
    }

    // "IBAN TR29…" gibi önekli yapıştırmada IBAN, TR ve rakamla başlar.
    final start = chars.indexOf(RegExp(r'TR\d'));
    if (start > 0) {
      chars = chars.substring(start);
      before = (before - start).clamp(0, chars.length);
    }

    if (chars.length > 26) {
      chars = chars.substring(0, 26);
    }

    before = before.clamp(0, chars.length);
    final formatted = chars.replaceAllMapped(
      RegExp('(.{4})(?=.)'),
      (m) => '${m.group(1)} ',
    );
    final offset = before == 0 ? 0 : before + (before - 1) ~/ 4;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  static String _clean(String s) =>
      s.toUpperCase().split('').where(_alnum.hasMatch).join();
}
