import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/profile/data/account_deletion_repository.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Hesabı sil (Menü › Hesap; R1, T-179). Personel ve şube yöneticisi
/// HesapSil'i görür; işletme sahibi IsletmeKapat'ı, bekleyen talep varsa
/// IsletmeKapatTalep'i (manageGetBrandClosureRequest).
class AccountDeletionScreen extends ConsumerWidget {
  /// Ekran.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).value;
    if (session == null) {
      return const SizedBox.shrink();
    }

    if (session.membership.role != ManageSessionMembershipRoleEnum.owner) {
      return _IntroScaffold(
        icon: LucideIcons.trash2,
        title: 'Hesabınız silinsin mi?',
        lead:
            "${session.brand.name}'daki erişiminiz kapanır. Bu işlem geri "
            'alınamaz.',
        sections: const [
          (
            'Silinenler',
            [
              (
                LucideIcons.userX,
                true,
                'Giriş hesabınız',
                "Adınız ve telefon numaranız OMVILA İşletme'den silinir. Bütün "
                    'cihazlardaki oturumlar kapanır.',
              ),
              (
                LucideIcons.bell,
                true,
                'Bildirimler',
                'Size randevu bildirimi ve günlük özet gönderilmez.',
              ),
            ],
          ),
          (
            'Salonda kalanlar',
            [
              (
                LucideIcons.store,
                false,
                'Personel kaydı ve geçmiş işler',
                'Randevu, tahsilat ve prim kayıtları salona aittir. Salon '
                    'bunları yasal süre boyunca saklar.',
              ),
            ],
          ),
        ],
        action: 'Kodla onayla ve sil',
        owner: false,
      );
    }

    final terms = ref.watch(brandClosureTermsProvider);
    return switch (ref.watch(brandClosureRequestProvider)) {
      AsyncData(value: final request?) => _ClosureRequested(request: request),
      AsyncData() when terms.isLoading => const _Plain(child: Loading()),
      AsyncData() => _IntroScaffold(
        icon: LucideIcons.doorOpen,
        title: 'İşletmeyi kapatma talebi',
        lead:
            'İşletme sahibinin hesabı hemen silinmez. Talebiniz OMVILA '
            'ekibine gider; ekip inceleyip size e-postayla bilgi verir.',
        warning: (
          'Talep sonuçlanana kadar işletmeniz açık kalır.',
          'Randevular, bildirimler ve aboneliğiniz değişmez.',
        ),
        sections: [
          (
            'Kapatılınca',
            [
              (
                LucideIcons.receipt,
                true,
                'Abonelik biter',
                'Yeni randevu, online rezervasyon ve SMS kapanır. Var olan '
                    'randevuların bildirimleri gider.',
              ),
              (
                LucideIcons.lock,
                false,
                _readOnlyTitle(terms.value?.archiveAfterDays),
                'Bu sürede salon panelinden verilerinizi dışa '
                    'aktarabilirsiniz. Sonra işletme arşivlenir.',
              ),
              (
                LucideIcons.store,
                false,
                'Müşteri ve işlem kayıtları',
                'Müşteri verisi işletmenize aittir. İşlem kayıtları yasal '
                    'saklama süresince saklanır.',
              ),
            ],
          ),
        ],
        action: 'Kodla onayla ve talep gönder',
        owner: true,
      ),
      AsyncError(:final error) => _Plain(
        child: LoadError(
          title: 'Talep bilgisi yüklenemedi',
          error: error,
          icon: LucideIcons.doorOpen,
          onRetry: () => ref.invalidate(brandClosureRequestProvider),
        ),
      ),
      _ => const _Plain(child: Loading()),
    };
  }
}

typedef _Entry = (IconData icon, bool danger, String title, String body);

/// "Veriler 30 gün salt okunur kalır": süre CancelledArchiveDays ayarından
/// (manageGetBrandClosureTerms); okunamazsa süre yazılmaz.
String _readOnlyTitle(int? days) => days == null
    ? 'Veriler bir süre salt okunur kalır'
    : 'Veriler $days gün salt okunur kalır';

