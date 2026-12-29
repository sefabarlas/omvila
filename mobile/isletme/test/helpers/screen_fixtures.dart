// Kapıda sıra, müşteriler, bildirimler, profil ve bildirim ayarları test
// verisi; sözleşme örnekleri ve tasarım ekranlarıyla aynı (gerçek kişi yok).
import 'appointment_fixtures.dart';

Map<String, Object?> _money(int minor) => {
  'amountMinor': minor,
  'currency': 'TRY',
};

/// Kapıda sıra bileti.
const okanTicketId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb001';
const muratTicketId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb002';
const emreTicketId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb003';

Map<String, Object?> _ticket({
  required String id,
  required int number,
  required String name,
  required String joinedUtc,
  String? serviceId = kesimId,
  String? serviceName = 'Saç kesimi',
  String? staffId = zeynepId,
  String? staffName = 'Zeynep Aksoy',
  String status = 'Waiting',
}) => {
  'id': id,
  'branchId': branchId,
  'queueDate': '2026-11-25',
  'queueNumber': number,
  'status': status,
  'customerName': name,
  'brandCustomerId': null,
  'phoneMasked': null,
  'serviceId': serviceId,
  'serviceName': serviceName,
  'preferredStaffId': staffId,
  'preferredStaffName': staffName,
  'joinedUtc': joinedUtc,
  'estimatedWaitMinutes': 0,
  'appointmentId': null,
  'version': 'w$number',
};

/// Sıra (Sira): üç kişi, yeni gelen için ~35 dk; [empty] SiraBos.
Map<String, Object?> walkInQueueJson({bool empty = false}) => {
  'branchId': branchId,
  'date': '2026-11-25',
  'timeZone': 'Europe/Istanbul',
  'generatedUtc': '2026-11-25T09:10:00Z',
  'items': empty
      ? <Object>[]
      : [
          _ticket(
            id: okanTicketId,
            number: 1,
            name: 'Okan Er',
            joinedUtc: '2026-11-25T08:58:00Z',
          ),
          _ticket(
            id: muratTicketId,
            number: 2,
            name: 'Murat Çelik',
            joinedUtc: '2026-11-25T09:02:00Z',
            serviceName: 'Sakal',
            serviceId: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5d38',
            staffId: null,
            staffName: null,
          ),
          _ticket(
            id: emreTicketId,
            number: 3,
            name: 'Emre Yavuz',
            joinedUtc: '2026-11-25T09:08:00Z',
          ),
        ],
  'waitingCount': empty ? 0 : 3,
  'oldestJoinedUtc': empty ? null : '2026-11-25T08:58:00Z',
  'estimatedWaitMinutesForNew': empty ? 0 : 35,
  'servedCount': 7,
  'nextQueueNumber': empty ? 1 : 4,
};

/// "Sıraya ekle" yanıtı (sunucunun verdiği numara).
Map<String, Object?> createdTicketJson() => _ticket(
  id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb004',
  number: 11,
  name: 'Burak',
  joinedUtc: '2026-11-25T09:10:00Z',
);

/// "Başlat" yanıtı.
Map<String, Object?> startedJson(String ticketId) => {
  'ticket': {
    ..._ticket(
      id: ticketId,
      number: 1,
      name: 'Okan Er',
      joinedUtc: '2026-11-25T08:58:00Z',
      status: 'Served',
    ),
  },
  'appointment': confirmedJson(),
};

/// Müşteri kartındaki kişi (Selin Öztürk).
const String selinId = customerId;

/// Yeni müşteri (Deniz Acar).
const denizId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b20';

/// Müşteri özeti; [staff] personel rolü (telefon maskeli, tam numara yok).
Map<String, Object?> selinJson({bool staff = false}) => {
  'id': selinId,
  'fullName': 'Selin Öztürk',
  if (!staff) 'phone': '+905321234521',
  'phoneMasked': '0532 *** ** 21',
  'visitCount': 12,
  'noShowCount': 0,
  'lastVisitOn': '2026-11-21',
  'nextAppointmentUtc': '2026-11-25T07:30:00Z',
  'totalSpent': _money(1486000),
  'isNew': false,
  'isNoShowRisk': false,
  'tags': ['Düzenli', 'Ürün tercihi var'],
  'notes': 'Boya: 7.1, %6 oksidan. Amonyaksız ürün tercih ediyor.',
};

