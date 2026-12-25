import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/suspension/data/suspension_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

const _emailMessage = 'Geçerli bir e-posta adresi girin: ornek@alanadi.com';

/// "Tüm verileri dışa aktar": salon panelindeki pencerenin (DataExportModal)
/// alt sayfa hâli. İstek alındıysa true döner.
class DataExportSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({super.key});

  @override
  ConsumerState<DataExportSheet> createState() => _DataExportSheetState();
}

class _DataExportSheetState extends ConsumerState<DataExportSheet> {
  // Ağ hatasından sonra yeniden gönderim aynı anahtarla gider.
  final String _key = newIdempotencyKey();
  final _email = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (email.length > 160 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      setState(() => _error = _emailMessage);
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(suspensionRepositoryProvider)
          .requestDataExport(email: email, idempotencyKey: _key);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiProblem catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = e.errors.containsKey('email') ? _emailMessage : e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Tüm verileri dışa aktar',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Text(
          'Müşteriler, randevular ve ödemeler CSV olarak hazırlanır; indirme '
          'bağlantısı e-postanıza gönderilir.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'E-posta',
            hintText: 'ornek@alanadi.com',
            errorText: _error,
            errorMaxLines: 3,
          ),
          onSubmitted: (_) => _sending ? null : _submit(),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk5),
        OmvilaButon(
          etiket: 'Dışa aktarma iste',
          boyut: OmvilaButonBoyutu.lg,
          tamGenislik: true,
          yukleniyor: _sending,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Alt sayfayı açar; istek alındıysa bildirir.
Future<void> showDataExportSheet(BuildContext context) async {
  final sent = await showOmvilaSheet<bool>(
    context,
    builder: (_) => const DataExportSheet(),
  );
  if (context.mounted && (sent ?? false)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dışa aktarma isteğiniz alındı')),
    );
  }
}
