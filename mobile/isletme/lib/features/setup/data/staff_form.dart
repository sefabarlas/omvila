import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Personel formunun alanları (hata eşlemesi).
enum StaffField {
  /// Ad soyad.
  fullName,

  /// Cep telefonu.
  phone,
}

/// Rol adı (StaffSummary, StaffDetail; salon paneliyle aynı sözcükler).
String staffRoleLabel(String? role) => switch (role) {
  'Owner' => 'İşletme sahibi',
  'BranchManager' => 'Şube yöneticisi',
  _ => 'Personel',
};

/// "%22", "%12,5".
String formatPercentValue(num value) {
  final text = value == value.roundToDouble()
      ? '${value.round()}'
      : '$value'.replaceFirst('.', ',');
  return '%$text';
}

/// "22", "12,5" → sayı; boş → null. 0–100 dışı veya geçersiz → NaN değil,
/// [FormatException].
num? parsePercentInput(String input) {
  final text = input.trim().replaceFirst('%', '').replaceFirst(',', '.');
  if (text.isEmpty) {
    return null;
  }

  final value = num.tryParse(text);
  if (value == null || value < 0 || value > 100) {
    throw const FormatException('Yüzde 0 ile 100 arasında olmalı.');
  }

  return value;
}

/// Prim (PersonelPrim): hizmet ve satış primi yüzdesi.
typedef Commission = ({num service, num sale});

/// Kişiye özel hizmet ayarı (PersonelHizmetAyar): süre ve ek ücret; ikisi de
/// boşsa hizmetinki geçerli.
typedef ServiceOverride = ({int? durationMinutes, int? surchargeMinor});

/// Personel ekle formu (PersonelEkle).
class StaffDraft {
  /// Boş form; [calendarColor] kullanılmayan ilk renk.
  new({required this.calendarColor});

  /// Ad soyad.
  String fullName = '';

  /// Cep telefonu (girilen biçimde).
  String phone = '';

  /// Unvan.
  String title = '';

  /// Rol.
  StaffCreateRoleEnum role = StaffCreateRoleEnum.staff;

  /// Takvim rengi (hex).
  String calendarColor;

  /// Verdiği hizmetler ve kişiye özel ayarları.
  final Map<String, ServiceOverride> services = {};

  /// Hizmet primi (yüzde).
  num serviceCommissionPercent = 0;

  /// Satış primi (yüzde).
  num saleCommissionPercent = 0;

  /// Online randevuya açık.
  bool isBookableOnline = true;

  /// Davet SMS'i (telefon girilmişse).
  bool sendInvite = true;

  /// Doğrulama: alan → mesaj; boşsa geçerli.
  Map<StaffField, String> validate() => {
    if (fullName.trim().length < 2) StaffField.fullName: 'Ad soyadı girin.',
    if (phone.trim().isNotEmpty && parseMobilePhone(phone) == null)
      StaffField.phone: 'Cep telefonu 10 haneli olmalı: 0538 274 19 05',
  };

  /// İstek gövdesi; saatler şubeden kopyalanır.
  StaffCreate toCreate(String branchId) {
    final e164 = phone.trim().isEmpty ? null : parseMobilePhone(phone);
    final title = this.title.trim();
    return StaffCreate(
      fullName: fullName.trim(),
      phone: e164,
      title: title.isEmpty ? null : title,
      role: role,
      calendarColor: calendarColor,
      branchIds: [branchId],
      services: [
        for (final MapEntry(key: id, value: o) in services.entries)
          StaffServiceAssignment(
            serviceId: id,
            durationOverrideMinutes: o.durationMinutes,
            surcharge: o.surchargeMinor == null
                ? null
                : Money(
                    amountMinor: o.surchargeMinor!,
                    currency: MoneyCurrencyEnum.TRY,
                  ),
          ),
      ],
      serviceCommissionPercent: serviceCommissionPercent,
      saleCommissionPercent: saleCommissionPercent,
      isBookableOnline: isBookableOnline,
      sendInvite: e164 != null && sendInvite,
    );
  }
}
