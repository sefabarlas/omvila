import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Sözleşme: en fazla 6 aşama, her biri 5–600 dk; hizmet 5–720 dk.
const maxStages = 6;

/// Kapora tutarı mı yüzde mi.
enum DepositKind {
  /// "Tutar".
  amount,

  /// "Yüzde".
  percent,
}

/// Formun hata verebilen alanları.
enum ServiceField {
  /// Hizmet adı.
  name,

  /// Kategori.
  category,

  /// Süre.
  duration,

  /// Fiyat.
  price,

  /// Kapora tutarı veya oranı.
  deposit,
}

/// Hizmet ekle/düzenle taslağı (HizmetEkle). Metin alanları yazıldığı gibi
/// tutulur; [validate] ve [toWrite] çevirir.
class ServiceDraft {
  /// Boş form (yeni hizmet); kategori ilk kategori, personel hepsi.
  new empty({required this.categoryId, required List<String> staffIds})
    : name = '',
      duration = '',
      price = '',
      priceDisplay = ServicePriceDisplayEnum.fixed,
      description = '',
      staffIds = {...staffIds},
      stages = [],
      depositMode = DepositRuleModeEnum.inherit,
      depositKind = DepositKind.amount,
      depositValue = '',
      isOnlineBookable = true;

  /// Düzenlenen hizmet: [resolved] şube fiyatıyla liste kaydı.
  new of(Service resolved)
    : name = resolved.name,
      categoryId = resolved.categoryId,
      duration = '${resolved.durationMinutes}',
      price = resolved.price.amountMinor == 0
          ? ''
          : moneyInputValue(resolved.price.amountMinor),
      priceDisplay = resolved.priceDisplay,
      description = resolved.description ?? '',
      staffIds = {...resolved.staffIds},
      stages = [...resolved.stages],
      depositMode = resolved.deposit.mode,
      depositKind = resolved.deposit.percent != null
          ? DepositKind.percent
          : DepositKind.amount,
      depositValue = resolved.deposit.amount != null
          ? moneyInputValue(resolved.deposit.amount!.amountMinor)
          : resolved.deposit.percent != null
          ? '${resolved.deposit.percent!.round()}'
          : '',
      isOnlineBookable = resolved.isOnlineBookable;

  /// Hizmet adı.
  String name;

  /// Kategori.
  String? categoryId;

  /// Süre (dakika, metin).
  String duration;

  /// Fiyat ("2.800").
  String price;

  /// Sabit veya "En az".
  ServicePriceDisplayEnum priceDisplay;

  /// Açıklama.
  String description;

  /// Kimler veriyor.
  Set<String> staffIds;

  /// Aşamalar.
  List<ServiceStage> stages;

  /// Kapora kuralı.
  DepositRuleModeEnum depositMode;

  /// Tutar mı yüzde mi.
  DepositKind depositKind;

  /// Tutar ("300") veya yüzde ("30").
  String depositValue;

  /// Online randevuya açık.
  bool isOnlineBookable;

  /// Aşamaların toplamı (dakika).
  int get stageTotal => stages.fold(0, (sum, s) => sum + s.durationMinutes);

  /// Alan hataları; boşsa form gönderilebilir. Kapora yalnız [depositOn]
  /// iken denetlenir (IBAN yoksa kapora istenemez).
  Map<ServiceField, String> validate({required bool depositOn}) {
    final minutes = int.tryParse(duration.trim());
    final amount = parseMoneyInput(price.trim());
    return {
      if (name.trim().isEmpty) ServiceField.name: 'Hizmet adını girin.',
      if (categoryId == null)
        ServiceField.category: 'Önce bir kategori ekleyin.',
      if (minutes == null || minutes < 5 || minutes > 720)
        ServiceField.duration: 'Süre 5 ile 720 dakika arasında olmalı.'
      else if (stages.isNotEmpty && stageTotal != minutes)
        ServiceField.duration:
            'Aşamalar toplamı ${formatDuration(stageTotal)}. '
            'Süre bu toplamla aynı olmalı.',
      if (amount == null)
        ServiceField.price: 'Fiyatı girin: 450 veya 85,50 gibi.',
      if (depositOn && depositMode == DepositRuleModeEnum.always)
        ServiceField.deposit: ?_depositError(),
    };
  }

  String? _depositError() {
    final text = depositValue.trim();
    if (depositKind == DepositKind.amount) {
      final amount = parseMoneyInput(text);
      return amount == null || amount == 0 ? 'Kapora tutarını girin.' : null;
    }

    final percent = int.tryParse(text);
    return percent == null || percent < 1 || percent > 100
        ? 'Yüzde 1 ile 100 arasında olmalı.'
        : null;
  }

