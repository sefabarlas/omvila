// Değerlendirmeler (Degerlendirmeler, DegerlendirmeYanit) test verisi;
// sözleşme örneğiyle aynı biçimde (gerçek kişi yok).
import 'appointment_fixtures.dart';

const eceReviewId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb001';

Map<String, Object?> reviewJson({
  String id = eceReviewId,
  String name = 'Ece Koç',
  int rating = 3,
  String? comment = 'İşlem güzeldi ama 20 dakika bekledim.',
  List<String> services = const ['Kaş ve kirpik'],
  String staff = 'Zeynep Aksoy',
  String createdUtc = '2026-11-22T10:00:00Z',
  Map<String, Object?>? reply,
}) => {
  'id': id,
  'appointmentId': '${id.substring(0, 32)}0a01',
  'branchId': branchId,
  'rating': rating,
  'comment': comment,
  'customer': {
    'brandCustomerId': '${id.substring(0, 32)}0b01',
    'fullName': name,
  },
  'serviceNames': services,
  'staffId': zeynepId,
  'staffName': staff,
  'createdUtc': createdUtc,
  'isPublished': true,
  'reply': reply,
};

/// Yanıt bekleyen iki değerlendirme.
Map<String, Object?> reviewPageJson({
  List<Map<String, Object?>>? items,
  int total = 214,
}) => {
  'items':
      items ??
      [
        reviewJson(),
        reviewJson(
          id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb002',
          name: 'Buse Kaya',
          rating: 5,
          comment: null,
          services: ['Keratin'],
          staff: 'Can Yücel',
          createdUtc: '2026-11-24T15:00:00Z',
        ),
      ],
  'nextCursor': null,
  'overview': {
    'averageRating': 4.8,
    'ratingCount': total,
    'totalCount': total,
    'awaitingReplyCount': total == 0 ? 0 : 2,
    'thisMonthCount': 31,
    'thisMonthInviteResponsePercent': 38,
    'topStaff': null,
  },
};

/// Müşteri kartı Değerlendirmeler sekmesi: yanıtlanmış bir değerlendirme.
Map<String, Object?> customerReviewsJson() => {
  'items': [
    reviewJson(
      name: 'Selin Öztürk',
      rating: 5,
      comment: 'Rengi tam istediğim gibi oldu.',
      services: ['Boya', 'Fön'],
      staff: 'Defne Yıldız',
      createdUtc: '2026-10-21T15:00:00Z',
      reply: {
        'text': 'Biz teşekkür ederiz, görüşmek üzere.',
        'repliedUtc': '2026-10-21T18:00:00Z',
        'repliedByName': null,
      },
    ),
  ],
  'nextCursor': null,
};