/// MusteriKartiYeni.
Map<String, Object?> denizJson() => {
  'id': denizId,
  'fullName': 'Deniz Acar',
  'phoneMasked': '0532 *** ** 18',
  'visitCount': 0,
  'noShowCount': 0,
  'lastVisitOn': null,
  'nextAppointmentUtc': '2026-11-25T09:00:00Z',
  'isNew': true,
  'isNoShowRisk': false,
  'tags': ['Yeni müşteri'],
  'notes': null,
};

/// Müşteri listesi (Musteriler); [staff] telefon maskeli.
Map<String, Object?> customerListJson({
  bool staff = false,
  String? nextCursor,
}) => {
  'items': [
    selinJson(staff: staff),
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b14',
      'fullName': 'Gizem Arslan',
      'phoneMasked': '0533 *** ** 40',
      'visitCount': 3,
      'noShowCount': 2,
      'nextAppointmentUtc': '2026-11-25T11:30:00Z',
      'isNew': false,
      'isNoShowRisk': true,
      'tags': ['2 kez gelmedi'],
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b15',
      'fullName': 'Buse Kaya',
      'phoneMasked': '0535 *** ** 77',
      'visitCount': 9,
      'noShowCount': 0,
      'lastVisitOn': '2026-11-12',
      'isNew': false,
      'isNoShowRisk': false,
      'tags': <String>[],
    },
  ],
  'nextCursor': nextCursor,
};

/// İkinci sayfa.
Map<String, Object?> customerListPage2Json() => {
  'items': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b16',
      'fullName': 'Nur Ateş',
      'phoneMasked': '0536 *** ** 12',
      'visitCount': 0,
      'noShowCount': 0,
      'isNew': true,
      'isNoShowRisk': false,
      'tags': ['Yeni'],
    },
  ],
  'nextCursor': null,
};

/// Boş sayfa.
const Map<String, Object?> emptyPageJson = {
  'items': <Object>[],
  'nextCursor': null,
};

/// Kart geçmişi.
Map<String, Object?> customerAppointmentsJson() => {
  'items': [
    {
      'appointmentId': checkedInId,
      'branchId': branchId,
      'startUtc': '2026-11-25T07:30:00Z',
      'status': 'CheckedIn',
      'displayStatus': 'CheckedIn',
      'serviceNames': ['Boya', 'Fön'],
      'staffNames': ['Defne Kaya'],
      'staffIds': [defneId],
      'total': _money(144000),
    },
    {
      'appointmentId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d09',
      'branchId': branchId,
      'startUtc': '2026-10-21T11:00:00Z',
      'status': 'Completed',
      'displayStatus': 'Completed',
      'serviceNames': ['Fön'],
      'staffNames': ['Defne Kaya'],
      'staffIds': [defneId],
      'total': _money(19000),
    },
    {
      'appointmentId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d08',
      'branchId': branchId,
      'startUtc': '2026-09-12T11:00:00Z',
      'status': 'Completed',
      'displayStatus': 'Completed',
      'serviceNames': ['Saç kesimi'],
      'staffNames': ['Defne Kaya'],
      'staffIds': [defneId],
      'total': _money(45000),
    },
  ],
  'nextCursor': null,
};

/// Yeni müşterinin yaklaşan ilk randevusu.
Map<String, Object?> denizAppointmentsJson() => {
  'items': [
    {
      'appointmentId': pendingDenizId,
      'branchId': branchId,
      'startUtc': '2026-11-25T09:00:00Z',
      'status': 'PendingApproval',
      'displayStatus': 'PendingApproval',
      'serviceNames': ['Saç kesimi'],
      'staffNames': ['Can Yücel'],
      'staffIds': [canId],
      'total': _money(45000),
    },
  ],
  'nextCursor': null,
};

/// Bildirimdeki onay bekleyen talep.
const pendingDenizId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a61';

