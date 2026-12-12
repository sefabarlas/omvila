import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart'
    show money;
import 'package:omvila_isletme/features/owner/data/billing_repository.dart';
import 'package:omvila_isletme/features/owner/presentation/transfer_widgets.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Kontör al" alt sayfasını açar (KontorAl → KontorAlHavale →
/// HavaleBildir). v1'de kontör yalnız havaleyle (K1).
Future<void> showCreditSheet(BuildContext context) =>
    showOmvilaSheet<void>(context, builder: (_) => const CreditSheet());

/// "Gönderen adı başvurusu" alt sayfasını açar (GonderenAdi).
Future<void> showSenderSheet(BuildContext context) =>
    showOmvilaSheet<void>(context, builder: (_) => const SenderSheet());

/// Kontör al: paket seçimi, ardından havale bilgisi.
class CreditSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({this.initial, super.key});

  /// Golden için: havale bilgisi adımıyla açılır.
  final CreditPurchaseInstructions? initial;

  @override
  ConsumerState<CreditSheet> createState() => _CreditSheetState();
}

class _CreditSheetState extends ConsumerState<CreditSheet> {
  String? _selected;
  late CreditPurchaseInstructions? _info = widget.initial;
  bool _loading = false;

  Future<void> _show(String id) async {
    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final info = await ref.read(billingActionsProvider).purchase(id);
      if (mounted) {
        setState(() => _info = info);
      }
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _notify(CreditPurchaseInstructions info) async {
    final navigator = Navigator.of(context);
    final done = await showOmvilaSheet<bool>(
      context,
      builder: (_) => TransferNoticeSheet(
        purpose: PaymentNoticePurpose.credits,
        creditPackageId: info.creditPackageId,
      ),
    );
    if (done ?? false) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final info = _info;
    final title = Text(
      'Kontör al',
      style: OmvilaYazi.baslik2.copyWith(color: r.metin),
    );
    final sub = OmvilaYazi.ikincil.copyWith(color: r.metinIkincil);
    if (info != null) {
      final amount = info.amount;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Text(
            '${formatCount(info.credits)} SMS kontörü · havale ile',
            style: sub,
          ),
          const SizedBox(height: OmvilaBosluk.bosluk4),
          TransferInfoCard(
            fields: TransferInfoCard.standard(
              account: info.omvilaBankAccount,
              code: info.transferCode,
              amount: amount == null ? null : money(amount),
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          Text(
            'Açıklamaya kodu yazmayı unutmayın. Gönderdiyseniz bildirin; '
            'ekibimiz banka hareketiyle eşleştirince kontör bakiyenize '
            'eklenir.',
            style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk4),
          OmvilaButon(
            etiket: 'Havaleyi bildir',
            ikon: LucideIcons.send,
            tamGenislik: true,
            onPressed: () => _notify(info),
          ),
        ],
      );
    }

    final async = ref.watch(creditPackagesProvider);
    final packages = async.value;
    final selected = _selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Text(
          'Paketi seçin; havale bilgisini gösterelim. Kontör, havale '
          'eşleşince bakiyenize eklenir.',
          style: sub,
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        if (packages == null && async.hasError)
          LoadError(
            title: 'Paketler yüklenemedi',
            error: async.error,
            icon: LucideIcons.package,
            onRetry: () => ref.invalidate(creditPackagesProvider),
          )
        else if (packages == null)
          const Loading()
        else if (packages.isEmpty)
          Text('Satışta paket yok.', style: sub)
        else
          RadioGroup<String>(
            groupValue: selected,
            onChanged: (v) => setState(() => _selected = v),
            child: Column(
              spacing: OmvilaBosluk.bosluk2,
              children: [
                for (final p in packages)
                  _PackageTile(package: p, selected: p.id == selected),
              ],
            ),
          ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Havale bilgisini göster',
          tamGenislik: true,
          yukleniyor: _loading,
          onPressed: selected == null || _loading
              ? null
              : () => _show(selected),
        ),
      ],
    );
  }
}

class _PackageTile extends StatelessWidget {
  const new({required this.package, required this.selected});

  final CreditPackage package;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final price = package.price;
    return Material(
      color: selected ? r.zeminMarkaYumusak : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
        side: BorderSide(
          color: selected ? r.metinMarka : r.cizgiGuclu,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: RadioListTile<String>(
        value: package.id,
        title: Text(
          package.name,
          style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
        ),
        subtitle: Text(
          '${formatCount(package.credits)} SMS',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        secondary: Text(
          price == null ? notSetLabel : money(price),
          style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
        ),
      ),
    );
  }
}

/// Gönderen adı başvurusu: giriş operatör biçimine çevrilir.
class SenderSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({super.key});

  @override
  ConsumerState<SenderSheet> createState() => _SenderSheetState();
}

class _SenderSheetState extends ConsumerState<SenderSheet> {
  final _name = TextEditingController();
  final String _key = newIdempotencyKey();
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final name = normalizeSenderName(_name.text);
    if (!senderNamePattern.hasMatch(name)) {
      setState(
        () => _error =
            '3–11 karakter olmalı; büyük harf ve rakam, en az bir harf.',
      );
      return;
    }

    setState(() {
      _error = null;
      _sending = true;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(billingActionsProvider).requestSender(name, _key);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Başvurunuz alındı')),
      );
    } on ApiProblem catch (e) {
      setState(
        () => _error = e.code == 'invalid_state_transition'
            ? 'Bekleyen bir başvurunuz var.'
            : e.errors.containsKey('name')
            ? '3–11 karakter olmalı; büyük harf ve rakam, en az bir harf.'
            : errorMessage(e.code),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Gönderen adı başvurusu',
          style: OmvilaYazi.baslik2.copyWith(color: r.metin),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Text(
          "Operatör onayından sonra SMS'ler bu adla gider. Onaylanana kadar "
          'mevcut ad kullanılır.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        LabeledField(
          label: 'Gönderen adı',
          child: TextField(
            controller: _name,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              TextInputFormatter.withFunction(
                (old, value) => value.copyWith(
                  text: normalizeSenderName(value.text),
                  selection: TextSelection.collapsed(
                    offset: normalizeSenderName(value.text).length,
                  ),
                ),
              ),
              LengthLimitingTextInputFormatter(11),
            ],
            decoration: InputDecoration(
              helperText:
                  'Türkçe karakter, boşluk ve noktalama kullanılmaz; büyük '
                  'harfe çevrilir',
              helperMaxLines: 2,
              errorText: _error,
              errorMaxLines: 2,
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Başvur',
          ikon: LucideIcons.send,
          tamGenislik: true,
          yukleniyor: _sending,
          onPressed: _sending ? null : _send,
        ),
      ],
    );
  }
}
