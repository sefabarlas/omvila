import { describe, expect, it } from 'vitest';
import { otherBranchesNote, roleLabel, workingDays, workingSummary } from './labels';

// Kural: salon-paneli/PersonelBos ("Pzt–Cmt · 10:00–20:00"), roller-yetkiler.md (rol adları).
describe('personel etiketleri', () => {
  const day = (dayOfWeek: number, start = '10:00', end = '20:00') => ({
    dayOfWeek,
    intervals: [{ start, end }],
  });

  it('çalışma özeti', () => {
    expect(workingSummary({ days: [1, 2, 3, 4, 5, 6].map((d) => day(d)) })).toBe(
      'Pzt–Cmt · 10:00–20:00',
    );
    expect(workingSummary({ days: [day(2), day(6, '09:00', '18:00')] })).toBe(
      'Sal, Cmt · farklı saatler',
    );
    expect(workingSummary({ days: [] })).toBe('Saat girilmedi');
  });

  // Kural: salon-paneli/PersonelEkle "Çalıştığı şubeler" (Kadıköy "Sal–Cmt", Nişantaşı "Pazartesi").
  it('şubenin çalışma günleri', () => {
    expect(workingDays({ days: [2, 3, 4, 5, 6].map((d) => day(d)) })).toBe('Sal–Cmt');
    expect(workingDays({ days: [day(1)] })).toBe('Pazartesi');
    expect(workingDays({ days: [day(6), day(2)] })).toBe('Sal, Cmt');
    expect(workingDays({ days: [] })).toBeNull();
    expect(workingDays(undefined)).toBeNull();
  });

  // Kural: salon-paneli/PersonelEkle alt bilgi "Nişantaşı saatleri kaydettikten sonra".
  it('diğer şubelerin saatleri notu', () => {
    expect(otherBranchesNote(['Nişantaşı'])).toBe('Nişantaşı saatleri kaydettikten sonra');
    expect(otherBranchesNote(['Nişantaşı', 'Moda'])).toBe(
      'Nişantaşı ve Moda saatleri kaydettikten sonra',
    );
    expect(otherBranchesNote([])).toBeNull();
  });

  it('rol', () => {
    expect(roleLabel('Owner')).toBe('İşletme sahibi');
    expect(roleLabel(null)).toBe('Hesabı yok');
  });
});
