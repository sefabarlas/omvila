import { cleanup, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { renderApp } from '../../test/render-app';

// Kural: dilim-08 kabul kriteri 1 (kural: hedef, hediye hizmet, damga veren hizmetler, geçerlilik; hedef 2–50) ve 9
// (değişiklik damgaları korur); salon-paneli/AyarlarSadakat; sözleşme manageGetLoyaltyProgram / manageUpdateLoyaltyProgram
// (tanımsızken version W/"0", If-Match).
afterEach(cleanup);

const path = '/api/v1/manage/brand/loyalty-program';
const keratin = '0193a8f0-0000-7000-8000-0000000000f2';
const save = () => userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
const target = () => screen.getByRole<HTMLInputElement>('textbox', { name: 'Hedef' });

describe('Ayarlar → Sadakat kartı', () => {
  it('kayıtlı kural: değerler, menüde seçili, önizleme; hedef değişince If-Match ile gönderilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/sadakat', { calls, withServices: true });
    expect(await screen.findByRole('switch', { name: 'Sadakat kartı açık' })).toBeTruthy();
    const nav = screen.getByRole('navigation', { name: 'Ayar bölümleri' });
    expect(
      within(nav).getByRole('link', { name: 'Sadakat kartı' }).getAttribute('aria-current'),
    ).toBe('page');
    expect(target().value).toBe('10');
    expect(screen.getByRole<HTMLSelectElement>('combobox', { name: 'Hediye hizmet' }).value).toBe(
      keratin,
    );
    const preview = screen.getByRole('region', { name: 'Müşteri nasıl görür' });
    expect(within(preview).getByText('7/10')).toBeTruthy();
    expect(within(preview).getByText('3 randevu sonra Keratin hediye')).toBeTruthy();

    await userEvent.clear(target());
    await userEvent.type(target(), '6');
    expect(within(preview).getByText('3/6')).toBeTruthy();
    await userEvent.selectOptions(
      screen.getByRole('combobox', { name: 'Hediyenin geçerliliği' }),
      '90',
    );
    await save();
    expect(await screen.findByText('Değişiklikler kaydedildi')).toBeTruthy();
    expect(calls[`PUT ${path} If-Match`]).toEqual(['W/"7001"']);
    expect(calls[path]?.[0]).toEqual({
      isEnabled: true,
      stampTarget: 6,
      rewardServiceId: keratin,
      eligibleScope: 'AllServices',
      eligibleServiceIds: [],
      rewardValidityDays: 90,
    });
  });

  it('tanımsız kural: açınca hediye hizmet zorunlu, hedef aralık dışı ve seçili hizmet boş gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/sadakat', { calls, withServices: true, loyalty: { unconfigured: true } });
    await userEvent.click(await screen.findByRole('switch', { name: 'Sadakat kartı açık' }));
    await userEvent.clear(target());
    await userEvent.type(target(), '51');
    await userEvent.click(screen.getByRole('radio', { name: 'Seçili hizmetler' }));
    await save();
    expect(screen.getByText('Hedef 2 ile 50 randevu arasında olmalı.')).toBeTruthy();
    expect(screen.getByText('Hediye hizmeti seçin.')).toBeTruthy();
    expect(screen.getByText('Damga veren en az bir hizmet seçin.')).toBeTruthy();
    expect(calls[path]).toBeUndefined();

    await userEvent.clear(target());
    await userEvent.type(target(), '8');
    await userEvent.selectOptions(screen.getByRole('combobox', { name: 'Hediye hizmet' }), keratin);
    await userEvent.click(screen.getByRole('checkbox', { name: 'Saç kesimi' }));
    await save();
    expect(await screen.findByText('Değişiklikler kaydedildi')).toBeTruthy();
    expect(calls[`PUT ${path} If-Match`]).toEqual(['W/"0"']);
    expect(calls[path]?.[0]).toMatchObject({
      isEnabled: true,
      stampTarget: 8,
      eligibleScope: 'SelectedServices',
      eligibleServiceIds: ['0193a8f0-0000-7000-8000-0000000000f1'],
      rewardValidityDays: null,
    });
  });
});
