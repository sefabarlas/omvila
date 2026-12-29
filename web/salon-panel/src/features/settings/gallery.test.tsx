import { cleanup, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { galleryPhotoFixture } from '../../test/fake-api';
import { fakeCropImage, findCropDialog, saveCrop } from '../../test/fake-crop';
import { renderApp } from '../../test/render-app';

// jsdom'da resim çözme ve canvas yok: kırpma G/Ç'si sahte (4:3 hesabı shared/crop/cropMath.test.ts'te).
vi.mock('@/shared/crop/crop-image', () =>
  import('../../test/fake-crop').then((module) => module.fakeCropImage),
);

// Kural: T-165 (ürün sahibi kararı, 6 Ara 2026): Ayarlar › İşletme bilgileri › Galeri (salon-paneli/AyarlarIsletme,
// GaleriKirp); en fazla 10 fotoğraf, 4:3 kırpma, ekle/sil/sıra If-Match ile; 412 "Kayıt çakışması".
afterEach(cleanup);

const galleryCard = async () => screen.findByRole('region', { name: 'Galeri' });

describe('Galeri', () => {
  it('boşken sayaç 0 / 10 ve boş hâl görünür', async () => {
    renderApp('/ayarlar/isletme');
    const card = await galleryCard();
    expect(within(card).getByText('0 / 10 fotoğraf')).toBeTruthy();
    expect(within(card).getByText('Henüz fotoğraf yok')).toBeTruthy();
    expect(within(card).queryByRole('list')).toBeNull();
    // T-191 (7): galeri metinleri "işletme" der.
    expect(card.textContent).not.toMatch(/salon/i);
  });

  it('seçilen fotoğraf 4:3 kırpılır ve sürümle yüklenir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    await galleryCard();
    await userEvent.upload(
      screen.getByLabelText('Galeri fotoğrafı dosyası'),
      new File(['jpg'], 'salon.jpg', { type: 'image/jpeg' }),
    );
    const dialog = await findCropDialog('Fotoğrafı kırpın');
    expect(within(dialog).getByText(/4:3 kırpılır/)).toBeTruthy();
    expect(calls['POST /api/v1/manage/brand/gallery If-Match']).toBeUndefined();
    await saveCrop('Fotoğrafı kırpın');
    expect(await screen.findByText('Fotoğraf eklendi')).toBeTruthy();
    expect(fakeCropImage.renderCrop.mock.lastCall?.[2]).toBe('photo');
    expect(fakeCropImage.renderCrop.mock.lastCall?.[3]).toBe('galeri');
    // Sahte resim 800 × 800: 4:3 çerçeve 800 × 600 alır.
    expect(fakeCropImage.renderCrop.mock.lastCall?.[1].outputHeight).toBe(600);
    expect(calls['POST /api/v1/manage/brand/gallery If-Match']).toEqual(['7']);
    const card = await galleryCard();
    expect(within(card).getByText('1 / 10 fotoğraf')).toBeTruthy();
    expect(
      within(card).getByRole('img', { name: 'Galeri fotoğrafı 1 / 1' }).getAttribute('src'),
    ).toContain('gallery-photos/');
  });

  it('sağa taşı yeni sırayı tam liste olarak gönderir; uçtaki ok pasif', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls, galleryPhotos: 3 });
    const card = await galleryCard();
    const left = within(card).getAllByRole('button', { name: 'Sola taşı' });
    const right = within(card).getAllByRole('button', { name: 'Sağa taşı' });
    expect(left[0]?.hasAttribute('disabled')).toBe(true);
    expect(right[2]?.hasAttribute('disabled')).toBe(true);
    const [first, second, third] = [0, 1, 2].map((i) => galleryPhotoFixture(i).id);
    const [moveFirst] = right;
    if (!moveFirst) throw new Error('Sağa taşı yok');
    await userEvent.click(moveFirst);
    expect(calls['PUT /api/v1/manage/brand/gallery/order If-Match']).toEqual(['7']);
    expect(calls['/api/v1/manage/brand/gallery/order']).toEqual([
      { photoIds: [second, first, third] },
    ]);
  });

  it('kaldır fotoğrafı sürümle siler', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls, galleryPhotos: 2 });
    const card = await galleryCard();
    const [, second] = within(card).getAllByRole('button', { name: 'Fotoğrafı kaldır' });
    if (!second) throw new Error('İkinci fotoğraf yok');
    await userEvent.click(second);
    expect(await screen.findByText('Fotoğraf kaldırıldı')).toBeTruthy();
    const photoId = galleryPhotoFixture(1).id;
    expect(calls[`DELETE /api/v1/manage/brand/gallery/${photoId} If-Match`]).toEqual(['7']);
    expect(within(card).getByText('1 / 10 fotoğraf')).toBeTruthy();
  });

  it('10 fotoğrafta Fotoğraf ekle pasif', async () => {
    renderApp('/ayarlar/isletme', { galleryPhotos: 10 });
    const card = await galleryCard();
    expect(within(card).getByText('10 / 10 fotoğraf')).toBeTruthy();
    expect(
      within(card).getByRole('button', { name: 'Fotoğraf ekle' }).hasAttribute('disabled'),
    ).toBe(true);
  });

  it('sunucu sınırı bildirirse kartta yazar', async () => {
    renderApp('/ayarlar/isletme', { saveError: 'validation_failed:gallery' });
    await galleryCard();
    await userEvent.upload(
      screen.getByLabelText('Galeri fotoğrafı dosyası'),
      new File(['jpg'], 'salon.jpg', { type: 'image/jpeg' }),
    );
    await saveCrop('Fotoğrafı kırpın');
    expect(await screen.findByText('En fazla 10 fotoğraf eklenebilir.')).toBeTruthy();
  });

  it('PNG/JPG olmayan dosya kırpılmaz, gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    await galleryCard();
    await userEvent.upload(
      screen.getByLabelText('Galeri fotoğrafı dosyası'),
      new File(['gif'], 'salon.gif', { type: 'image/gif' }),
      { applyAccept: false },
    );
    expect(await screen.findByText('Fotoğraf PNG veya JPG olmalı.')).toBeTruthy();
    expect(screen.queryByRole('dialog', { name: 'Fotoğrafı kırpın' })).toBeNull();
    expect(calls['/api/v1/manage/brand/gallery']).toBeUndefined();
  });

  it('412 gelirse Kayıt çakışması şeridi çıkar', async () => {
    renderApp('/ayarlar/isletme', { galleryPhotos: 1, saveError: 'concurrency_conflict' });
    const card = await galleryCard();
    await userEvent.click(within(card).getByRole('button', { name: 'Fotoğrafı kaldır' }));
    expect(await screen.findByText('Kayıt çakışması')).toBeTruthy();
  });
});
