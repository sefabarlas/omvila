import { render, screen } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';

// Kural: T-188 — site standart denemeyi çizer; kampanya sürüyorsa süre, hediye ve metin platformdan gelir; platforma
// ulaşılamazsa standart deneme kalır. Çağrı sayfada bir kez yapılır.
const fetchTrialOffer = vi.hoisted(() => vi.fn());
vi.mock('@/lib/api', () => ({ fetchTrialOffer }));

async function renderOffer() {
  const { CampaignNote, TrialCredits, TrialGift, TrialText } = await import('./TrialOffer');
  return render(
    <>
      <p data-testid="sure">
        <TrialText />
      </p>
      <p data-testid="hediye">
        <TrialGift />
      </p>
      <p data-testid="kontor">
        <TrialCredits />
      </p>
      <CampaignNote />
    </>,
  );
}

describe('geçerli deneme', () => {
  beforeEach(() => {
    vi.resetModules();
    fetchTrialOffer.mockReset();
  });

  it('kampanya sürerken süre, hediye ve metin güncellenir', async () => {
    fetchTrialOffer.mockResolvedValue({
      trialDays: 30,
      trialCredits: 1400,
      campaign: { siteText: '31 Ocak’a kadar kaydolun.', endsOn: '2027-01-31' },
    });
    await renderOffer();
    expect(screen.getByTestId('sure').textContent).toBe('14 gün ücretsiz');
    expect(await screen.findByText('31 Ocak’a kadar kaydolun.')).toBeTruthy();
    expect(screen.getByTestId('sure').textContent).toBe('30 gün ücretsiz');
    expect(screen.getByTestId('hediye').textContent).toBe('Denemede 1.400 SMS kontörü hediye.');
    expect(screen.getByTestId('kontor').textContent).toBe('1.400');
    expect(fetchTrialOffer).toHaveBeenCalledTimes(1);
  });

  it('platforma ulaşılamazsa standart deneme kalır', async () => {
    fetchTrialOffer.mockRejectedValue(new Error('503'));
    await renderOffer();
    await vi.waitFor(() => {
      expect(fetchTrialOffer).toHaveBeenCalled();
    });
    expect(screen.getByTestId('sure').textContent).toBe('14 gün ücretsiz');
    expect(screen.getByTestId('hediye').textContent).toBe('Denemede 200 SMS kontörü hediye.');
  });
});
