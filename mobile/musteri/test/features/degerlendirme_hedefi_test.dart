import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/features/appointments/data/appointments_repository.dart';

// Uygulama içi Değerlendir başlığı (T-160): personel adı ve fotoğrafı
// meGetAppointment kaleminden (MeAppointmentItem.staffPhotoUrl) gelir.

const _foto = 'https://img.test/staff-photos/defne.jpg';

/// meGetAppointment ve meGetProfile yanıtlarını veren sahte HTTP.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.items);

  final List<Map<String, Object?>> items;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = options.path.endsWith('/me/profile')
        ? _profile
        : _appointment(items);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _profile = <String, Object?>{
  'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7001',
  'fullName': 'Merve Yıldız',
  'reviewerDisplayName': 'Merve Y.',
  'phone': '+905551112233',
  'email': null,
  'language': 'tr',
  'version': '1',
};

Map<String, Object?> _item({
  required String service,
  String? staffName,
  String? staffPhotoUrl,
}) => {
  'serviceId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5d31',
  'serviceName': service,
  'staffId': staffName == null ? null : '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e41',
  'staffName': staffName,
  'staffPhotoUrl': staffPhotoUrl,
  'startUtc': '2026-11-12T11:00:00Z',
  'endUtc': '2026-11-12T12:00:00Z',
  'price': {'amountMinor': 45000, 'currency': 'TRY'},
  'paidFromPackage': false,
};

Map<String, Object?> _appointment(List<Map<String, Object?>> items) => {
  'id': 'g1',
  'reference': 'A-20512',
  'brand': {
    'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6c20',
    'name': 'Kuaför Defne',
    'slug': 'kuafor-defne',
    'logoUrl': null,
  },
  'branch': {
    'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
    'name': 'Kadıköy',
    'addressLine': 'Moda Cad. 42',
    'district': 'Kadıköy',
    'phone': null,
    'latitude': null,
    'longitude': null,
  },
  'timeZone': 'Europe/Istanbul',
  'startUtc': '2026-11-12T11:00:00Z',
  'endUtc': '2026-11-12T12:00:00Z',
  'status': 'Completed',
  'displayStatus': 'Completed',
  'holdExpiresUtc': null,
  'items': items,
  'total': {'amountMinor': 45000, 'currency': 'TRY'},
  'amountDue': {'amountMinor': 0, 'currency': 'TRY'},
  'deposit': null,
  'canCancel': false,
  'cancelDeadlineUtc': null,
  'canReschedule': false,
  'rescheduleDeadlineUtc': null,
  'canReview': true,
  'canRebook': true,
  'review': null,
  'preAppointmentNote': null,
  'customerNote': null,
  'cancellation': null,
  'version': '3',
};

ApiAppointmentsRepository _repo(List<Map<String, Object?>> items) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = _FakeAdapter(items);
  return ApiAppointmentsRepository(OmvilaApi(dio: dio));
}

void main() {
  test('personelli ilk kalemin adı ve fotoğrafı', () async {
    final target = await _repo([
      _item(service: 'Yıkama'),
      _item(service: 'Fön', staffName: 'Defne Kaya', staffPhotoUrl: _foto),
    ]).reviewTarget(appointmentId: 'g1');

    expect(target.staffName, 'Defne Kaya');
    expect(target.staffPhotoUrl, _foto);
    expect(target.displayName, 'Merve Y.');
  });

  test('fotoğrafı olmayan personelde staffPhotoUrl null', () async {
    final target = await _repo([
      _item(service: 'Fön', staffName: 'Defne Kaya'),
    ]).reviewTarget(appointmentId: 'g1');

    expect(target.staffName, 'Defne Kaya');
    expect(target.staffPhotoUrl, isNull);
  });
}