/// Bildirimler (sözleşme örneği + kapora + dünden eşleşme).
Map<String, Object?> notificationsJson({bool empty = false}) => {
  'unreadCount': empty ? 0 : 3,
  'nextCursor': null,
  'items': empty
      ? <Object>[]
      : [
          {
            'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b01',
            'event': 'staff.approval_needed',
            'title': 'Yeni online randevu',
            'body': 'Pınar Yalçın · Cilt bakımı, 16:00 · Zeynep.',
            'createdUtc': '2026-11-25T09:02:00Z',
            'readUtc': null,
            'branchId': branchId,
            'target': {
              'type': 'Appointment',
              'id': pendingDenizId,
              'holdExpiresUtc': '2026-11-25T10:45:00Z',
            },
          },
          {
            'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b04',
            'event': 'staff.deposit_reported',
            'title': 'Kapora bekleniyor',
            'body':
                'Gizem Arslan · Fön, 14:30. Müşteri havaleyi yaptığını '
                'bildirdi; gelince işaretleyin.',
            'createdUtc': '2026-11-25T08:52:00Z',
            'readUtc': null,
            'branchId': branchId,
            'target': {'type': 'Deposit', 'id': depositId},
          },
          {
            'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b02',
            'event': 'staff.appointment_changed',
            'title': 'Müşteri iptal etti',
            'body': 'Hande Er · Saç kesimi, 15:00 · Mert. Saat yeniden açıldı.',
            'createdUtc': '2026-11-25T07:15:00Z',
            'readUtc': null,
            'branchId': branchId,
            'target': {'type': 'Calendar', 'id': confirmedId},
          },
          {
            'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b03',
            'event': 'staff.walkin_queue',
            'title': 'Kapıda sıra',
            'body': 'Sırada 3 kişi var.',
            'createdUtc': '2026-11-24T15:20:00Z',
            'readUtc': '2026-11-24T15:30:00Z',
            'branchId': branchId,
            'target': {'type': 'WalkInQueue', 'id': null},
          },
        ],
};

/// Primim (sözleşme örneği; Defne Kaya).
Map<String, Object?> commissionJson() => {
  'staffId': defneId,
  'staffName': 'Defne Kaya',
  'timeZone': 'Europe/Istanbul',
  'month': '2026-11',
  'from': '2026-11-01',
  'to': '2026-11-25',
  'totalMinor': 684000,
  'serviceRevenueMinor': 2850000,
  'currency': 'TRY',
  'appointmentCount': 94,
  'noShowPercent': 4,
  'averageRating': 4.9,
  'daily': [
    {'date': '2026-11-24', 'amountMinor': 42000},
    {'date': '2026-11-25', 'amountMinor': 9000},
  ],
  'thisWeek': [
    {'date': '2026-11-24', 'amountMinor': 42000, 'appointmentCount': 6},
    {'date': '2026-11-25', 'amountMinor': 9000, 'appointmentCount': 9},
  ],
  'entries': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d10',
      'type': 'Service',
      'amountMinor': 9000,
      'status': 'Accrued',
      'occurredUtc': '2026-11-25T06:30:00Z',
      'customerName': 'Ayşe Yılmaz',
      'description': 'Saç kesimi',
      'appointmentId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d03',
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d11',
      'type': 'Service',
      'amountMinor': 42000,
      'status': 'Accrued',
      'occurredUtc': '2026-11-24T14:00:00Z',
      'customerName': 'Buse Kaya',
      'description': 'Keratin',
      'appointmentId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d04',
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d12',
      'type': 'Service',
      'amountMinor': 19000,
      'status': 'Approved',
      'occurredUtc': '2026-11-20T10:00:00Z',
      'customerName': 'Derya Şahin',
      'description': 'Fön',
      'appointmentId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d05',
    },
  ],
  'nextAccrual': {'appointmentId': checkedInId, 'customerName': 'Selin Öztürk'},
};

