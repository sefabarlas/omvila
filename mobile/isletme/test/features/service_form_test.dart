import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/service_form.dart';

import '../helpers/screen_fixtures.dart';

// Kural: dilim-10 (HizmetEkle), ServiceWrite: süre 5–720 dk, aşama varsa
// süre aşama toplamına eşit; kapora "Her zaman" iken tutar > 0 veya yüzde
// 1–100; IBAN yoksa kapora değişmez; formda olmayan alanlar (tampon, onay,
// ön bildirim, oda, sıra) korunur; şubeye özel fiyatta genel fiyat değişmez.
void main() {
  Service service(int n) => Service.fromJson(
    (catalogServicesJson()['items']! as List)[n] as Map<String, Object?>,
  );

  ServiceDraft filled() =>
      ServiceDraft.empty(categoryId: 'c1', staffIds: ['s1'])
        ..name = ' Balyaj '
        ..duration = '120'
        ..price = '2.800';

  test('boş form hataları', () {
    final draft = ServiceDraft.empty(categoryId: null, staffIds: const []);
    expect(draft.validate(depositOn: true).keys, {
      ServiceField.name,
      ServiceField.category,
      ServiceField.duration,
      ServiceField.price,
    });
  });

  test('aşama toplamı süreye eşit olmalı', () {
    final draft = filled()
      ..stages = [
        ServiceStage(name: 'Uygulama', durationMinutes: 45, staffBusy: true),
        ServiceStage(name: 'Bekleme', durationMinutes: 40, staffBusy: false),
      ];
    expect(
      draft.validate(depositOn: true)[ServiceField.duration],
      'Aşamalar toplamı 1 sa 25 dk. Süre bu toplamla aynı olmalı.',
    );
    draft.duration = '85';
    expect(draft.validate(depositOn: true), isEmpty);
  });

  test('kapora: tutar ve yüzde sınırları; IBAN yoksa denetlenmez', () {
    final draft = filled()
      ..depositMode = DepositRuleModeEnum.always
      ..depositKind = DepositKind.percent
      ..depositValue = '120';
    expect(
      draft.validate(depositOn: true)[ServiceField.deposit],
      'Yüzde 1 ile 100 arasında olmalı.',
    );
    expect(draft.validate(depositOn: false), isEmpty);
    draft
      ..depositKind = DepositKind.amount
      ..depositValue = '0';
    expect(
      draft.validate(depositOn: true)[ServiceField.deposit],
      'Kapora tutarını girin.',
    );
    draft.depositValue = '300';
    expect(draft.toWrite(depositOn: true).deposit.toJson(), {
      'mode': 'Always',
      'amount': {'amountMinor': 30000, 'currency': 'TRY'},
    });
    draft
      ..depositKind = DepositKind.percent
      ..depositValue = '30';
    expect(draft.toWrite(depositOn: true).deposit.toJson(), {
      'mode': 'Always',
      'percent': 30,
    });
  });

  test('yeni hizmet gövdesi', () {
    final body = filled().toWrite(depositOn: false).toJson();
    expect(body['name'], 'Balyaj');
    expect(body['durationMinutes'], 120);
    expect(body['price'], {'amountMinor': 280000, 'currency': 'TRY'});
    expect(body['deposit'], {'mode': 'Inherit'});
    expect(body['description'], isNull);
    expect(body['isActive'], true);
    expect(body['staffIds'], ['s1']);
  });

  test('düzenleme: formda olmayan alanlar ve şube fiyatı korunur', () {
    final base = Service.fromJson({
      ...service(4).toJson(),
      'price': {'amountMinor': 200000, 'currency': 'TRY'},
      'bufferAfterMinutes': 10,
      'requiresApproval': false,
      'minNoticeMinutes': 120,
      'sortOrder': 7,
    });
    final draft = ServiceDraft.of(service(4))..price = '2.500';
    expect(draft.price, '2.500');
    expect(draft.depositKind, DepositKind.amount);
    expect(draft.depositValue, '300');
    final body = draft
        .toWrite(depositOn: true, base: base, keepBasePrice: true)
        .toJson();
    expect(body['price'], {'amountMinor': 200000, 'currency': 'TRY'});
    expect(body['bufferAfterMinutes'], 10);
    expect(body['requiresApproval'], false);
    expect(body['minNoticeMinutes'], 120);
    expect(body['sortOrder'], 7);
    expect(draft.toWrite(depositOn: false, base: base).deposit, base.deposit);
  });

  test('kapora satırı etiketi', () {
    expect(depositModeLabel(DepositRuleModeEnum.inherit), 'Genel ayar');
    expect(depositModeLabel(DepositRuleModeEnum.always), 'Her zaman');
    expect(depositModeLabel(DepositRuleModeEnum.never), 'Yok');
  });
}
