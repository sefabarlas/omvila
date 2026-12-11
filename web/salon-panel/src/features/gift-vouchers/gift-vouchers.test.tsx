import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { branchId, ownerPermissions, sessionFixture } from '../../test/fake-api';
import type { FakeApiOptions } from '../../test/fake-api';
import { customerIds } from '../../test/fake-customers';
import { giftVoucherIds } from '../../test/fake-gift-vouchers';
import { renderApp } from '../../test/render-app';
import { codeQuery, isExpiringSoon, shownLabel } from './labels';
import { amountError } from './SellGiftVoucherModal';

// Kural: dilim-09 KK12 (Hediye çekleri sayfası, sat penceresi ve hazır ekranı, yan panel ve iptal); sözleşme
// manageListGiftVouchers / manageSellGiftVoucher (Idempotency-Key) / manageGetGiftVoucher / manageCancelGiftVoucher
// (If-Match); sureler-ve-ayarlar.md (tutar 50–50.000 ₺, geçerlilik 180/365/730). Saat: 25 Kasım 2026, İstanbul.
afterEach(() => {
  cleanup();
  localStorage.clear();
});

const nbsp = ' ';
const owner = sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } });

function open(path = '/kasa/hediye-cekleri', options: FakeApiOptions = {}) {
  const calls: Record<string, unknown[]> = {};
  const rendered = renderApp(path, { calls, session: owner, ...options });
  return { calls, ...rendered };
}

const block = (label: string) => {
  const summary = screen.getByRole('group', { name: 'Hediye çeki özeti' });
  const el = within(summary).getByText(label).parentElement;
  if (!el) {
    throw new Error('Blok yok');
  }

  return el;
};

describe('hediye çeki metinleri', () => {
  it('kod araması, tutar kuralı, süresi yaklaşan, liste altı', () => {
    expect(codeQuery(' 7k4m-q2 ')).toBe('7K4MQ2');
    expect(amountError(100_000)).toBeUndefined();
    expect(amountError(4_900)).toContain('arasında olmalı');
    expect(amountError(5_000_100)).toContain('arasında olmalı');
    expect(amountError(100_050)).toBe('Tutarı tam lira yazın: 1.000');
    expect(amountError(null)).toBe('Tutarı tam lira yazın: 1.000');
    expect(isExpiringSoon('Active', '2026-12-09', '2026-11-25')).toBe(true);
    expect(isExpiringSoon('Active', '2027-11-25', '2026-11-25')).toBe(false);
    expect(isExpiringSoon('Redeemed', '2026-12-01', '2026-11-25')).toBe(false);
    expect(shownLabel(6, 'Active')).toBe('6 aktif çek gösteriliyor');
    expect(shownLabel(2, 'All')).toBe('2 çek gösteriliyor');
  });
});

