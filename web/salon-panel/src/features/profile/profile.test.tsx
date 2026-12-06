import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { sessionFixture, staffPermissions } from '../../test/fake-api';
import { saveCrop } from '../../test/fake-crop';
import { renderApp } from '../../test/render-app';

// Kural: T-160 (Profilim): kişi kendi fotoğrafını ve adını değiştirir; unvan yalnız staff.manage; telefon değişmez.
// salon-paneli/Profilim, ProfilMenu.
afterEach(cleanup);

// jsdom'da resim çözme ve canvas yok: kırpma G/Ç'si sahte (hesap shared/crop/cropMath.test.ts'te).
vi.mock('@/shared/crop/crop-image', () =>
  import('../../test/fake-crop').then((module) => module.fakeCropImage),
);

const defne = '0193a8f0-0000-7000-8000-0000000000c1';
const staffSession = sessionFixture({
  permissions: staffPermissions,
  membership: { role: 'Staff', branchIds: [], staffId: defne },
});

describe('Profilim', () => {
  it('profil menüsündeki "Profilim" sayfayı açar', async () => {
    renderApp('/');
    const nav = await screen.findByRole('navigation', { name: 'Ana menü' });
    await userEvent.click(within(nav).getByRole('button', { name: 'Profil menüsü' }));
    await userEvent.click(screen.getByRole('menuitem', { name: 'Profilim' }));
    expect(await screen.findByRole('heading', { level: 1, name: 'Profilim' })).toBeTruthy();
  });

  it('personel kaydı yoksa menüde "Profilim" yok', async () => {
    renderApp('/', {
      session: sessionFixture({ membership: { role: 'Owner', branchIds: [], staffId: null } }),
    });
    const nav = await screen.findByRole('navigation', { name: 'Ana menü' });
    await userEvent.click(within(nav).getByRole('button', { name: 'Profil menüsü' }));
    expect(screen.queryByRole('menuitem', { name: 'Profilim' })).toBeNull();
  });

  it('adı sürümle kaydeder; telefon salt okunur', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/profil', { calls });
    const name = await screen.findByRole<HTMLInputElement>('textbox', { name: 'Adınız soyadınız' });
    expect(screen.getByRole<HTMLInputElement>('textbox', { name: 'Cep telefonu' }).disabled).toBe(
      true,
    );
    expect(screen.getByRole<HTMLInputElement>('textbox', { name: 'Cep telefonu' }).value).toBe(
      '0532 123 45 05',
    );
    await userEvent.clear(name);
    await userEvent.type(name, '  Defne   Kaya Yıldız ');
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    expect(await screen.findByText('Değişiklikler kaydedildi')).toBeTruthy();
    expect(calls['PATCH /api/v1/manage/me/profile If-Match']).toEqual(['7']);
    expect(calls['/api/v1/manage/me/profile']).toEqual([
      { fullName: 'Defne Kaya Yıldız', title: 'Kurucu · kuaför' },
    ]);
  });

  it('ad kurala uymazsa gönderilmez; sunucu reddederse alanın altında yazar', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/profil', { calls, saveError: 'validation_failed:fullName' });
    const name = await screen.findByRole('textbox', { name: 'Adınız soyadınız' });
    await userEvent.clear(name);
    await userEvent.type(name, 'D3fne');
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    expect(
      await screen.findByText(
        'Adınızı ve soyadınızı yalnız harfle yazın; kesme işareti ve tire kullanabilirsiniz.',
      ),
    ).toBeTruthy();
    expect(calls['/api/v1/manage/me/profile']).toBeUndefined();
    await userEvent.clear(name);
    await userEvent.type(name, 'Defne Kaya');
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    await waitFor(() => {
      expect(calls['/api/v1/manage/me/profile']).toHaveLength(1);
    });
    expect(
      await screen.findByText(
        'Adınızı ve soyadınızı yalnız harfle yazın; kesme işareti ve tire kullanabilirsiniz.',
      ),
    ).toBeTruthy();
  });

  it('personel rolünde unvan salt okunur ve gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/profil', { calls, session: staffSession });
    const title = await screen.findByRole<HTMLInputElement>('textbox', { name: 'Unvan' });
    expect(title.disabled).toBe(true);
    expect(screen.getByText('Personel rolünde salt okunur')).toBeTruthy();
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    await waitFor(() => {
      expect(calls['/api/v1/manage/me/profile']).toEqual([{ fullName: 'Defne Kaya' }]);
    });
  });

  it('fotoğrafı kendi personel kaydına sürümle yükler', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/profil', { calls, session: staffSession });
    const card = await screen.findByRole('region', { name: 'Fotoğraf' });
    expect(within(card).queryByRole('img', { name: 'Fotoğrafınız' })).toBeNull();
    await userEvent.upload(
      screen.getByLabelText('Fotoğraf dosyası'),
      new File(['jpg'], 'ben.jpg', { type: 'image/jpeg' }),
    );
    await saveCrop('Fotoğrafı kırpın');
    expect(await screen.findByText('Fotoğraf kaydedildi')).toBeTruthy();
    expect(calls[`PUT /api/v1/manage/staff/${defne}/photo If-Match`]).toEqual(['7']);
    expect(within(card).getByRole('img', { name: 'Fotoğrafınız' }).getAttribute('src')).toContain(
      'staff-photos/',
    );
  });

  it('fotoğraf: uygun olmayan dosya gönderilmez, sunucu reddi kartta yazar', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/profil', { calls, saveError: 'validation_failed:photo' });
    const input = await screen.findByLabelText('Fotoğraf dosyası');
    await userEvent.upload(input, new File(['gif'], 'a.gif', { type: 'image/gif' }), {
      applyAccept: false,
    });
    expect(await screen.findByText('Fotoğraf PNG veya JPG olmalı.')).toBeTruthy();
    expect(calls[`PUT /api/v1/manage/staff/${defne}/photo If-Match`]).toBeUndefined();
    await userEvent.upload(input, new File(['png'], 'a.png', { type: 'image/png' }));
    await saveCrop('Fotoğrafı kırpın');
    expect(await screen.findByText('Fotoğraf en az 400 × 400 piksel olmalı.')).toBeTruthy();
  });

  it('kayıt çakışmasında şerit gösterir', async () => {
    renderApp('/profil', { saveError: 'concurrency_conflict' });
    await screen.findByRole('textbox', { name: 'Adınız soyadınız' });
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    expect(await screen.findByText('Kayıt çakışması')).toBeTruthy();
  });
});
