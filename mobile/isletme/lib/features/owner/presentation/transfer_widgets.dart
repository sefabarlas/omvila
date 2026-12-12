import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/owner/data/billing_repository.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Tanımlı olmayan değer (S-14: OMVILA hesabı ve fiyat kararı bekliyor).
const notSetLabel = 'Belirlenmedi';

/// Havale bilgisi satırı: etiket, değer, kopyala (değer yoksa
/// "Belirlenmedi", kopyalanmaz).
typedef TransferField = ({String label, String? value});

/// Havale bilgisi kartı (Abonelik, KontorAlHavale): Alıcı, IBAN,
/// Açıklama, Tutar; her satır kopyalanır.
class TransferInfoCard extends StatelessWidget {
  /// Kart.
  const new({required this.fields, super.key});

  /// Satırlar.
  final List<TransferField> fields;

  /// Alıcı, IBAN, Açıklama, Tutar.
  static List<TransferField> standard({
    required OmvilaBankAccount? account,
    required String code,
    required String? amount,
  }) => [
    (label: 'Alıcı', value: account?.accountHolderName),
    (label: 'IBAN', value: account == null ? null : formatIban(account.iban)),
    (label: 'Açıklama', value: code),
    (label: 'Tutar', value: amount),
  ];

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: r.zeminIkincil,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Column(
        children: [
          for (final (i, f) in fields.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: OmvilaBosluk.bosluk4,
                endIndent: OmvilaBosluk.bosluk4,
                color: r.cizgi,
              ),
            Padding(
              padding: const EdgeInsets.only(left: OmvilaBosluk.bosluk4),
              child: Row(
                spacing: OmvilaBosluk.bosluk2,
                children: [
                  Text(
                    f.label,
                    style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
                  ),
                  Expanded(
                    child: Text(
                      f.value ?? notSetLabel,
                      textAlign: TextAlign.end,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                  ),
                  IconButton(
                    tooltip: '${f.label} kopyala',
                    icon: Icon(LucideIcons.copy, size: 18, color: r.metin),
                    onPressed: f.value == null
                        ? null
                        : () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await Clipboard.setData(
                              ClipboardData(text: f.value!.replaceAll(' ', '')),
                            );
                            messenger.showSnackBar(
                              SnackBar(content: Text('${f.label} kopyalandı')),
                            );
                          },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Havaleyi bildir" alt sayfası (HavaleBildir): gönderen adı ve dekont
/// isteğe bağlı. Kontörde [creditPackageId] zorunlu. Başarıda `true` döner.
class TransferNoticeSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.purpose, this.creditPackageId, super.key});

  /// Abonelik veya kontör.
  final PaymentNoticePurpose purpose;

  /// Kontör paketi.
  final String? creditPackageId;

  @override
  ConsumerState<TransferNoticeSheet> createState() =>
      _TransferNoticeSheetState();
}

class _TransferNoticeSheetState extends ConsumerState<TransferNoticeSheet> {
  final _name = TextEditingController();
  final String _key = newIdempotencyKey();
  PickedImage? _receipt;
  String? _receiptError;
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final image = await ref.read(imagePickerProvider)();
    if (image == null || !mounted) {
      return;
    }

    final problem = imageKindOf(image.bytes) == null
        ? 'Dekont JPG veya PNG olmalı.'
        : image.bytes.length > 5 * 1024 * 1024
        ? 'Dekont en fazla 5 MB olabilir.'
        : null;
    setState(() {
      _receiptError = problem;
      _receipt = problem == null ? image : null;
    });
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = _name.text.trim();
    try {
      await ref
          .read(billingActionsProvider)
          .notifyTransfer(
            purpose: widget.purpose,
            key: _key,
            creditPackageId: widget.creditPackageId,
            senderName: name.isEmpty ? null : name,
            receipt: _receipt,
          );
      navigator.pop(true);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Havale bildirildi. Ekibimiz eşleştirince haber verir.',
          ),
        ),
      );
    } on ApiProblem catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'payment_notice_already_pending'
                ? 'Bu havale için bekleyen bir bildiriminiz var.'
                : errorMessage(e.code),
          ),
        ),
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
    final receipt = _receipt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Havaleyi bildir',
          style: OmvilaYazi.baslik2.copyWith(color: r.metin),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Text(
          widget.purpose == PaymentNoticePurpose.credits
              ? 'Ekibimiz bildirimi banka hareketiyle eşleştirince kontör '
                    'bakiyenize eklenir.'
              : 'Ekibimiz bildirimi banka hareketiyle eşleştirince '
                    'aboneliğiniz etkinleşir.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        LabeledField(
          label: 'Gönderen adı (isteğe bağlı)',
          child: TextField(
            controller: _name,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              helperText: 'Dekonttaki ad; eşleştirmeyi hızlandırır',
              counterText: '',
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        DecoratedBox(
          decoration: BoxDecoration(
            color: r.zeminIkincil,
            borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          ),
          child: Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            child: Row(
              spacing: OmvilaBosluk.bosluk3,
              children: [
                Icon(LucideIcons.receipt, size: 22, color: r.metin),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        receipt == null
                            ? 'Dekont (isteğe bağlı)'
                            : receipt.name,
                        style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                      ),
                      Text(
                        _receiptError ?? 'JPG veya PNG; en fazla 5 MB',
                        style: OmvilaYazi.aciklama.copyWith(
                          color: _receiptError == null
                              ? r.metinIkincil
                              : r.hata,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _pick,
                  child: Text(receipt == null ? 'Dosya seç' : 'Değiştir'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Bildir',
          ikon: LucideIcons.send,
          tamGenislik: true,
          yukleniyor: _sending,
          onPressed: _sending ? null : _send,
        ),
      ],
    );
  }
}
