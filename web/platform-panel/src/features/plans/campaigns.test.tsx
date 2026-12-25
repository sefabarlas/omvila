import { cleanup, fireEvent, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { sessionFixture } from '@/test/fake-api';
import { renderApp } from '@/test/render-app';
import { campaignDates } from './campaigns';

// Kural: platform-paneli/PPlanlar "Kampanyalar", PKampanyaEkle, PKampanyaBitir (T-188): planlanan düzenlenir, süren yalnız
// bitirilir, biten kilitlidir; tarih çakışması alanlarda gösterilir; Destek görür, butonlar kilitli. Saat: 20.11.2026.
afterEach(cleanup);

const finance = { session: sessionFixture('PlatformFinance') };
const table = () => screen.findByRole('table', { name: 'Kampanyalar' });

async function openAdd() {
  await table();
  await userEvent.click(screen.getByRole('button', { name: 'Kampanya ekle' }));
  return within(await screen.findByRole('dialog', { name: 'Kampanya ekle' }));
}

async function fill(dialog: Awaited<ReturnType<typeof openAdd>>, days = '30') {
  await userEvent.type(dialog.getByLabelText('Kampanya adı'), 'Açılış');
  fireEvent.change(dialog.getByLabelText('Başlangıç'), { target: { value: '2026-12-26' } });
  fireEvent.change(dialog.getByLabelText('Son kayıt günü'), { target: { value: '2027-01-31' } });
  await userEvent.type(dialog.getByLabelText('Deneme süresi (gün)'), days);
  await userEvent.type(dialog.getByLabelText('Deneme hediyesi (SMS)'), '400');
  await userEvent.type(dialog.getByLabelText('Sitede görünen metin'), '31 Ocak’a kadar 30 gün.');
  await userEvent.click(dialog.getByRole('button', { name: 'Kampanyayı kaydet' }));
}

describe('deneme kampanyaları', () => {
  it('tarih aralığında ortak ay ve yıl bir kez yazılır', () => {
    const dates = (startsOn: string, endsOn: string) => campaignDates({ startsOn, endsOn });
    expect(dates('2027-03-01', '2027-03-31')).toBe('1 – 31 Mart 2027');
    expect(dates('2027-03-05', '2027-04-10')).toBe('5 Mart – 10 Nisan 2027');
    expect(dates('2026-12-26', '2027-01-31')).toBe('26 Aralık 2026 – 31 Ocak 2027');
    expect(dates('2027-03-01', '2027-03-01')).toBe('1 Mart 2027');
  });

  it('liste: durum, kayıt sayısı ve duruma göre eylemler', async () => {
    renderApp('/planlar', finance);
    const rows = within(await table());
    const planned = within(rows.getByRole('row', { name: /Bahar/ }));
    expect(planned.getByText('Planlandı')).toBeTruthy();
    expect(planned.getByRole('button', { name: 'Düzenle: Bahar' })).toBeTruthy();
    const active = within(rows.getByRole('row', { name: /Açılış/ }));
    expect(active.getByText('Sürüyor')).toBeTruthy();
    expect(active.getByText('18')).toBeTruthy();
    expect(active.queryByRole('button', { name: /Düzenle/ })).toBeNull();
    expect(active.getByRole('button', { name: 'Bitir: Açılış' })).toBeTruthy();
    const ended = within(rows.getByRole('row', { name: /Bitti/ }));
    expect(ended.queryByRole('button')).toBeNull();
  });

  it('kampanya yoksa standart deneme yazılır; Destekte ekleme kilitli', async () => {
    renderApp('/planlar', { platform: { campaigns: [] } });
    expect(await screen.findByText('Kampanya yok')).toBeTruthy();
    expect(
      screen.getByText('Yeni kayıtlara standart deneme uygulanır: 14 gün ve 200 SMS.'),
    ).toBeTruthy();
    const add = screen.getByRole<HTMLButtonElement>('button', { name: 'Kampanya ekle' });
    expect(add.disabled).toBe(true);
  });

  it('Destekte satır butonları kilitli ve kampanyanın adıyla okunur', async () => {
    renderApp('/planlar');
    const rows = within(await table());
    for (const name of ['Düzenle: Bahar', 'Bitir: Açılış']) {
      expect(rows.getByRole<HTMLButtonElement>('button', { name }).disabled).toBe(true);
    }
  });

  it('standarttan kısa deneme kaydedilmez; geçerli kampanya kaydedilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/planlar', { ...finance, calls });
    const dialog = await openAdd();
    await fill(dialog, '10');
    expect(await dialog.findByText('En az 14 gün yazın.')).toBeTruthy();
    await userEvent.clear(dialog.getByLabelText('Deneme süresi (gün)'));
    await userEvent.type(dialog.getByLabelText('Deneme süresi (gün)'), '30');
    await userEvent.click(dialog.getByRole('button', { name: 'Kampanyayı kaydet' }));
    expect(await screen.findByText('Kampanya kaydedildi')).toBeTruthy();
    expect(calls['/api/v1/admin/trial-campaigns']).toContainEqual({
      name: 'Açılış',
      startsOn: '2026-12-26',
      endsOn: '2027-01-31',
      trialDays: 30,
      trialCredits: 400,
      siteText: '31 Ocak’a kadar 30 gün.',
    });
  });

  it('çakışan tarih iki tarih alanında gösterilir', async () => {
    renderApp('/planlar', { ...finance, platform: { campaignError: 'trial_campaign_overlap' } });
    const dialog = await openAdd();
    await fill(dialog);
    expect(await dialog.findAllByText('Bu tarihlerde başka bir kampanya var.')).toHaveLength(2);
  });

  it('sunucunun üst sınırı alan hatası olur', async () => {
    renderApp('/planlar', { ...finance, platform: { campaignError: 'validation_failed' } });
    const dialog = await openAdd();
    await fill(dialog, '500');
    expect(await dialog.findByText('Bu süre izin verilen aralığın dışında.')).toBeTruthy();
  });

  it('planlanan kampanya mevcut değerlerle açılır ve If-Match ile kaydedilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/planlar', { ...finance, calls });
    await userEvent.click(await screen.findByRole('button', { name: 'Düzenle: Bahar' }));
    const dialog = within(await screen.findByRole('dialog', { name: 'Kampanyayı düzenle' }));
    expect(dialog.getByLabelText<HTMLInputElement>('Deneme süresi (gün)').value).toBe('21');
    await userEvent.click(dialog.getByRole('button', { name: 'Kampanyayı kaydet' }));
    expect(await screen.findByText('Kampanya kaydedildi')).toBeTruthy();
    const key = Object.keys(calls).find((k) => k.startsWith('PUT') && k.endsWith('If-Match'));
    expect(calls[key ?? '']?.[0]).toBe('W/"512"');
  });

  it('süren kampanya bitirilir; 412 çakışma şeridi gösterir', async () => {
    renderApp('/planlar', finance);
    await userEvent.click(await screen.findByRole('button', { name: 'Bitir: Açılış' }));
    const dialog = within(await screen.findByRole('dialog', { name: 'Kampanyayı bitir' }));
    expect(dialog.getByText(/Kampanyayla kaydolan 18 markanın hakkı değişmez/)).toBeTruthy();
    await userEvent.click(dialog.getByRole('button', { name: 'Kampanyayı bitir' }));
    expect(await screen.findByText('Kampanya bitirildi')).toBeTruthy();
    cleanup();

    renderApp('/planlar', { ...finance, platform: { campaignError: 'concurrency_conflict' } });
    await userEvent.click(await screen.findByRole('button', { name: 'Bitir: Açılış' }));
    await userEvent.click(await screen.findByRole('button', { name: 'Kampanyayı bitir' }));
    expect(await screen.findByText('Kayıt çakışması.')).toBeTruthy();
  });
});
