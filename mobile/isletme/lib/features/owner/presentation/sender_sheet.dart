import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/owner/data/billing_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Gönderen adı başvurusu" alt sayfasını açar (GonderenAdi).
Future<void> showSenderSheet(BuildContext context) =>
    showOmvilaSheet<void>(context, builder: (_) => const SenderSheet());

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