/// Kişisel bildirim tercihleri (sözleşme örneği).
Map<String, Object?> preferencesJson({String version = 'W/"412"'}) => {
  'newOnlineAppointment': true,
  'cancellationAndReschedule': true,
  'customerCheckedIn': false,
  'walkInQueue': true,
  'newReview': true,
  'dailySummary': false,
  'dailySummaryLocalTime': '20:00',
  'quietHoursEnabled': true,
  'quietHoursStartLocal': '22:00',
  'quietHoursEndLocal': '08:00',
  'version': version,
};

/// Profilim (sözleşme örneği; gerçek kişi yok).
Map<String, Object?> myProfileJson({
  bool canEditTitle = true,
  String? photoUrl,
  String version = '7',
  String fullName = 'Defne Kaya',
  String? title = 'Kurucu · kuaför',
}) => {
  'staffId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e41',
  'fullName': fullName,
  'title': title,
  'photoUrl': photoUrl,
  'phone': '+905321234567',
  'canEditTitle': canEditTitle,
  'version': version,
};

/// Marka (manageGetBrand; yalnız gerekli alanlar dolu).
Map<String, Object?> brandJson({
  String version = '3',
  String? logoUrl,
  int gallery = 0,
}) => {
  'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f0002',
  'name': 'Kuaför Defne',
  'slug': 'kuafor-defne',
  'industryCode': 'hair_salon',
  'status': 'Active',
  'logoUrl': logoUrl,
  'gallery': [
    for (var i = 1; i <= gallery; i++)
      {'id': galleryPhotoId(i), 'url': 'https://img.test/gallery/$i.jpg'},
  ],
  'version': version,
};

/// Galeri fotoğrafının kimliği (1'den).
String galleryPhotoId(int n) =>
    '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6a${n.toString().padLeft(2, '0')}';

/// Personel ayrıntısı (fotoğraf yükleme yanıtı).
Map<String, Object?> staffDetailJson({
  String version = '8',
  String? photoUrl,
}) => {
  'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e41',
  'fullName': 'Defne Kaya',
  'photoUrl': photoUrl,
  'calendarColor': '#0F6E5C',
  'isBookableOnline': true,
  'isActive': true,
  'branchIds': ['0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01'],
  'serviceCommissionPercent': 0,
  'saleCommissionPercent': 0,
  'services': <Object?>[],
  'workingHours': <Object?>[],
  'version': version,
};

/// Şube (manageGetBranch).
Map<String, Object?> branchJson({
  String version = '4',
  String name = 'Kadıköy',
  String? phone = '+902164187705',
}) => {
  'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'name': name,
  'slug': 'kadikoy',
  'addressLine': 'Moda Cad. 42',
  'district': 'Kadıköy',
  'city': 'İstanbul',
  'postalCode': '34710',
  'latitude': 40.98,
  'longitude': 29.03,
  'phone': phone,
  'email': null,
  'timeZone': 'Europe/Istanbul',
  'slotIntervalMinutes': 15,
  'isActive': true,
  'version': version,
};

/// Haftalık saatler (manageGetBranchWorkingHours; CalismaSaatleri).
Map<String, Object?> weeklyHoursJson({String version = '7'}) => {
  'days': [
    {
      'dayOfWeek': 2,
      'intervals': [
        {'start': '10:00', 'end': '13:00'},
        {'start': '14:00', 'end': '20:00'},
      ],
    },
    for (final day in [3, 4])
      {
        'dayOfWeek': day,
        'intervals': [
          {'start': '10:00', 'end': '20:00'},
        ],
      },
    {
      'dayOfWeek': 5,
      'intervals': [
        {'start': '10:00', 'end': '02:00'},
      ],
    },
    {
      'dayOfWeek': 6,
      'intervals': [
        {'start': '09:00', 'end': '19:00'},
      ],
    },
  ],
  'latestNextDayEnd': '04:00',
  'version': version,
};

/// Özel günler (manageListBranchOverrides).
Map<String, Object?> overridesJson() => {
  'items': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7001',
      'date': '2026-12-31',
      'kind': 'ShortDay',
      'isClosed': false,
      'intervals': [
        {'start': '10:00', 'end': '16:00'},
      ],
      'note': 'Erken kapanış',
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7002',
      'date': '2027-01-01',
      'kind': 'Holiday',
      'isClosed': true,
      'note': 'Yılbaşı',
    },
  ],
};

