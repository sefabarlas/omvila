import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_format.dart';
import 'package:omvila_isletme/features/customers/data/customer_repository.dart';
import 'package:omvila_isletme/features/reviews/presentation/review_widgets.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Müşteri kartı sekmeleri (MusteriKarti); görünürlük izne bağlı.
enum CustomerTab {
  /// Randevular ve not.
  appointments('Randevular'),

  /// Paketler.
  packages('Paketler'),

  /// Ödemeler (`payment.collect`).
  payments('Ödemeler'),

  /// Değerlendirmeler (`review.view`).
  reviews('Değerlendirmeler');

  new(this.label);

  /// Sekme adı.
  final String label;
}

/// Sekme satırı: kaydırılabilir, seçili sekmenin altı çizili.
class CustomerTabBar extends StatelessWidget {
  /// Satır.
  const new({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Görünen sekmeler.
  final List<CustomerTab> tabs;

  /// Seçili.
  final CustomerTab selected;

  /// Seçim.
  final ValueChanged<CustomerTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return DefaultTabController(
      // Sekme listesi izinle değişebilir; denetleyici yeniden kurulur.
      key: ValueKey(tabs.length),
      length: tabs.length,
      initialIndex: tabs.indexOf(selected).clamp(0, tabs.length - 1),
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.only(right: OmvilaBosluk.bosluk4),
        labelStyle: OmvilaYazi.govdeGuclu,
        unselectedLabelStyle: OmvilaYazi.govdeGuclu,
        labelColor: r.metin,
        unselectedLabelColor: r.metinIkincil,
        indicatorColor: r.metin,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: r.cizgi,
        onTap: (i) => onSelected(tabs[i]),
        tabs: [for (final t in tabs) Tab(text: t.label)],
      ),
    );
  }
}

/// Ödemeler sekmesi (MusteriKartiOdemeler): kalem, gün ve saat, tutar,
/// yöntem; altta "OMVILA ödeme almaz" notu.
class CustomerPaymentsTab extends ConsumerWidget {
  /// Sekme.
  const new({required this.customerId, super.key});

  /// Müşteri.
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final async = ref.watch(customerPaymentsProvider(customerId));
    final items = async.value;
    if (items == null) {
      return async.hasError
          ? LoadError(
              title: 'Ödemeler yüklenemedi',
              error: async.error,
              onRetry: () =>
                  ref.invalidate(customerPaymentsProvider(customerId)),
            )
          : const Loading();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        if (items.isEmpty)
          Text(
            'Henüz ödeme kaydı yok.',
            style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
          )
        else
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: r.cizgi),
                  _PaymentRow(payment: items[i]),
                ],
              ],
            ),
          ),
        Text(
          'Salonda alınan ödemelerin kaydıdır; OMVILA ödeme almaz.',
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
      ],
    );
  }
}

class _PaymentRow extends ConsumerWidget {
  const new({required this.payment});

  final PaymentView payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final p = payment;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    final day = toBranchDate(p.paidUtc, defaultTimeZone);
    return Padding(
      padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paymentItemLabel(p, defaultTimeZone),
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  '${_dayLabel(day, today)} '
                  '${formatTime(p.paidUtc, defaultTimeZone)}',
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: OmvilaBosluk.bosluk1,
            children: [
              Text(
                money(p.amount),
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
              TagPill(paymentMethodLabel(p.method), tone: TagTone.notr),
            ],
          ),
        ],
      ),
    );
  }
}

/// Değerlendirmeler sekmesi (MusteriKartiDegerlendirmeler): hizmet ve
/// personel, gün, yıldız, yorum ve verilmiş yanıt.
class CustomerReviewsTab extends ConsumerWidget {
  /// Sekme.
  const new({required this.customerId, super.key});

  /// Müşteri.
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final async = ref.watch(customerReviewsProvider(customerId));
    final items = async.value;
    if (items == null) {
      return async.hasError
          ? LoadError(
              title: 'Değerlendirmeler yüklenemedi',
              error: async.error,
              onRetry: () =>
                  ref.invalidate(customerReviewsProvider(customerId)),
            )
          : const Loading();
    }

    if (items.isEmpty) {
      return Text(
        'Henüz değerlendirme yok.',
        style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        for (final review in items)
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: OmvilaBosluk.bosluk2,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: OmvilaBosluk.bosluk3,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            [
                              if (review.serviceNames.isNotEmpty)
                                joinServiceNames(review.serviceNames),
                              if ((review.staffName ?? '').trim().isNotEmpty)
                                firstNameOf(review.staffName),
                            ].join(' · '),
                            style: OmvilaYazi.govdeGuclu.copyWith(
                              color: r.metin,
                            ),
                          ),
                          Text(
                            formatDate(
                              toBranchDate(review.createdUtc, defaultTimeZone),
                              DateStyle.dayMonth,
                            ),
                            style: OmvilaYazi.ikincil.copyWith(
                              color: r.metinIkincil,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Stars(rating: review.rating),
                  ],
                ),
                if ((review.comment ?? '').isNotEmpty)
                  Text(
                    review.comment!,
                    style: OmvilaYazi.govde.copyWith(color: r.metin),
                  ),
                if (review.reply case final reply?)
                  ReviewReplyBlock(reply: reply),
              ],
            ),
          ),
      ],
    );
  }
}

/// "Bugün", "Dün" veya "23 Kasım" (MusteriKartiOdemeler).
String _dayLabel(String day, String today) {
  final label = relativeDay(day, today);
  return RegExp(r'^\d').hasMatch(label)
      ? formatDate(day, DateStyle.dayMonth)
      : label;
}
