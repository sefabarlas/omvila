import type { components } from '@omvila/api-client-ts';
import { describe, expect, it } from 'vitest';
import {
  affectedCalendarSearch,
  affectedTitle,
  branchScopeSentence,
  countAffected,
} from './time-off';

// Kural: salon-paneli/IzinEkle ("Bu tarihlerde Alya'nın 5 randevusu var.", "İzin her iki şubede de geçerlidir.",
// "İzni kaydet ve randevulara bak"), kararlar 1 Ara 2026; T-44 (8).
type CalendarAppointment = components['schemas']['CalendarAppointment'];

const defne = 'defne';
const block = (
  appointmentId: string,
  startUtc: string,
  endUtc: string,
  status: CalendarAppointment['status'] = 'Confirmed',
  staffId: string | null = defne,
): CalendarAppointment => ({
  appointmentId,
  itemId: `${appointmentId}-1`,
  staffId,
  startUtc,
  endUtc,
  status,
  displayStatus: 'Confirmed',
  customerName: 'Selin Öztürk',
  serviceName: 'Fön',
  isRecurring: false,
  segments: [],
});

describe('etkilenen randevular', () => {
  const day = [
    block('a1', '2026-12-02T07:00:00Z', '2026-12-02T08:00:00Z'),
    block('a1', '2026-12-02T08:00:00Z', '2026-12-02T08:30:00Z'),
    block('a2', '2026-12-02T11:30:00Z', '2026-12-02T12:30:00Z'),
    block('a3', '2026-12-02T09:00:00Z', '2026-12-02T10:00:00Z', 'Cancelled'),
    block('a4', '2026-12-02T09:00:00Z', '2026-12-02T10:00:00Z', 'Confirmed', 'mert'),
    block('a5', '2026-12-02T06:00:00Z', '2026-12-02T07:00:00Z', 'Completed'),
  ];

  it('tüm gün: kişinin açık randevuları, kalemler bir kez', () => {
    expect(countAffected(day, defne)).toBe(2);
  });

  it('saatli: yalnız aralıkla çakışanlar', () => {
    const window = { startUtc: '2026-12-02T11:00:00Z', endUtc: '2026-12-02T13:00:00Z' };
    expect(countAffected(day, defne, window)).toBe(1);
    expect(
      countAffected(day, defne, {
        startUtc: '2026-12-02T08:30:00Z',
        endUtc: '2026-12-02T11:30:00Z',
      }),
    ).toBe(0);
  });
});

describe('uyarı metni', () => {
  it('iyelik eki ada uyar', () => {
    expect(affectedTitle('Defne Kaya', 5)).toBe("Bu tarihlerde Defne Kaya'nın 5 randevusu var.");
    expect(affectedTitle('Mert Demir', 1)).toBe("Bu tarihlerde Mert Demir'in 1 randevusu var.");
  });

  it('ad sayı veya kısaltmayla bitiyorsa eksiz', () => {
    expect(affectedTitle('Kasa 2', 3)).toBe('Bu tarihlerde Kasa 2 için 3 randevu var.');
  });

  it('şube cümlesi', () => {
    expect(branchScopeSentence(1)).toBeNull();
    expect(branchScopeSentence(2)).toBe('İzin her iki şubede de geçerlidir.');
    expect(branchScopeSentence(3)).toBe('İzin bütün şubelerde geçerlidir.');
  });
});

it('randevulara bakış: ilk randevunun günü (şube saatiyle), kişinin haftası', () => {
  expect(
    affectedCalendarSearch(
      [{ startUtc: '2026-12-03T22:30:00Z' }, { startUtc: '2026-12-02T07:00:00Z' }],
      defne,
      'Europe/Istanbul',
      '2026-12-01',
    ),
  ).toEqual({ tarih: '2026-12-02', gorunum: 'hafta', personel: defne });
  expect(affectedCalendarSearch([], defne, 'Europe/Istanbul', '2026-12-01').tarih).toBe(
    '2026-12-01',
  );
});
