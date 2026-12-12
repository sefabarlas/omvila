import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart';
import 'package:omvila_isletme/features/customers/data/customer_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Şablon adı (panelle aynı).
String smsTemplateLabel(CustomerSmsTemplate t) => switch (t) {
  CustomerSmsTemplate.appointmentReminder => 'Randevu hatırlatma',
  CustomerSmsTemplate.appointmentLink => 'Randevu bağlantısı',
  CustomerSmsTemplate.depositReminder => 'Kapora hatırlatma',
  _ => 'Şablon',
};

/// Pasif şablonun nedeni (panelle aynı); bilinmeyen değer genel metne.
String smsUnavailableText(
  CustomerSmsTemplateOption o,
) => switch (o.unavailableReason) {
  CustomerSmsUnavailableReason.noEligibleAppointment => switch (o.template) {
    CustomerSmsTemplate.depositReminder => 'Kapora bekleyen randevu yok',
    CustomerSmsTemplate.appointmentReminder => 'Yaklaşan onaylı randevu yok',
    _ => 'Yaklaşan randevu yok',
  },
  CustomerSmsUnavailableReason.depositReminderAlreadySent =>
    'Bu randevu için kapora hatırlatması gönderildi',
  CustomerSmsUnavailableReason.customerSmsUnavailable =>
    "Numara yok veya randevu SMS'leri kapalı",
  CustomerSmsUnavailableReason.notPermitted => 'Bu işlem için yetkiniz yok',
  CustomerSmsUnavailableReason.subscriptionReadOnly =>
    'Aboneliğiniz salt okunur',
  _ => 'Şu an gönderilemez',
};

/// "SMS gönder" (MusteriSms): şablon seçimi, önizleme, harcanacak ve kalan
/// kontör. Serbest metin yok; uygun randevuyu sunucu seçer (T-140).
class CustomerSmsSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.customer, super.key});

  /// Müşteri.
  final CustomerSummary customer;

  @override
  ConsumerState<CustomerSmsSheet> createState() => _SmsState();
}

class _SmsState extends ConsumerState<CustomerSmsSheet> {
  final String _key = newIdempotencyKey();
  CustomerSmsTemplate? _chosen;
  bool _busy = false;
  String? _error;

  Future<void> _send(CustomerSmsTemplateOption option) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await sendCustomerSms(
        ref.read(apiProvider),
        widget.customer.id,
        option,
        idempotencyKey: _key,
      );
      final later = result.deferredUntilUtc;
      final zone = option.timeZone ?? defaultTimeZone;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            later == null
                ? 'SMS gönderildi.'
                : "SMS sessiz saat nedeniyle ${formatTime(later, zone)}'de "
                      'gönderilecek.',
          ),
        ),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      setState(() => _error = errorMessage(e.code));
      ref.invalidate(customerSmsOptionsProvider(widget.customer.id));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final async = ref.watch(customerSmsOptionsProvider(widget.customer.id));
    final data = async.value;
    final templates = data?.templates ?? const <CustomerSmsTemplateOption>[];
    final selected =
        templates
            .where((t) => t.template == _chosen && t.available)
            .firstOrNull ??
        templates.where((t) => t.available).firstOrNull;
    final needed = selected?.credits ?? 1;
    final short =
        data != null && selected != null && data.creditBalance < needed;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    String hint(CustomerSmsTemplateOption o) {
      if (!o.available) {
        return smsUnavailableText(o);
      }

      final zone = o.timeZone ?? defaultTimeZone;
      final start = o.appointmentStartUtc;
      final later = o.deferredUntilUtc;
      return [
        if (start != null)
          [
            relativeDay(toBranchDate(start, zone), today),
            formatTime(start, zone),
            'randevusu',
          ].join(' '),
        if (later != null) "sessiz saat: ${formatTime(later, zone)}'de gider",
      ].join(' · ');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'SMS gönder',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        Text(
          '${widget.customer.fullName} için bir şablon seçin.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        if (data == null && async.hasError)
          LoadError(
            title: 'Şablonlar yüklenemedi',
            error: async.error,
            onRetry: () =>
                ref.invalidate(customerSmsOptionsProvider(widget.customer.id)),
          )
        else if (data == null)
          const Loading()
        else ...[
          RadioGroup<CustomerSmsTemplate>(
            groupValue: selected?.template,
            onChanged: (v) => setState(() => _chosen = v),
            child: Column(
              children: [
                for (final o in templates)
                  RadioListTile<CustomerSmsTemplate>(
                    value: o.template,
                    enabled: o.available && !_busy,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      smsTemplateLabel(o.template),
                      style: OmvilaYazi.govdeGuclu.copyWith(
                        color: o.available ? r.metin : r.metinDevreDisi,
                      ),
                    ),
                    subtitle: Text(
                      hint(o),
                      style: OmvilaYazi.ikincil.copyWith(
                        color: o.available ? r.metinIkincil : r.metinDevreDisi,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (selected?.previewText case final preview?) ...[
            const SizedBox(height: OmvilaBosluk.bosluk2),
            SurfaceCard(
              color: r.zeminIkincil,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: OmvilaBosluk.bosluk1,
                children: [
                  Text(
                    'Önizleme',
                    style: OmvilaYazi.etiket.copyWith(color: r.metinIkincil),
                  ),
                  Text(
                    preview,
                    style: OmvilaYazi.govde.copyWith(color: r.metin),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: OmvilaBosluk.bosluk2),
          LabelValueRows(
            rows: [
              if (selected != null)
                LabelValue('Harcanacak kontör', formatCount(needed)),
              LabelValue(
                'Kalan kontör',
                formatCount(data.creditBalance),
                valueColor: short ? r.hata : null,
              ),
            ],
          ),
          if (short || _error != null)
            Padding(
              padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk2),
              child: Text(
                _error ??
                    'Kontör yetmiyor. Menü › Ayarlar › Bildirimler ve SMS '
                        'bölümünden kontör alın.',
                style: OmvilaYazi.ikincil.copyWith(color: r.hata),
              ),
            ),
          const SizedBox(height: OmvilaBosluk.bosluk4),
          OmvilaButon(
            etiket: "SMS'i gönder",
            ikon: LucideIcons.send,
            tamGenislik: true,
            boyut: OmvilaButonBoyutu.lg,
            yukleniyor: _busy,
            onPressed: selected == null || short || _busy
                ? null
                : () => _send(selected),
          ),
        ],
      ],
    );
  }
}