const _sacId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8001';
const _renkId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8002';
const _bakimId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8003';

/// Hizmet kategorileri (manageListServiceCategories).
Map<String, Object?> categoriesJson() => {
  'items': [
    for (final (n, (id, name)) in const [
      (_sacId, 'Saç'),
      (_renkId, 'Renk'),
      (_bakimId, 'Bakım'),
    ].indexed)
      {
        'id': id,
        'name': name,
        'sortOrder': n,
        'isActive': true,
        'serviceCount': 2,
      },
  ],
};

Map<String, Object?> _catalogService(
  int n,
  String name,
  String category,
  int minutes,
  int price, {
  String display = 'Fixed',
  Map<String, Object?> deposit = const {'mode': 'Inherit'},
  bool staged = false,
  bool online = true,
}) => {
  'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f81${n.toString().padLeft(2, '0')}',
  'categoryId': category,
  'name': name,
  'durationMinutes': minutes,
  'price': {'amountMinor': price, 'currency': 'TRY'},
  'priceDisplay': display,
  'bufferBeforeMinutes': 0,
  'bufferAfterMinutes': 0,
  'deposit': deposit,
  'isOnlineBookable': online,
  'isActive': true,
  'stages': [
    if (staged) ...[
      {'name': 'Uygulama', 'durationMinutes': 45, 'staffBusy': true},
      {'name': 'Bekleme', 'durationMinutes': 40, 'staffBusy': false},
      {'name': 'Yıkama ve fön', 'durationMinutes': 35, 'staffBusy': true},
    ],
  ],
  'staffIds': <String>[],
  'version': 'v1',
};

/// Hizmetler ekranı (manageListServices, şube fiyatlarıyla).
Map<String, Object?> catalogServicesJson() => {
  'items': [
    _catalogService(1, 'Saç kesimi', _sacId, 45, 45000),
    _catalogService(2, 'Fön', _sacId, 30, 19000),
    _catalogService(
      3,
      'Boya',
      _renkId,
      120,
      125000,
      display: 'StartingFrom',
      staged: true,
    ),
    _catalogService(
      4,
      'Balyaj',
      _renkId,
      180,
      280000,
      display: 'StartingFrom',
      deposit: {'mode': 'Always', 'percent': 30},
    ),
    _catalogService(
      5,
      'Keratin',
      _bakimId,
      150,
      240000,
      deposit: {
        'mode': 'Always',
        'amount': {'amountMinor': 30000, 'currency': 'TRY'},
      },
    ),
    _catalogService(6, 'Gelin başı', _sacId, 180, 0, online: false),
  ],
};

/// Pasif hizmetler (HizmetlerPasif).
List<Object?> inactiveServicesJson() => [
  {..._catalogService(7, 'Perma', _sacId, 120, 140000), 'isActive': false},
  {
    ..._catalogService(8, 'Kaş laminasyonu', _bakimId, 45, 70000),
    'isActive': false,
  },
];

/// Kuaför hazır listesi (manageListServiceTemplates).
Map<String, Object?> templatesJson() => {
  'items': [
    for (final (n, (category, name, minutes)) in const [
      ('Saç', 'Saç kesimi', 45),
      ('Saç', 'Fön', 30),
      ('Saç', 'Topuz', 60),
      ('Renk', 'Boya', 120),
      ('Renk', 'Balyaj', 180),
      ('Renk', 'Dip boya', 90),
      ('Bakım', 'Keratin', 150),
      ('Bakım', 'Saç bakımı', 45),
    ].indexed)
      {
        'id':
            '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f82${n.toString().padLeft(2, '0')}',
        'categoryName': category,
        'name': name,
        'defaultDurationMinutes': minutes,
      },
  ],
};

/// Ekip (Personel): sahip, personel, şube yöneticisi, online kapalı stajyer.
const ({String owner, String mert, String zeynep, String can}) teamIds = (
  owner: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e41',
  mert: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e42',
  zeynep: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e43',
  can: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e44',
);

