import { render, screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { json, mockApi, problem } from '@/test/api-mock';
import PrivacyNoticePage, { generateMetadata } from './page';

vi.mock('next/navigation', () => ({
  notFound: () => {
    throw new Error('notFound');
  },
  permanentRedirect: (url: string) => {
    throw new Error(`permanentRedirect ${url}`);
  },
}));

const props = (slug: string) => ({ params: Promise.resolve({ slug }) });

const notice = {
  brandName: 'Kuaför Defne',
  version: '2026-12-03',
  updatedOn: '2026-12-03',
  text: 'Kuaför Defne olarak verilerinizi işliyoruz.\n\nVeri sorumlusu: Kuaför Defne.',
};

describe('aydınlatma metni sayfası', () => {
  it('salonun adını, güncelleme gününü ve paragrafları gösterir', async () => {
    const calls = mockApi(() => json(200, notice));

    render(await PrivacyNoticePage(props('kuafor-defne')));

    expect(screen.getByRole('heading', { level: 1, name: 'Aydınlatma metni' })).toBeTruthy();
    expect(screen.getByText('Kuaför Defne')).toBeTruthy();
    expect(screen.getByText('Son güncelleme: 3 Aralık 2026')).toBeTruthy();
    expect(screen.getByText('Kuaför Defne olarak verilerinizi işliyoruz.')).toBeTruthy();
    expect(screen.getByText('Veri sorumlusu: Kuaför Defne.')).toBeTruthy();
    expect(
      screen.getByRole('link', { name: 'Rezervasyon sayfasına dön' }).getAttribute('href'),
    ).toBe('/kuafor-defne');
    expect(calls[0]?.url).toBe(
      'http://localhost:4010/api/v1/public/brands/kuafor-defne/privacy-notice',
    );
    expect((await generateMetadata(props('kuafor-defne'))).title).toBe(
      'Kuaför Defne · Aydınlatma metni',
    );
  });

  it('eski bağlantı adını yeni adresin metnine yönlendirir', async () => {
    mockApi(
      () =>
        new Response(null, {
          status: 301,
          headers: { Location: '/api/v1/public/brands/defne-salon/privacy-notice' },
        }),
    );
    await expect(PrivacyNoticePage(props('kuafor-defne'))).rejects.toThrow(
      'permanentRedirect /defne-salon/aydinlatma',
    );
  });

  it('bilinmeyen salon ve geçersiz ad bulunamadı olur', async () => {
    mockApi(() => problem(404, 'not_found'));
    await expect(PrivacyNoticePage(props('olmayan-salon'))).rejects.toThrow('notFound');
    await expect(PrivacyNoticePage(props('X!'))).rejects.toThrow('notFound');
  });
});