/// Başlık çubuğu "Hesabı sil" ve geri oku.
AppBar _appBar(BuildContext context) {
  final r = context.omvilaRenkler;
  return AppBar(
    backgroundColor: r.zemin,
    surfaceTintColor: r.zemin,
    centerTitle: true,
    title: Text(
      'Hesabı sil',
      style: OmvilaYazi.ustBarBasligi.copyWith(color: r.metin),
    ),
    leading: IconButton(
      tooltip: 'Geri',
      icon: const Icon(LucideIcons.arrowLeft),
      onPressed: () =>
          context.canPop() ? context.pop() : context.go(Routes.profile),
    ),
  );
}

class _Plain extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.omvilaRenkler.zemin,
    appBar: _appBar(context),
    body: child,
  );
}

/// HesapSil ve IsletmeKapat: ikon, başlık, açıklama, maddeler, kod isteği.
class _IntroScaffold extends ConsumerStatefulWidget {
  const new({
    required this.icon,
    required this.title,
    required this.lead,
    required this.sections,
    required this.action,
    required this.owner,
    this.warning,
  });

  final IconData icon;
  final String title;
  final String lead;
  final (String, String)? warning;
  final List<(String, List<_Entry>)> sections;
  final String action;
  final bool owner;

  @override
  ConsumerState<_IntroScaffold> createState() => _IntroScaffoldState();
}

class _IntroScaffoldState extends ConsumerState<_IntroScaffold> {
  bool _sending = false;
  String? _error;