Map<String, Object?> _member(
  String id,
  String name,
  String role, {
  String? title,
  String color = '#14857A',
  bool online = true,
}) => {
  'id': id,
  'fullName': name,
  'title': title,
  'calendarColor': color,
  'isBookableOnline': online,
  'isActive': true,
  'branchIds': ['0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01'],
  'role': role,
  'membershipStatus': 'Active',
};

/// Personel listesi (manageListStaff); [onlyOwner] PersonelBos.
Map<String, Object?> teamJson({bool onlyOwner = false}) => {
  'items': [
    _member(teamIds.owner, 'Defne Kaya', 'Owner', title: 'Kurucu · kuaför'),
    if (!onlyOwner) ...[
      _member(
        teamIds.mert,
        'Mert Demir',
        'Staff',
        title: 'Berber',
        color: '#D85E40',
      ),
      _member(
        teamIds.zeynep,
        'Zeynep Aksoy',
        'BranchManager',
        title: 'Renk uzmanı',
        color: '#9C8566',
      ),
      _member(
        teamIds.can,
        'Can Yücel',
        'Staff',
        title: 'Stajyer',
        color: '#2F6BB8',
        online: false,
      ),
    ],
  ],
};

/// Bu haftanın prim raporu (manageGetCommissionReport); Can'ın satırı yok.
Map<String, Object?> teamCommissionJson() => {
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'from': '2026-11-23',
  'to': '2026-11-25',
  'currency': 'TRY',
  'totalCommissionMinor': 0,
  'items': [
    for (final (id, name, count) in [
      (teamIds.owner, 'Defne Kaya', 38),
      (teamIds.mert, 'Mert Demir', 31),
      (teamIds.zeynep, 'Zeynep Aksoy', 27),
    ])
      {
        'staffId': id,
        'staffName': name,
        'appointmentCount': count,
        'serviceRevenueMinor': 0,
        'serviceCommissionPercent': 0,
        'serviceCommissionMinor': 0,
        'saleCommissionMinor': 0,
        'totalCommissionMinor': 0,
      },
  ],
};

/// Genel bakış (manageGetOverview): haftalık doluluk.
Map<String, Object?> teamOverviewJson() => {
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'branchName': 'Kadıköy',
  'timeZone': 'Europe/Istanbul',
  'date': '2026-11-25',
  'generatedUtc': '2026-11-25T09:10:00Z',
  'todayRevenue': _money(0),
  'todayAppointmentCount': 0,
  'pendingApproval': null,
  'walkIns': null,
  'weeklyOccupancy': {
    'weekStart': '2026-11-23',
    'percent': 74,
    'previousWeekPercent': null,
    'staff': [
      for (final (id, name, percent) in [
        (teamIds.owner, 'Defne Kaya', 86),
        (teamIds.mert, 'Mert Demir', 72),
        (teamIds.zeynep, 'Zeynep Aksoy', 68),
        (teamIds.can, 'Can Yücel', 30),
      ])
        {
          'staffId': id,
          'staffName': name,
          'calendarColor': '#14857A',
          'percent': percent,
        },
    ],
  },
};

/// Mert'in kaydı (manageGetStaff): Saç kesimi ve Fön (Fön'de özel süre ve
/// prim), Salı–Perşembe 10:00–19:00, Cumartesi 09:00–18:00.
Map<String, Object?> mertDetailJson({
  String role = 'Staff',
  bool online = true,
  String? phone,
}) => {
  ..._member(
    teamIds.mert,
    'Mert Demir',
    role,
    title: 'Berber',
    color: '#D85E40',
    online: online,
  ),
  'phoneMasked': '0538 *** ** 05',
  'phone': ?phone,
  'serviceCommissionPercent': 22,
  'saleCommissionPercent': 10,
  'services': [
    {'serviceId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8101'},
    {
      'serviceId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8102',
      'durationOverrideMinutes': 40,
      'surcharge': _money(5000),
      'commissionPercentOverride': 30,
    },
  ],
  'workingHours': [
    {
      'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
      'hours': {
        'version': 'W/"h4"',
        'days': [
          for (final d in [2, 3, 4])
            {
              'dayOfWeek': d,
              'intervals': [
                {'start': '10:00', 'end': '19:00'},
              ],
            },
          {
            'dayOfWeek': 6,
            'intervals': [
              {'start': '09:00', 'end': '18:00'},
            ],
          },
        ],
      },
    },
  ],
  'version': 'W/"s9"',
};

