import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/auth/data/industries.dart';
import 'package:omvila_isletme/features/auth/presentation/login_code_screen.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/brand_backdrop.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Girişte doğrulanmış ama hesabı olmayan numara: kayıt tek adımdır, telefon
/// sorulmaz.
@immutable
class VerifiedPhone {
  /// Doğrulanmış numara.
  const new({required this.signupToken, required this.phoneMasked});

  /// `manageSignup` jetonu.
  final String signupToken;

  /// "0532 *** ** 05".
  final String phoneMasked;
}

/// Kayıt (Kayit; Dilim 10 KK1, T-130, T-156): 1/2 ad soyad, işletme ve
/// telefon, 2/2 SMS kodu (GirisKod). Girişten [verified] numarayla gelinirse
/// tek adım.
class SignupScreen extends ConsumerStatefulWidget {
  /// Kayıt.
  const new({this.verified, super.key});

  /// Girişte doğrulanan numara.
  final VerifiedPhone? verified;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _name = TextEditingController();
  final _business = TextEditingController();
  final _phone = TextEditingController();
  final String _idempotencyKey = newIdempotencyKey();
  IndustryCode _industry = IndustryCode.hairSalon;
  bool _accepted = false;
  bool _busy = false;
  bool _submitted = false;
  String? _phoneError;
  String? _submitError;