  Future<void> _requestCode() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final challenge = await ref
          .read(accountDeletionRepositoryProvider)
          .requestOtp();
      if (mounted) {
        unawaited(
          context.push(
            Routes.accountDeletionCode,
            extra: DeletionCodeStep(challenge: challenge, owner: widget.owner),
          ),
        );
      }
    } on ApiProblem catch (e) {
      if (mounted) {
        setState(() => _error = errorMessage(e.code));
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final warning = widget.warning;
    final error = _error;
    return Scaffold(
      backgroundColor: r.zemin,
      appBar: _appBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OmvilaBosluk.bosluk5,
          OmvilaBosluk.bosluk2,
          OmvilaBosluk.bosluk5,
          OmvilaBosluk.bosluk6,
        ),
        children: [
          _IconBox(icon: widget.icon, color: r.hata, background: r.hataZemin),
          const SizedBox(height: OmvilaBosluk.bosluk4),
          Semantics(
            header: true,
            child: Text(
              widget.title,
              style: OmvilaYazi.baslik1.copyWith(color: r.metin),
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Text(
            widget.lead,
            style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
          ),
          if (warning != null) ...[
            const SizedBox(height: OmvilaBosluk.bosluk4),
            _Warning(title: warning.$1, body: warning.$2),
          ],
          for (final (title, items) in widget.sections) ...[
            const SizedBox(height: OmvilaBosluk.bosluk5),
            Semantics(
              header: true,
              child: Text(
                toUpperTr(title),
                style: OmvilaYazi.etiketKucuk.copyWith(
                  color: r.metinIkincil,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            for (final (icon, danger, itemTitle, body) in items)
              _EntryRow(
                icon: icon,
                color: danger ? r.hata : r.metin,
                title: itemTitle,
                body: body,
              ),
          ],
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: OmvilaYazi.ikincil.copyWith(color: r.hata),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OmvilaButon(
                etiket: widget.action,
                yukleniyorEtiketi: 'Kod gönderiliyor…',
                tur: OmvilaButonTuru.tehlike,
                boyut: OmvilaButonBoyutu.lg,
                tamGenislik: true,
                yukleniyor: _sending,
                onPressed: _requestCode,
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Vazgeç'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Icon(icon, color: color),
    ),
  );
}

class _Warning extends StatelessWidget {
  const new({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Container(
      padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
      decoration: BoxDecoration(
        color: r.uyariZemin,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.calendarX, size: 20, color: r.uyari),
            const SizedBox(width: OmvilaBosluk.bosluk3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    body,
                    style: OmvilaYazi.ikincil.copyWith(color: r.metin),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Padding(
      padding: const EdgeInsets.only(bottom: OmvilaBosluk.bosluk4),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: OmvilaBosluk.bosluk3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    body,
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kod ekranına geçen bilgi.
@immutable
class DeletionCodeStep {
  /// Adım.
  const new({required this.challenge, required this.owner});

  /// manageRequestAccountDeletionOtp yanıtı.
  final OtpChallengeResponse challenge;

  /// Sahip: kod kapatma talebini gönderir; değilse hesap silinir.
  final bool owner;
}

/// HesapSilKod: 6 hane, yeniden gönderim geri sayımı. Personelde kod
/// doğrulanınca hesap silinir ve HesapSilindi açılır; sahipte kapatma talebi
/// gönderilir ve IsletmeKapatTalep açılır.
class AccountDeletionCodeScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const new({required this.step, super.key});

  /// Adım.
  final DeletionCodeStep step;

  @override
  ConsumerState<AccountDeletionCodeScreen> createState() =>
      _AccountDeletionCodeScreenState();
}

class _AccountDeletionCodeScreenState
    extends ConsumerState<AccountDeletionCodeScreen> {
  final _code = TextEditingController();
  late OtpChallengeResponse _challenge = widget.step.challenge;
  Timer? _timer;
  int _resendIn = 0;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _resendIn = _challenge.resendAfterSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _resendIn--);
      if (_resendIn <= 0) {
        timer.cancel();
      }
    });
  }

  Future<void> _submit() async {
    if (_code.text.length != 6 || _busy) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final repository = ref.read(accountDeletionRepositoryProvider);
    try {
      if (widget.step.owner) {
        await repository.requestBrandClosure(
          otpId: _challenge.otpId,
          code: _code.text,
        );
        ref.invalidate(brandClosureRequestProvider);
        if (mounted) {
          context.pop();
        }
        return;
      }

      final brand = ref.read(authControllerProvider).value?.brand.name ?? '';
      await repository.deleteAccount(otpId: _challenge.otpId, code: _code.text);
      if (mounted) {
        context.go(Routes.accountDeleted, extra: brand);
      }
      // Sunucu oturumları kapattı; jetonlar cihazdan silinir.
      await ref.read(authControllerProvider.notifier).forgetDeletedAccount();
    } on ApiProblem catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(e.code);
        });
        _code.clear();
      }
    }
  }

  Future<void> _resend() async {
    setState(() => _error = null);
    try {
      final challenge = await ref
          .read(accountDeletionRepositoryProvider)
          .requestOtp();
      setState(() {
        _challenge = challenge;
        _code.clear();
      });
      _startCountdown();
    } on ApiProblem catch (e) {
      setState(() => _error = errorMessage(e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final error = _error;
    final owner = widget.step.owner;
    final minutes = _resendIn ~/ 60;
    final seconds = (_resendIn % 60).toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: r.zemin,
      appBar: _appBar(context),
      body: ListView(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk6),
        children: [
          Semantics(
            header: true,
            child: Text(
              'Kodu girin',
              style: OmvilaYazi.baslik1.copyWith(
                color: r.metin,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Text(
            '${codeSentText(_challenge)} Kod doğrulanınca '
            '${owner ? 'kapatma talebiniz gönderilir.' : 'hesabınız silinir.'}',
            style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk6),
          OtpGirisi(
            controller: _code,
            autofocus: true,
            hatali: error != null,
            onTamamlandi: (_) => _submit(),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: OmvilaYazi.ikincil.copyWith(color: r.hata),
              ),
            ),
          if (_resendIn > 0)
            Text(
              'Kod gelmedi mi? $minutes:$seconds sonra tekrar '
              'gönderebilirsiniz.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _resend,
                child: const Text('Kodu tekrar gönder'),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: OmvilaButon(
            etiket: owner ? 'Talebi gönder' : 'Hesabı sil',
            yukleniyorEtiketi: owner ? 'Gönderiliyor…' : 'Siliniyor…',
            tur: OmvilaButonTuru.tehlike,
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            yukleniyor: _busy,
            onPressed: _code.text.length == 6 && !_busy ? _submit : null,
          ),
        ),
      ),
    );
  }
}

/// HesapSilindi: oturum yokken açılır; "Kapat" girişe döner.
class AccountDeletedScreen extends StatelessWidget {
  /// Ekran.
  const new({required this.brandName, super.key});

  /// Erişimi kapanan işletme.
  final String brandName;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    void close() => context.go(Routes.login);
    final where = brandName.isEmpty ? 'İşletmedeki' : "$brandName'daki";
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          close();
        }
      },
      child: Scaffold(
        backgroundColor: r.zemin,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _IconBox(
                            icon: LucideIcons.check,
                            color: r.metin,
                            background: r.zeminIkincil,
                          ),
                          const SizedBox(height: OmvilaBosluk.bosluk5),
                          Semantics(
                            header: true,
                            child: Text(
                              'Hesabınız silindi',
                              textAlign: TextAlign.center,
                              style: OmvilaYazi.baslik1.copyWith(
                                color: r.metin,
                              ),
                            ),
                          ),
                          const SizedBox(height: OmvilaBosluk.bosluk2),
                          Text(
                            '$where erişiminiz kapandı ve giriş bilgileriniz '
                            'silindi. Salondaki iş kayıtları salonda kalır.',
                            textAlign: TextAlign.center,
                            style: OmvilaYazi.govde.copyWith(
                              color: r.metinIkincil,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                OmvilaButon(
                  etiket: 'Kapat',
                  tur: OmvilaButonTuru.ikincil,
                  boyut: OmvilaButonBoyutu.lg,
                  tamGenislik: true,
                  onPressed: close,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "17 Aralık 2026, 14:20" (işletmenin saat dilimi).
String _sentLabel(DateTime sent) {
  final day = toBranchDate(sent, defaultTimeZone);
  return '${formatDate(day, DateStyle.dayMonth)} ${day.substring(0, 4)}, '
      '${formatTime(sent, defaultTimeZone)}';
}

/// IsletmeKapatTalep: bekleyen kapatma talebi.
class _ClosureRequested extends StatelessWidget {
  const new({required this.request});

  final BrandClosureRequest request;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final sent = request.requestedUtc;
    final email = request.notifyEmail;
    return Scaffold(
      backgroundColor: r.zemin,
      appBar: _appBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OmvilaBosluk.bosluk5,
          OmvilaBosluk.bosluk2,
          OmvilaBosluk.bosluk5,
          OmvilaBosluk.bosluk6,
        ),
        children: [
          _IconBox(
            icon: LucideIcons.clock,
            color: r.bilgi,
            background: r.bilgiZemin,
          ),
          const SizedBox(height: OmvilaBosluk.bosluk4),
          Semantics(
            header: true,
            child: Text(
              'Kapatma talebiniz alındı',
              style: OmvilaYazi.baslik1.copyWith(color: r.metin),
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Text(
            email == null
                ? 'OMVILA ekibi talebinizi inceleyip size bilgi verecek. Bu '
                      'sürede işletmeniz açık kalır.'
                : 'OMVILA ekibi talebinizi inceleyip işletme e-postanıza '
                      'bilgi verecek. Bu sürede işletmeniz açık kalır.',
            style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk5),
          SurfaceCard(
            child: LabelValueRows(
              rows: [
                LabelValue('Gönderildi', _sentLabel(sent)),
                const LabelValue('Durum', 'İnceleniyor'),
                if (email != null) LabelValue('E-posta', email),
              ],
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk4),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OmvilaBosluk.bosluk1,
            ),
            child: Text(
              'Vazgeçerseniz OMVILA ekibine e-postayla yazın; talep '
              'kapatılmadan geri çekilir.',
              style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          child: OmvilaButon(
            etiket: 'Menüye dön',
            tur: OmvilaButonTuru.ikincil,
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            onPressed: () => context.go(Routes.profile),
          ),
        ),
      ),
    );
  }
}