/// Mert'in yaklaşan izni (manageListTimeOff): 24–26 Aralık yıllık izin.
Map<String, Object?> mertTimeOffJson() => {
  'items': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5f01',
      'staffId': teamIds.mert,
      'type': 'Leave',
      'startUtc': '2026-12-23T21:00:00Z',
      'endUtc': '2026-12-26T21:00:00Z',
      'isAllDay': true,
    },
  ],
};

Map<String, Object?> _mertBlock(
  String appointment,
  String item,
  String start,
  String end, {
  String status = 'Confirmed',
}) => {
  'appointmentId': appointment,
  'itemId': item,
  'staffId': teamIds.mert,
  'startUtc': start,
  'endUtc': end,
  'status': status,
  'displayStatus': status,
  'customerName': 'Derya Şahin',
  'serviceName': 'Saç kesimi',
  'isRecurring': false,
  'segments': <Object?>[],
};

/// 25 Kasım takvimi (izin uyarısı): iki kalemli bir randevu 13:00–14:00,
/// bir randevu 17:00, iptal edilmiş bir randevu.
Map<String, Object?> mertCalendarJson() => {
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'timeZone': 'Europe/Istanbul',
  'from': '2026-11-25',
  'to': '2026-11-25',
  'staff': <Object?>[],
  'days': <Object?>[],
  'timeOffs': <Object?>[],
  'appointments': [
    _mertBlock('a1', 'i1', '2026-11-25T10:00:00Z', '2026-11-25T10:30:00Z'),
    _mertBlock('a1', 'i2', '2026-11-25T10:30:00Z', '2026-11-25T11:00:00Z'),
    _mertBlock('a2', 'i3', '2026-11-25T14:00:00Z', '2026-11-25T15:00:00Z'),
    _mertBlock(
      'a3',
      'i4',
      '2026-11-25T11:00:00Z',
      '2026-11-25T12:00:00Z',
      status: 'Cancelled',
    ),
  ],
};

/// Kapora hesabı: tanımlı (maskeli IBAN) veya tanımsız (varsayılanlar).
Map<String, Object?> bankAccountJson({bool configured = true}) => {
  'configured': configured,
  'isActive': configured,
  if (configured) ...{
    'accountHolderName': 'Defne Kaya',
    'bankName': 'Ziraat Bankası',
    'ibanMasked': 'TR29 •••• 6789 01',
    'ibanLast4': '8901',
  },
  'transferCodePrefix': 'OMV',
  'transferWindowMinutes': 120,
  'version': configured ? 'W/"5521"' : 'W/"0"',
};

/// Müşteri kartı "SMS gönder" (MusteriSms): iki uygun, bir pasif şablon.
Map<String, Object?> customerSmsOptionsJson({int balance = 842}) => {
  'creditBalance': balance,
  'templates': [
    {
      'template': 'AppointmentReminder',
      'available': true,
      'appointmentId': '0193a1b2-7c4d-7e00-9a11-3f5e2a6b8c01',
      'appointmentStartUtc': '2026-11-26T12:00:00Z',
      'timeZone': 'Europe/Istanbul',
      'previewText':
          "Hatırlatma: 26 Kasım 15:00'te Kuaför Defne'de "
          'randevunuz var.',
      'credits': 1,
    },
    {
      'template': 'AppointmentLink',
      'available': true,
      'appointmentId': '0193a1b2-7c4d-7e00-9a11-3f5e2a6b8c01',
      'appointmentStartUtc': '2026-11-26T12:00:00Z',
      'timeZone': 'Europe/Istanbul',
      'previewText': 'Kuaför Defne: randevunuzun ayrıntısı.',
      'credits': 2,
    },
    {
      'template': 'DepositReminder',
      'available': false,
      'unavailableReason': 'NoEligibleAppointment',
    },
  ],
};