  /// IBAN yokken ([depositOn] false) kapora değiştirilemez: düzenlenen
  /// hizmetin kuralı olduğu gibi, yeni hizmette "Genel ayar" gider.
  DepositRule _deposit({required bool depositOn, Service? base}) {
    if (!depositOn) {
      return base?.deposit ?? DepositRule(mode: DepositRuleModeEnum.inherit);
    }

    if (depositMode != DepositRuleModeEnum.always) {
      return DepositRule(mode: depositMode);
    }

    return depositKind == DepositKind.amount
        ? DepositRule(
            mode: DepositRuleModeEnum.always,
            amount: Money(
              amountMinor: parseMoneyInput(depositValue.trim())!,
              currency: MoneyCurrencyEnum.TRY,
            ),
          )
        : DepositRule(
            mode: DepositRuleModeEnum.always,
            percent: int.parse(depositValue.trim()),
          );
  }

  /// Yazma gövdesi. [base] düzenlenen hizmetin genel kaydıdır: formda
  /// olmayan alanlar (tampon, onay, ön bildirim, oda, sıra) korunur. Şubeye
  /// özel fiyat varsa ([keepBasePrice]) genel fiyat değişmez.
  ServiceWrite toWrite({
    required bool depositOn,
    Service? base,
    bool keepBasePrice = false,
  }) => ServiceWrite(
    categoryId: categoryId!,
    name: name.trim(),
    description: description.trim().isEmpty ? null : description.trim(),
    durationMinutes: int.parse(duration.trim()),
    price: keepBasePrice && base != null
        ? base.price
        : Money(
            amountMinor: parseMoneyInput(price.trim())!,
            currency: MoneyCurrencyEnum.TRY,
          ),
    priceDisplay: priceDisplay == ServicePriceDisplayEnum.startingFrom
        ? ServiceWritePriceDisplayEnum.startingFrom
        : ServiceWritePriceDisplayEnum.fixed,
    bufferBeforeMinutes: base?.bufferBeforeMinutes ?? 0,
    bufferAfterMinutes: base?.bufferAfterMinutes ?? 0,
    deposit: _deposit(depositOn: depositOn, base: base),
    requiresApproval: base?.requiresApproval,
    minNoticeMinutes: base?.minNoticeMinutes,
    maxAdvanceDays: base?.maxAdvanceDays,
    resourceTypeId: base?.resourceTypeId,
    isOnlineBookable: isOnlineBookable,
    isActive: base?.isActive ?? true,
    sortOrder: base?.sortOrder,
    stages: stages,
    staffIds: staffIds.toList(),
  );
}

/// Kapora satırının değeri: "Genel ayar", "Her zaman", "Yok".
String depositModeLabel(DepositRuleModeEnum mode) => switch (mode) {
  DepositRuleModeEnum.always => 'Her zaman',
  DepositRuleModeEnum.never => 'Yok',
  _ => 'Genel ayar',
};

/// Kaydın yazma gövdesi, yalnız durumu değişmiş (PUT tam gövde ister).
ServiceWrite withActive(Service s, {required bool active}) => ServiceWrite(
  categoryId: s.categoryId,
  name: s.name,
  description: s.description,
  durationMinutes: s.durationMinutes,
  price: s.price,
  priceDisplay: s.priceDisplay == ServicePriceDisplayEnum.startingFrom
      ? ServiceWritePriceDisplayEnum.startingFrom
      : ServiceWritePriceDisplayEnum.fixed,
  bufferBeforeMinutes: s.bufferBeforeMinutes,
  bufferAfterMinutes: s.bufferAfterMinutes,
  deposit: s.deposit,
  requiresApproval: s.requiresApproval,
  minNoticeMinutes: s.minNoticeMinutes,
  maxAdvanceDays: s.maxAdvanceDays,
  resourceTypeId: s.resourceTypeId,
  isOnlineBookable: s.isOnlineBookable,
  isActive: active,
  sortOrder: s.sortOrder,
  stages: s.stages,
  staffIds: s.staffIds,
);

/// `service_in_use` (409) yanıtının satırları (HizmetPasifEngel): satıştaki
/// paket, kalan paket seansı, sadakat kartı hediyesi.
List<(String, String)> serviceUsageRows(
  Map<String, dynamic> meta,
  String serviceName,
) {
  int count(String key) => switch (meta[key]) {
    final num n => n.toInt(),
    _ => 0,
  };
  final packages = switch (meta['packageNames']) {
    final List<Object?> names => names.whereType<String>().toList(),
    _ => const <String>[],
  };
  return [
    if (packages.isNotEmpty) ('Satıştaki paket', packages.join(', ')),
    if (count('remainingSessions') > 0)
      (
        'Kalan paket seansı',
        '${count('remainingSessions')} seans · '
            '${count('customerCount')} müşteri',
      ),
    if (meta['isLoyaltyReward'] == true || count('unusedRewardCount') > 0)
      ('Sadakat kartı hediyesi', serviceName),
  ];
}
