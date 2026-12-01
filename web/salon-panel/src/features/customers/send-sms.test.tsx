import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { sessionFixture, staffPermissions } from '../../test/fake-api';
import type { FakeApiOptions } from '../../test/fake-api';
import { customerIds, selinNextAppointmentId } from '../../test/fake-customers';
import { renderApp } from '../../test/render-app';
import { unavailableText } from './SendSmsModal';

// Kural: T-140 (ürün sahibi kararı 1 Aralık 2026: müşteri kartında "Paket sat" ve "SMS gönder" ikisi birden; şablondan
// seçmeli, serbest metin yok; pasif şablonda neden; kontör yetmezse gönderilmez); sözleşme manageGetCustomerSmsOptions,
// manageSendCustomerSms.
afterEach(() => {
  cleanup();
});

function open(path: string, options: FakeApiOptions = {}) {
  const calls: Record<string, unknown[]> = {};
  renderApp(path, { calls, ...options });
  return calls;
}

const selinCard = `/musteriler/${customerIds.selin}`;
const smsPath = `/api/v1/manage/customers/${customerIds.selin}/sms`;

describe('müşteri kartı SMS gönder', () => {
  it('üst barda Paket sat, SMS gönder ve Randevu ver birlikte', async () => {
    open(selinCard);
    expect(await screen.findByRole('button', { name: 'SMS gönder' })).toBeTruthy();
    expect(screen.getByRole('button', { name: 'Paket sat' })).toBeTruthy();
    expect(screen.getByRole('button', { name: 'Randevu ver' })).toBeTruthy();
  });

  it('şablonlar, önizleme, kontör; seçilen şablon randevusuyla gider', async () => {
    const calls = open(selinCard);
    await userEvent.click(await screen.findByRole('button', { name: 'SMS gönder' }));
    const dialog = await screen.findByRole('dialog', { name: 'SMS gönder' });
    const reminder = await within(dialog).findByRole('radio', { name: /Randevu hatırlatma/ });
    expect((reminder as HTMLInputElement).checked).toBe(true);
    expect(
      within(dialog).getByText(/Hatırlatma: Cum 27 Kas 14:30'da Kuaför Defne'de/),
    ).toBeTruthy();
    const deposit = within(dialog).getByRole('radio', { name: /Kapora hatırlatma/ });
    expect((deposit as HTMLInputElement).disabled).toBe(true);
    expect(within(dialog).getByText('Kapora bekleyen randevu yok')).toBeTruthy();
    expect(within(dialog).getByText('842')).toBeTruthy();

    await userEvent.click(within(dialog).getByRole('radio', { name: /Randevu bağlantısı/ }));
    expect(within(dialog).getByText(/randevunuzun ayrıntısı, değişiklik ve iptal/)).toBeTruthy();
    await userEvent.click(within(dialog).getByRole('button', { name: 'SMS’i gönder' }));

    expect(calls[smsPath]).toEqual([
      { template: 'AppointmentLink', appointmentId: selinNextAppointmentId },
    ]);
    expect(calls[`${smsPath} Idempotency-Key`]).toHaveLength(1);
    expect(await screen.findByText('SMS gönderildi')).toBeTruthy();
    await waitFor(() => {
      expect(screen.queryByRole('dialog', { name: 'SMS gönder' })).toBeNull();
    });
  });

  it('kontör yetmezse uyarı, gönder pasif', async () => {
    open(selinCard, { customers: { smsCreditBalance: 0 } });
    await userEvent.click(await screen.findByRole('button', { name: 'SMS gönder' }));
    const dialog = await screen.findByRole('dialog', { name: 'SMS gönder' });
    expect(await within(dialog).findByText('Kontör az')).toBeTruthy();
    expect(
      within(dialog).getByRole<HTMLButtonElement>('button', { name: 'SMS’i gönder' }).disabled,
    ).toBe(true);
  });

  it('uygun şablon yoksa hepsi pasif, gönder pasif', async () => {
    open(`/musteriler/${customerIds.gizem}`);
    await userEvent.click(await screen.findByRole('button', { name: 'SMS gönder' }));
    const dialog = await screen.findByRole('dialog', { name: 'SMS gönder' });
    expect(
      await within(dialog).findByText('Bu müşteriye şu an gönderilebilecek şablon yok.'),
    ).toBeTruthy();
    expect(
      within(dialog)
        .getAllByRole('radio')
        .every((r) => (r as HTMLInputElement).disabled),
    ).toBe(true);
    expect(
      within(dialog).getByRole<HTMLButtonElement>('button', { name: 'SMS’i gönder' }).disabled,
    ).toBe(true);
  });

  it('personel de görür (customer.view)', async () => {
    const staff = sessionFixture({
      user: { id: '0193a8f0-0000-7000-8000-000000000002', fullName: 'Mert Demir', phoneMasked: '' },
      membership: { role: 'Staff', branchIds: [], staffId: '0193a8f0-0000-7000-8000-0000000000c2' },
      permissions: staffPermissions,
    });
    open(selinCard, { session: staff });
    expect(await screen.findByRole('button', { name: 'SMS gönder' })).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Paket sat' })).toBeNull();
  });

  it('neden metinleri', () => {
    expect(
      unavailableText({
        template: 'AppointmentReminder',
        available: false,
        unavailableReason: 'NoEligibleAppointment',
      }),
    ).toBe('Yaklaşan onaylı randevu yok');
    expect(
      unavailableText({
        template: 'DepositReminder',
        available: false,
        unavailableReason: 'DepositReminderAlreadySent',
      }),
    ).toBe('Bu randevu için kapora hatırlatması gönderildi');
    expect(
      unavailableText({
        template: 'AppointmentLink',
        available: false,
        unavailableReason: 'SubscriptionReadOnly',
      }),
    ).toBe('Aboneliğiniz salt okunur');
  });
});
