import { describe, expect, it } from 'vitest';
import { depositLine, rebookLine } from './AttentionCard';

// Kural: dilim-07 § Ekranlar (GenelBakis "Burcu Aydın, Seda Yıldız ve 4 kişi daha · olağan aralıklarını geçtiler").
describe('rebookLine', () => {
  it('ilk iki ad ve kalan sayı', () => {
    expect(rebookLine({ total: 6, names: ['Burcu Aydın', 'Seda Yıldız'] })).toBe(
      'Burcu Aydın, Seda Yıldız ve 4 kişi daha · olağan aralıklarını geçtiler',
    );
  });

  it('iki kişi: kalan yok', () => {
    expect(rebookLine({ total: 2, names: ['Burcu Aydın', 'Seda Yıldız'] })).toBe(
      'Burcu Aydın, Seda Yıldız · olağan aralıklarını geçtiler',
    );
  });

  it('tek kişi: tekil', () => {
    expect(rebookLine({ total: 1, names: ['Burcu Aydın'] })).toBe(
      'Burcu Aydın · olağan aralığını geçti',
    );
  });
});

// Kural: durum-makinesi.md A5 istisnası, T-177: kapora isteği ulaşmadıysa randevu otomatik iptal olmaz.
describe('depositLine', () => {
  const item = {
    appointmentId: '0193a8f0-0000-7000-8000-00000000a001',
    branchId: '0193a8f0-0000-7000-8000-0000000000b1',
    branchName: 'Merkez',
    timeZone: 'Europe/Istanbul',
    customerName: 'Gizem Arslan',
    isNewCustomer: false,
    serviceSummary: 'Fön',
    startUtc: '2026-11-25T11:30:00Z',
    endUtc: '2026-11-25T12:00:00Z',
    holdExpiresUtc: '2026-11-25T10:20:00Z',
    createdUtc: '2026-11-25T08:40:00Z',
    channel: 'Online',
    depositStatus: 'Awaiting',
  } as const;

  it('kalan süre; mesaj ulaşmadıysa süre yerine arama uyarısı', () => {
    const now = '2026-11-25T09:00:00Z';
    expect(depositLine(item, now)).toBe('14:30 · havale işaretlenmedi · 1 sa 20 dk kaldı');
    expect(depositLine({ ...item, autoCancelDisabled: true }, now)).toBe(
      '14:30 · havale işaretlenmedi · müşteriye ulaşılamadı, arayın',
    );
  });
});
