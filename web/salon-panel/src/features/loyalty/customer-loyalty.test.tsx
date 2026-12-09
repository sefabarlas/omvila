import { cleanup, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { ownerPermissions, sessionFixture } from '../../test/fake-api';
import { customerIds } from '../../test/fake-customers';
import { renderApp } from '../../test/render-app';

// Kural: dilim-08 kabul kriteri 13 (müşteri kartında blok ve "Düzelt" penceresi, "Düzeltmeden sonra 9/10 damga") ve 8
// (düzeltme: neden zorunlu, geri almada en çok mevcut damga, loyalty.adjust); salon-paneli/MusteriKarti ve SadakatDuzelt;
// sözleşme manageGetCustomerLoyaltyCard / manageAdjustCustomerLoyaltyCard (Idempotency-Key).
afterEach(cleanup);

const card = `/musteriler/${customerIds.selin}`;
const adjustments = `/api/v1/manage/customers/${customerIds.selin}/loyalty-card/adjustments`;
const block = () => screen.findByRole('region', { name: 'Sadakat kartı' });

describe('müşteri kartı sadakat bloğu', () => {
  it('sayaç, kalan randevu ve hak kutusu; Düzelt ile 2 damga eklenir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp(card, { calls });
    const region = await block();
    expect(within(region).getByText('7/10')).toBeTruthy();
    expect(within(region).getByText('damga · 3 randevu sonra Keratin hediye')).toBeTruthy();
    expect(within(region).getByText('1 hediye hakkı · Keratin')).toBeTruthy();
    expect(within(region).getByText('Tamamla ve ödeme al ekranında kullanılır')).toBeTruthy();

    await userEvent.click(within(region).getByRole('button', { name: 'Damgayı düzelt' }));
    const dialog = await screen.findByRole('dialog', { name: 'Damgayı düzelt' });
    await userEvent.click(within(dialog).getByRole('button', { name: 'Bir artır' }));
    expect(within(dialog).getByText('9/10 damga')).toBeTruthy();

    // Neden zorunlu: boşken gönderilmez.
    await userEvent.click(within(dialog).getByRole('button', { name: 'Düzeltmeyi kaydet' }));
    expect(within(dialog).getByText('Düzeltmenin nedenini yazın.')).toBeTruthy();
    expect(calls[adjustments]).toBeUndefined();

    await userEvent.type(
      within(dialog).getByRole('textbox', { name: 'Neden' }),
      'Kâğıt karttaki damgalar',
    );
    await userEvent.click(within(dialog).getByRole('button', { name: 'Düzeltmeyi kaydet' }));
    expect(await screen.findByText('Damga düzeltildi')).toBeTruthy();
    expect(calls[adjustments]).toEqual([
      { direction: 'Add', count: 2, reason: 'Kâğıt karttaki damgalar' },
    ]);
    expect(calls[`${adjustments} Idempotency-Key`]).toHaveLength(1);
    expect(screen.queryByRole('dialog', { name: 'Damgayı düzelt' })).toBeNull();
    expect(within(await block()).getByText('9/10')).toBeTruthy();
  });

  it('hedefi geçen ekleme hak doğurur; geri almada sayı mevcut damgayla sınırlı', async () => {
    renderApp(card, { loyalty: { noRewards: true } });
    const region = await block();
    expect(within(region).queryByText(/hediye hakkı/)).toBeNull();
    await userEvent.click(within(region).getByRole('button', { name: 'Damgayı düzelt' }));
    const dialog = await screen.findByRole('dialog', { name: 'Damgayı düzelt' });
    const plus = within(dialog).getByRole('button', { name: 'Bir artır' });
    for (let i = 0; i < 3; i += 1) {
      await userEvent.click(plus);
    }

    expect(within(dialog).getByText('1/10 damga · 1 hediye hakkı')).toBeTruthy();

    await userEvent.click(within(dialog).getByRole('radio', { name: 'Damga geri al' }));
    for (let i = 0; i < 10; i += 1) {
      await userEvent.click(within(dialog).getByRole('button', { name: 'Bir artır' }));
    }

    expect(within(dialog).getByRole('status').textContent).toBe('7');
    expect(within(dialog).getByText('0/10 damga')).toBeTruthy();
  });

  it('loyalty.adjust izni yoksa Düzelt görünmez; kural kapalıysa blok yok', async () => {
    renderApp(card, {
      session: sessionFixture({
        permissions: ownerPermissions.filter((p) => p !== 'loyalty.adjust'),
      }),
    });
    const region = await block();
    expect(within(region).queryByRole('button', { name: 'Damgayı düzelt' })).toBeNull();
    cleanup();

    renderApp(card, { loyalty: { unconfigured: true } });
    expect(await screen.findByRole('heading', { level: 1, name: 'Selin Öztürk' })).toBeTruthy();
    expect(screen.queryByRole('region', { name: 'Sadakat kartı' })).toBeNull();
  });
});
