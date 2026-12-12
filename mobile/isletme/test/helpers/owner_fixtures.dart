/// Dilim 10 Parça 3 (işletme sahibinin işleri) sahte verileri.
library;

/// Fön (catalogServicesJson ikinci hizmet).
const fonServiceId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8102';

/// Saç kesimi (catalogServicesJson ilk hizmet).
const kesimServiceId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8101';

/// Sadakat kartı kuralı (manageGetLoyaltyProgram).
Map<String, Object?> loyaltyProgramJson({bool configured = true}) => {
  'configured': configured,
  'isEnabled': configured,
  'stampTarget': 10,
  'stampTargetMin': 2,
  'stampTargetMax': 50,
  'rewardService': configured ? {'id': fonServiceId, 'name': 'Fön'} : null,
  'eligibleScope': 'AllServices',
  'eligibleServiceIds': <String>[],
  'rewardValidityDays': null,
  'version': configured ? 'W/"7"' : 'W/"0"',
};
