import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Hizmeti pasifleştirme onayı (HizmetPasif).
class DeactivateServiceDialog extends StatelessWidget {
  /// Diyalog.
  const new({required this.serviceName, super.key});

  /// Hizmetin adı.
  final String serviceName;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    insetPadding: const EdgeInsets.all(OmvilaBosluk.bosluk6),
    title: Text('$serviceName pasifleştirilsin mi?'),
    content: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: OmvilaBosluk.bosluk2,
      children: [
        Text(
          'Yeni randevuda ve rezervasyon sayfasında görünmez, bekleme '
          'listesinde bu hizmet için saat önerilmez.',
        ),
        Text(
          'Var olan randevular yerinde kalır, saatleri değiştirilebilir. '
          'Tekrarlayan randevulara yeni tarih eklenmez.',
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Vazgeç'),
      ),
      OmvilaButon(
        etiket: 'Pasifleştir',
        tur: OmvilaButonTuru.tehlike,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  );
}

/// Kullanımdaki hizmet pasifleştirilemez (HizmetPasifEngel): nerede
/// kullanıldığı.
class ServiceInUseDialog extends StatelessWidget {
  /// Diyalog.
  const new({required this.serviceName, required this.rows, super.key});

  /// Hizmetin adı.
  final String serviceName;

  /// (etiket, değer) satırları (`serviceUsageRows`).
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    insetPadding: const EdgeInsets.all(OmvilaBosluk.bosluk6),
    title: Text('$serviceName kullanımda'),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: OmvilaBosluk.bosluk2,
      children: [
        Text(
          '$serviceName kullanımda olduğu için pasifleştirilemez. '
          'Aşağıdakiler bitince yeniden deneyin.',
        ),
        _UsageRows(rows),
        const Text(
          'O zamana kadar hizmeti online randevuya kapatabilirsiniz; '
          'rezervasyon sayfasında görünmez.',
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Kapat'),
      ),
    ],
  );
}

/// Kullanım satırları; değer etiketin yanına sığmazsa alt satıra iner.
class _UsageRows extends StatelessWidget {
  const new(this.rows);

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Column(
      children: [
        for (final (i, (label, value)) in rows.indexed) ...[
          if (i > 0) Divider(height: 1, color: r.cizgi),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk3),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  Text(
                    label,
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                  Text(
                    value,
                    style: OmvilaYazi.etiketKucuk.copyWith(color: r.metin),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
