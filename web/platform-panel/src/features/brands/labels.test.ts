import { describe, expect, it } from 'vitest';
import { subscriptionBadge } from '@/features/subscriptions/SubscriptionsPage';
import { brandStatusBadge, brandSubtitle } from './labels';
import type { BrandListItem, IndustryCode } from './labels';

// Kural: platform-paneli/PMarkalar ve PAbonelikler "Aktif" rozeti petrol (marka) tonunda; yeşil başarı tonu değil.
describe('durum rozeti tonu', () => {
  it('Markalar: Aktif marka tonunda', () => {
    const brand = {
      brandStatus: 'Active',
      subscriptionStatus: 'Active',
      trialDaysLeft: null,
    } as BrandListItem;
    expect(brandStatusBadge(brand)).toEqual({ label: 'Aktif', tone: 'marka' });
  });

  it('Abonelikler: Aktif marka tonunda', () => {
    const row = {
      status: 'Active',
      pastDueDays: null,
      creditBalance: 100,
    } as unknown as Parameters<typeof subscriptionBadge>[0];
    expect(subscriptionBadge(row).tone).toBe('marka');
  });
});

// Kural: Dilim 14 kabul kriteri 3; yeni türün Türkçe adı görünür, kodu görünmez.
describe('marka alt satırı', () => {
  it.each<[IndustryCode, string]>([
    ['tattoo', 'Dövme ve piercing · İstanbul'],
    ['pet_grooming', 'Pet kuaförü · İstanbul'],
    ['personal_training', 'Kişisel antrenör · İstanbul'],
    ['tutoring', 'Özel ders · İstanbul'],
    ['photography', 'Fotoğraf stüdyosu · İstanbul'],
    ['consulting', 'Danışmanlık ve koçluk · İstanbul'],
  ])('%s Türkçe adıyla yazılır', (industryCode, expected) => {
    expect(brandSubtitle(industryCode, 'İstanbul')).toBe(expected);
  });
});
