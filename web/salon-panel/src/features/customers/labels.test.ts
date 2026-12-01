import { describe, expect, it } from 'vitest';
import { appointmentServicesLabel, inlineDayLabel, lastVisitLabel } from './labels';

// Cümle içindeki gün ("15 ziyaret · son bugün", "son 21 Ekim"): göreli gün küçük, ay adı büyük kalır.
describe('inlineDayLabel', () => {
  it('göreli günü küçük harfle yazar', () => {
    expect(inlineDayLabel('2026-11-25', '2026-11-25')).toBe('bugün');
    expect(inlineDayLabel('2026-11-24', '2026-11-25')).toBe('dün');
  });

  it('tarihte ay adını büyük bırakır', () => {
    expect(inlineDayLabel('2026-10-21', '2026-11-25')).toBe('21 Ekim');
  });
});

// Musteriler "Son ziyaret": son sonuçlanan randevu gelmediyse "Bugün (gelmedi)" (T-137).
describe('lastVisitLabel', () => {
  const today = '2026-11-25';

  it('gelmedi gününü ekle yazar', () => {
    expect(lastVisitLabel({ lastVisitOn: '2026-10-21', lastVisitNoShowOn: today }, today)).toBe(
      'Bugün (gelmedi)',
    );
  });

  it('gelmedi yoksa son tamamlanan ziyaret, o da yoksa tire', () => {
    expect(lastVisitLabel({ lastVisitOn: '2026-10-21', lastVisitNoShowOn: null }, today)).toBe(
      '21 Ekim',
    );
    expect(lastVisitLabel({ lastVisitOn: null }, today)).toBe('—');
  });
});

// MusteriKarti randevu satırı: paketten düşülen kalem "Fön (paket)" (T-137).
describe('appointmentServicesLabel', () => {
  it('paket kalemini işaretler', () => {
    expect(
      appointmentServicesLabel({
        serviceNames: ['Boya', 'Fön'],
        items: [
          { serviceName: 'Boya', fromPackage: false },
          { serviceName: 'Fön', fromPackage: true },
        ],
      }),
    ).toBe('Boya ve Fön (paket)');
  });

  it('kalem yoksa hizmet adları', () => {
    expect(appointmentServicesLabel({ serviceNames: ['Saç kesimi'] })).toBe('Saç kesimi');
  });
});