describe('Hediye çekleri', () => {
  it('Kasa başlığındaki buton açar; menüde Kasa seçili, bloklar ve Aktif liste (HediyeCekleri)', async () => {
    open('/kasa');
    await userEvent.click(await screen.findByRole('button', { name: 'Hediye çekleri' }));
    expect(await screen.findByRole('heading', { level: 1, name: 'Hediye çekleri' })).toBeTruthy();
    expect(screen.getByText('Kasa › Merkez · bütün şubelerde geçerli')).toBeTruthy();
    const nav = screen.getByRole('navigation', { name: 'Ana menü' });
    expect(within(nav).getByRole('link', { name: 'Kasa' }).getAttribute('aria-current')).toBe(
      'page',
    );
    expect(within(block('Aktif çek')).getByText('4')).toBeTruthy();
    expect(within(block('Aktif çek')).getByText(`toplam bakiye 4.500 ₺`)).toBeTruthy();
    expect(within(block('Süresi yaklaşan')).getByText('30 gün içinde bitiyor')).toBeTruthy();
    expect(within(block('Bu ay kullanılan')).getByText(`450 ₺`)).toBeTruthy();
    const table = screen.getByRole('table', { name: 'Hediye çekleri' });
    expect(within(table).getAllByRole('row')).toHaveLength(5);
    const partial = within(table).getByText('H4QA-9VJX').closest('tr');
    expect(partial?.textContent).toContain(`2.000${nbsp}₺`);
    expect(partial?.textContent).toContain(`1.250${nbsp}₺`);
    expect(partial?.textContent).toContain('Ayşe Yılmaz');
    expect(within(table).getByText('9 Ara 2026').className).toMatch(/expiring/);
    expect(screen.getByText('4 aktif çek gösteriliyor')).toBeTruthy();
  });

  it('durum süzgeci ve kod araması', async () => {
    open();
    const table = await screen.findByRole('table', { name: 'Hediye çekleri' });
    await userEvent.click(screen.getByRole('radio', { name: 'Kullanıldı' }));
    expect(await within(table).findByText('PN3F-8LKD')).toBeTruthy();
    await waitFor(() => {
      expect(within(table).queryByText('7K4M-Q2PX')).toBeNull();
    });
    await userEvent.click(screen.getByRole('radio', { name: 'Tümü' }));
    await userEvent.type(screen.getByRole('searchbox', { name: 'Kod ara' }), 'h4qa-9');
    await waitFor(() => {
      expect(within(table).getAllByRole('row')).toHaveLength(2);
    });
    expect(within(table).getByText('H4QA-9VJX')).toBeTruthy();
    await userEvent.clear(screen.getByRole('searchbox', { name: 'Kod ara' }));
    await userEvent.type(screen.getByRole('searchbox', { name: 'Kod ara' }), 'ZZZZ');
    expect(await screen.findByText('"ZZZZ" koduyla çek yok')).toBeTruthy();
  });

  it('hiç çek yoksa boş hâl (HediyeCekleriBos)', async () => {
    open('/kasa/hediye-cekleri', { giftVouchers: { empty: true } });
    expect(await screen.findByText('Henüz hediye çeki yok')).toBeTruthy();
    expect(screen.getByText('Kasa › Merkez')).toBeTruthy();
    expect(screen.queryByRole('group', { name: 'Hediye çeki özeti' })).toBeNull();
    expect(screen.getAllByRole('button', { name: 'Hediye çeki sat' })).toHaveLength(2);
  });

  it('sat: doğrulama, müşteri, geçerlilik, yöntem, gövde; hazır ekranı (HediyeCekiSat, HediyeCekiOlustu)', async () => {
    const { calls } = open();
    await userEvent.click(await screen.findByRole('button', { name: 'Hediye çeki sat' }));
    const dialog = await screen.findByRole('dialog', { name: 'Hediye çeki sat' });
    expect(within(dialog).getByText('Merkez')).toBeTruthy();
    expect(within(dialog).getByLabelText<HTMLSelectElement>('Geçerlilik').value).toBe('365');
    expect(within(dialog).getByText("25 Kasım 2027'ye kadar")).toBeTruthy();
    expect(within(dialog).getByRole('radio', { name: 'Kart' })).toHaveProperty('checked', true);

    const amount = within(dialog).getByLabelText('Tutar');
    await userEvent.clear(amount);
    await userEvent.type(amount, '20');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Çeki oluştur' }));
    expect(within(dialog).getByText(/arasında olmalı/)).toBeTruthy();
    expect(calls['/api/v1/manage/gift-vouchers']).toBeUndefined();

    await userEvent.clear(amount);
    await userEvent.type(amount, '1.500');
    await userEvent.selectOptions(within(dialog).getByLabelText('Geçerlilik'), '6 ay');
    expect(within(dialog).getByText("24 Mayıs 2027'ye kadar")).toBeTruthy();
    await userEvent.click(within(dialog).getByRole('button', { name: 'Müşteri seç' }));
    await userEvent.type(within(dialog).getByRole('searchbox', { name: 'Müşteri ara' }), 'Selin');
    await userEvent.click(await within(dialog).findByRole('button', { name: /Selin Öztürk/ }));
    await userEvent.click(within(dialog).getByRole('radio', { name: 'Nakit' }));
    await userEvent.click(
      within(dialog).getByRole('button', { name: `1.500${nbsp}₺ al ve çeki oluştur` }),
    );

    const created = await screen.findByRole('dialog', { name: 'Hediye çeki hazır' });
    expect(calls['/api/v1/manage/gift-vouchers']).toEqual([
      {
        branchId,
        amount: { amountMinor: 150000, currency: 'TRY' },
        validityDays: 180,
        paymentMethod: 'Cash',
        purchaserCustomerId: customerIds.selin,
      },
    ]);
    expect(calls['/api/v1/manage/gift-vouchers Idempotency-Key']).toHaveLength(1);
    expect(within(created).getByText('W3NB-6TQA')).toBeTruthy();
    expect(within(created).getByText('Nakit · bugünkü kasaya yazıldı')).toBeTruthy();
    expect(within(created).getByText('Selin Öztürk')).toBeTruthy();
    expect(within(created).getByRole('button', { name: 'Kodu kopyala' })).toBeTruthy();
    const [, closeButton] = within(created).getAllByRole('button', { name: 'Kapat' });
    if (!closeButton) {
      throw new Error('Kapat yok');
    }

    await userEvent.click(closeButton);
    const table = screen.getByRole('table', { name: 'Hediye çekleri' });
    expect(await within(table).findByText('W3NB-6TQA')).toBeTruthy();
  });

  it('ayrıntı: bakiye, satış, kullanımlar; kullanılmış çek iptal edilmez (HediyeCekiDetay)', async () => {
    open();
    const table = await screen.findByRole('table', { name: 'Hediye çekleri' });
    await userEvent.click(within(table).getByText('H4QA-9VJX'));
    const drawer = await screen.findByRole('dialog', {
      name: 'Hediye çeki · Merkez şubesinde satıldı',
    });
    expect(await within(drawer).findByText(`1.250 ₺`)).toBeTruthy();
    expect(within(drawer).getByText(`2.000 ₺ çekten · son gün 14 Ekim 2027`)).toBeTruthy();
    expect(within(drawer).getByText(`Nakit · 2.000 ₺`)).toBeTruthy();
    expect(within(drawer).getByText('Ayşe Yılmaz')).toBeTruthy();
    expect(within(drawer).getByText('22 Kasım · Boya ve fön · Merkez')).toBeTruthy();
    expect(within(drawer).getByText(`−450 ₺`)).toBeTruthy();
    expect(within(drawer).getByRole('button', { name: 'Çeki iptal et' })).toHaveProperty(
      'disabled',
      true,
    );
  });

  it('iptal: neden zorunlu, If-Match, durum İptal', async () => {
    const { calls } = open();
    const table = await screen.findByRole('table', { name: 'Hediye çekleri' });
    await userEvent.click(within(table).getByText('7K4M-Q2PX'));
    const drawer = await screen.findByRole('dialog', { name: /Hediye çeki ·/ });
    await userEvent.click(await within(drawer).findByRole('button', { name: 'Çeki iptal et' }));
    const modal = await screen.findByRole('dialog', { name: 'Çeki iptal et' });
    await userEvent.click(within(modal).getByRole('button', { name: 'Çeki iptal et' }));
    expect(within(modal).getByText('İptal nedenini yazın.')).toBeTruthy();
    await userEvent.type(within(modal).getByLabelText('İptal nedeni'), 'Yanlış tutar');
    await userEvent.click(within(modal).getByRole('button', { name: 'Çeki iptal et' }));
    const path = `/api/v1/manage/gift-vouchers/${giftVoucherIds.unused}/cancel`;
    await waitFor(() => {
      expect(calls[path]).toEqual([{ reason: 'Yanlış tutar' }]);
    });
    expect(calls[`POST ${path} If-Match`]).toEqual(['W/"1"']);
    const after = await screen.findByRole('dialog', { name: /Hediye çeki ·/ });
    expect(await within(after).findByText('Yanlış tutar')).toBeTruthy();
    expect(within(after).queryByRole('button', { name: 'Çeki iptal et' })).toBeNull();
  });

  it('payment.collect yoksa sayfa açılmaz, Kasa butonu da yok', async () => {
    const session = sessionFixture({
      brand: { ...sessionFixture().brand, status: 'Active' },
      permissions: ownerPermissions.filter((p) => p !== 'payment.collect'),
    });
    renderApp('/kasa/hediye-cekleri', { session });
    expect(await screen.findByRole('heading', { name: /yetkiniz yok|erişim/i })).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Hediye çeki sat' })).toBeNull();
  });
});
