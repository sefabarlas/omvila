import 'package:omvila_api/omvila_api.dart';

/// İşletme türleri ve etiketleri (kayıt ve İşletme bilgileri; salon paneli
/// `shared/industries.ts` ile aynı sıra ve ad).
const industryLabels = <IndustryCode, String>{
  IndustryCode.hairSalon: 'Kuaför',
  IndustryCode.barber: 'Berber',
  IndustryCode.beauty: 'Güzellik salonu',
  IndustryCode.nail: 'Tırnak',
  IndustryCode.spa: 'Spa ve masaj',
  IndustryCode.dietitian: 'Diyetisyen',
  IndustryCode.tattoo: 'Dövme ve piercing',
  IndustryCode.petGrooming: 'Pet kuaförü',
  IndustryCode.personalTraining: 'Kişisel antrenör',
  IndustryCode.tutoring: 'Özel ders',
  IndustryCode.photography: 'Fotoğraf stüdyosu',
  IndustryCode.consulting: 'Danışmanlık ve koçluk',
  IndustryCode.other: 'Diğer',
};