  @override
  void dispose() {
    _name.dispose();
    _business.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? get _nameError {
    final error = personNameError(_name.text);
    return _submitted && error != null ? personNameMessage(error) : null;
  }

  String? get _businessError {
    if (!_submitted) {
      return null;
    }

    final name = _business.text.trim();
    if (name.length < 2) {
      return 'İşletme adı en az 2 harf olmalı.';
    }

    return name.length > 160
        ? 'İşletme adı en fazla 160 karakter olabilir.'
        : null;
  }

  Future<void> _submit() async {
    final verified = widget.verified;
    final phone = parseMobilePhone(_phone.text);
    setState(() {
      _submitted = true;
      _submitError = null;
      _phoneError = verified == null && phone == null
          ? 'Geçerli bir cep telefonu numarası girin.'
          : null;
    });
    if (_nameError != null ||
        _businessError != null ||
        _phoneError != null ||
        !_accepted) {
      return;
    }

    final draft = SignupDraft(
      ownerFullName: normalizePersonName(_name.text),
      businessName: _business.text.trim(),
      industryCode: _industry,
    );
    setState(() => _busy = true);
    final auth = ref.read(authControllerProvider.notifier);
    try {
      if (verified != null) {
        // Yönlendirme oturum açılınca router'dan gelir.
        await auth.signup(
          signupToken: verified.signupToken,
          draft: draft,
          idempotencyKey: _idempotencyKey,
        );
        return;
      }

      final challenge = await auth.requestOtp(
        phone!,
        purpose: ManageOtpRequestPurposeEnum.signup,
      );
      if (mounted) {
        await context.push(
          Routes.loginCode,
          extra: OtpStep(
            phoneE164: phone,
            challenge: challenge,
            signup: draft,
            idempotencyKey: _idempotencyKey,
          ),
        );
      }
    } on ApiProblem catch (e) {
      setState(() {
        if (verified == null) {
          _phoneError = errorMessage(e.code);
        } else {
          _submitError = errorMessage(e.code);
        }
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final verified = widget.verified;
    final submitError = _submitError;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(step: verified == null),
          Padding(
            padding: EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk5,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk5,
              OmvilaBosluk.bosluk6 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: OmvilaBosluk.bosluk5,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: OmvilaBosluk.bosluk1,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'İşletmenizi oluşturun',
                        style: OmvilaYazi.baslik1.copyWith(
                          color: r.metin,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (verified != null)
                      Text(
                        '${verified.phoneMasked} numarası doğrulandı.',
                        style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
                      ),
                  ],
                ),
                if (submitError != null)
                  Text(
                    submitError,
                    style: OmvilaYazi.ikincil.copyWith(color: r.hata),
                  ),
                LabeledField(
                  label: 'Adınız soyadınız',
                  child: TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Defne Kaya',
                      errorText: _nameError,
                      errorMaxLines: 3,
                    ),
                  ),
                ),
                LabeledField(
                  label: 'İşletme adı',
                  child: TextField(
                    controller: _business,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.organizationName],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Kuaför Defne',
                      helperText: 'Rezervasyon bağlantınız bu addan üretilir',
                      helperMaxLines: 2,
                      errorText: _businessError,
                    ),
                  ),
                ),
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
                if (verified == null)
                  LabeledField(
                    label: 'Cep telefonunuz',
                    child: TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d ]')),
                        LengthLimitingTextInputFormatter(14),
                      ],
                      onSubmitted: (_) => _submit(),
                      decoration: phoneDecoration(
                        context,
                        hintText: '532 418 77 05',
                        errorText: _phoneError,
                      ),
                    ),
                  ),
                _Terms(
                  accepted: _accepted,
                  showError: _submitted && !_accepted,
                  onChanged: (value) => setState(() => _accepted = value),
                ),
                const SizedBox(height: OmvilaBosluk.bosluk2),
                OmvilaButon(
                  etiket: verified == null
                      ? 'Doğrulama kodu gönder'
                      : 'İşletmeyi oluştur',
                  boyut: OmvilaButonBoyutu.lg,
                  tamGenislik: true,
                  yukleniyor: _busy,
                  yukleniyorEtiketi: verified == null
                      ? 'Gönderiliyor…'
                      : 'Oluşturuluyor…',
                  onPressed: _busy ? null : _submit,
                ),
                LinkLine(
                  lead: 'Zaten hesabınız var mı? ',
                  link: 'Giriş yapın',
                  onTap: () => context.go(Routes.login),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Petrol başlık: geri, OMVILA ve adım satırı (Kayit).
class _Header extends StatelessWidget {
  const new({required this.step});

  /// "1 / 2" gösterilsin mi (girişten doğrulanmış gelişte tek adım).
  final bool step;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return BrandBackdrop(
      layout: BrandBackdropLayout.signup,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk3,
            OmvilaBosluk.bosluk3,
            OmvilaBosluk.bosluk6,
            OmvilaBosluk.bosluk8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: 'Geri',
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go(Routes.login),
                style: IconButton.styleFrom(
                  backgroundColor: r.zeminYukseltilmis,
                  foregroundColor: r.metin,
                  minimumSize: const Size.square(44),
                ),
                icon: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk5),
              Padding(
                padding: const EdgeInsets.only(left: OmvilaBosluk.bosluk3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppIcon(size: 28),
                        const SizedBox(width: OmvilaBosluk.bosluk3),
                        Text(
                          'OMVILA',
                          style: OmvilaYazi.govdeGuclu.copyWith(
                            color: r.metinTers,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: OmvilaBosluk.bosluk4),
                    Text(
                      step
                          ? '1 / 2 · Ücretsiz deneme, kart gerekmez'
                          : 'Ücretsiz deneme, kart gerekmez',
                      style: OmvilaYazi.aciklama.copyWith(
                        color: r.metinTers.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Kullanım koşullarını okudum, kabul ediyorum" ve aydınlatma bilgisi
/// (T-156: aydınlatma onay değildir, ayrı bilgilendirmedir).
class _Terms extends ConsumerStatefulWidget {
  const new({
    required this.accepted,
    required this.showError,
    required this.onChanged,
  });

  final bool accepted;
  final bool showError;
  final ValueChanged<bool> onChanged;

  @override
  ConsumerState<_Terms> createState() => _TermsState();
}

class _TermsState extends ConsumerState<_Terms> {
  // Adres yoksa (dart-define verilmemiş) metin bağlantısız yazılır.
  late final _terms = TapGestureRecognizer()
    ..onTap = () => _open(ref.read(termsOfUseUrlProvider));
  late final _notice = TapGestureRecognizer()
    ..onTap = () => _open(ref.read(privacyNoticeUrlProvider));

  Future<void> _open(Uri? uri) async {
    if (uri != null) {
      await ref.read(externalLauncherProvider).open(uri);
    }
  }

  @override
  void dispose() {
    _terms.dispose();
    _notice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final link = OmvilaYazi.ikincil.copyWith(
      color: r.metinMarka,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );
    final hasTerms = ref.watch(termsOfUseUrlProvider) != null;
    final hasNotice = ref.watch(privacyNoticeUrlProvider) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk1,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 24,
              child: Checkbox(
                value: widget.accepted,
                semanticLabel: 'Kullanım koşullarını okudum, kabul ediyorum',
                onChanged: (value) => widget.onChanged(value ?? false),
              ),
            ),
            const SizedBox(width: OmvilaBosluk.bosluk3),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: OmvilaYazi.ikincil.copyWith(color: r.metin),
                  children: [
                    TextSpan(
                      text: 'Kullanım koşullarını',
                      style: hasTerms ? link : null,
                      recognizer: hasTerms ? _terms : null,
                    ),
                    const TextSpan(text: ' okudum, kabul ediyorum. '),
                    const TextSpan(
                      text: 'Kişisel verilerinizin nasıl işlendiğini ',
                    ),
                    TextSpan(
                      text: 'aydınlatma metninde',
                      style: hasNotice ? link : null,
                      recognizer: hasNotice ? _notice : null,
                    ),
                    const TextSpan(text: ' anlatıyoruz.'),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (widget.showError)
          Text(
            'Devam etmek için kullanım koşullarını kabul edin.',
            style: OmvilaYazi.aciklama.copyWith(color: r.hata),
          ),
      ],
    );
  }
}
