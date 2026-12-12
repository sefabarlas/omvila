import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';
import 'package:share_plus/share_plus.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Abonelik ekranının verisi (subscription.manage, yalnız Owner).
typedef SubscriptionData = ({
  SubscriptionDetail detail,
  List<SubscriptionInvoice> invoices,
});

/// Abonelik ve son faturalar (Abonelik).
final FutureProvider<SubscriptionData> subscriptionProvider =
    FutureProvider.autoDispose<SubscriptionData>((ref) async {
      final api = ref.watch(apiProvider).getManageSubscriptionApi();
      final (detail, invoices) = await (
        _call(api.manageGetSubscription),
        _call(api.manageListInvoices),
      ).wait;
      return (detail: detail, invoices: invoices.items);
    });

/// Faturanın bilgi amaçlı PDF'i.
Future<Uint8List> fetchInvoicePdf(OmvilaApi api, String id) => _call(
  () => api.getManageSubscriptionApi().manageGetInvoicePdf(invoiceId: id),
);

/// Dosyayı sistem paylaşımıyla gönderir (testte sahte).
typedef ShareFile = Future<void> Function(
  Uint8List bytes,
  String fileName,
  String mimeType,
);

/// Dosya paylaşımı.
final shareFileProvider = Provider<ShareFile>(
  (ref) => (bytes, fileName, mimeType) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
      ),
    );
  },
);

const Map<BillingCycle, String> _cycle = {
  BillingCycle.monthly: 'aylık',
  BillingCycle.yearly: 'yıllık',
};

const Map<SubscriptionStatus, String> _statusWord = {
  SubscriptionStatus.trialing: 'deneme',
  SubscriptionStatus.active: 'etkin',
  SubscriptionStatus.pastDue: 'ödeme gecikti',
  SubscriptionStatus.readOnly: 'salt okunur',
  SubscriptionStatus.cancelled: 'iptal',
};

/// PLAN alt satırı (panelle aynı): "aylık · deneme".
String planDetail(SubscriptionDetail d) =>
    '${_cycle[d.billingCycle] ?? ''} · ${_statusWord[d.status] ?? ''}';

/// ŞUBE alt satırı: "1 dahil + 1 ek"; dahil boşsa sınırsız.
String branchDetail(SubscriptionDetailBranches b) {
  final included = b.included;
  if (included == null) {
    return 'sınırsız şube';
  }

  return b.extra > 0 ? '$included dahil + ${b.extra} ek' : '$included dahil';
}

/// PERSONEL alt satırı; sınır tanımlı değilse yazılmaz (S-14).
String? staffDetail(SubscriptionDetailStaff s) =>
    s.limit == null ? null : '${s.limit} kişiye kadar dahil';

/// Fatura dönemi: tam takvim ayıysa "Ekim 2026", değilse "1 Kas – 30 Kas
/// 2026".
String invoicePeriod(SubscriptionInvoice i) {
  final start = localDateOf(i.periodStart);
  final end = localDateOf(i.periodEnd);
  if (start.substring(0, 7) == end.substring(0, 7) && start.endsWith('-01')) {
    return formatDate(start, DateStyle.monthYear);
  }

  return '${formatDate(start, DateStyle.dayMonthShort)} – '
      '${formatDate(end, DateStyle.dayMonthShort)} ${end.substring(0, 4)}';
}

/// Abonelik şeridi (panelle aynı metinler); gösterilmeyecekse null.
({String title, String? body, bool warn})? subscriptionStrip(
  SubscriptionDetail d,
  String today,
) {
  switch (d.status) {
    case SubscriptionStatus.trialing:
      final end = d.trialEndsOn;
      if (end == null) {
        return null;
      }

      final days = daysBetween(today, localDateOf(end));
      return (
        title: days > 0
            ? 'Deneme sürenizin bitmesine $days gün var.'
            : 'Deneme süreniz bugün bitiyor.',
        body:
            'Havale ile ödeyin; ödeme eşleşince abonelik deneme bitince '
            'kesintisiz devam eder.',
        warn: false,
      );
    case SubscriptionStatus.pastDue:
      final on = d.readOnlyOn;
      final left = on == null ? null : daysBetween(today, localDateOf(on));
      final when = left == null
          ? 'Havale ile ödemezseniz'
          : left > 0
          ? '$left gün içinde havale ile ödemezseniz'
          : 'Bugün havale ile ödemezseniz';
      return (
        title: 'Abonelik ödemesi alınamadı.',
        body: '$when uygulama salt okunur olur ve online randevu kapanır.',
        warn: true,
      );
    case SubscriptionStatus.readOnly:
    case SubscriptionStatus.cancelled:
      return (
        title: 'Salon salt okunur',
        body:
            'Randevularınız ve verileriniz duruyor; yeni randevu, online '
            'rezervasyon ve elle SMS kapalı.',
        warn: true,
      );
    case SubscriptionStatus.active:
    case SubscriptionStatus.unknownDefaultOpenApi:
      return null;
  }
}
