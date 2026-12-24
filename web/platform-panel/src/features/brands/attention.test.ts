import { describe, expect, it } from 'vitest';
import { attentionSentence, brandAttentionBadge } from './attention';
import type { BrandAttention } from './attention';

// Kural: dilim-12 § Dikkat işaretleri; metinler PMarkalarDikkat, PMarkaDetayKurulum ve PMarkaDetayKullanim (T-185).
const cases: [BrandAttention, string, string][] = [
  [
    { reason: 'PastDue', days: 6 },
    'Ödeme gecikti · 6 gün',
    '6 gündür abonelik ödemesi bekleniyor.',
  ],
  [{ reason: 'PastDue', days: 0 }, 'Ödeme gecikti · 0 gün', 'Abonelik ödemesi bekleniyor.'],
  [{ reason: 'CreditsDepleted' }, 'Kontör bitti', "Bakiye 0; randevu SMS'leri gönderilmiyor."],
  [
    { reason: 'TrialEnding', days: 2, hasAppointments: true },
    'Deneme bitiyor · 2 gün',
    'Denemenin bitmesine 2 gün kaldı.',
  ],
  [
    { reason: 'TrialEnding', days: 0, hasAppointments: false },
    'Deneme bitiyor · 0 gün',
    'Deneme bugün bitiyor. Henüz randevu yok.',
  ],
  [
    { reason: 'StalledOnboarding', days: 4, missingSteps: ['WorkingHours', 'Services'] },
    'Kurulum takıldı',
    'Kayıttan 4 gün sonra çalışma saatleri ve hizmet eksik.',
  ],
  [
    { reason: 'StalledOnboarding', days: 9, missingSteps: ['Services'] },
    'Kurulum takıldı',
    'Kayıttan 9 gün sonra hizmet eksik.',
  ],
  [{ reason: 'Inactive', days: 8 }, 'Giriş yok · 8 gün', '8 gündür hiçbir kullanıcı girmedi.'],
  [
    { reason: 'Inactive' },
    'Giriş yok · 30+ gün',
    '30 günden uzun süredir hiçbir kullanıcı girmedi.',
  ],
  [
    { reason: 'AppointmentDrop', recentAppointmentCount: 8, weeklyAppointmentAverage: 20.25 },
    'Randevu düştü',
    'Son 7 günde 8 randevu; önceki 4 haftanın ortalaması 20,3.',
  ],
  [
    { reason: 'MessagesFailing', failedMessageCount: 7, attemptedMessageCount: 40 },
    'Mesaj iletilemiyor',
    "Son 7 günde denenen 40 mesajın 7'si iletilemedi.",
  ],
];

describe('dikkat işaretleri', () => {
  it.each(cases)('%o', (sign, badge, text) => {
    expect(brandAttentionBadge(sign).label).toBe(badge);
    expect(attentionSentence(sign).text).toBe(text);
  });
});
