import { render, screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import DepositPage, { metadata } from './page';

describe('kapora', () => {
  it('açılış, üç kural, salonun dört işlemi ve kayıt bağlantısı', () => {
    vi.stubEnv('NEXT_PUBLIC_PANEL_URL', 'https://salon.example.test');
    render(<DepositPage />);
    expect(
      screen.getByRole('heading', { level: 1, name: 'Kapora sizin hesabınıza, komisyonsuz' }),
    ).toBeTruthy();
    for (const name of [
      'Yalnız daha önce gelmeyenlerden',
      'Her zaman',
      'Hiç kimseden',
      'Kapora geldi',
      'Hatırlat',
      'Kaporasız onayla',
      'Salon iade etti',
    ]) {
      expect(screen.getByRole('heading', { level: 3, name })).toBeTruthy();
    }
    for (const link of screen.getAllByRole('link', { name: /Ücretsiz dene/ })) {
      expect(link.getAttribute('href')).toBe('https://salon.example.test/kayit');
    }
  });

  it("havale süreleri site.json'dan; WhatsApp ve sektör adı anılmaz", () => {
    const { container } = render(<DepositPage />);
    expect(screen.getByText(/Havale süresini 1, 2 ya da 4 saat olarak seçersiniz/)).toBeTruthy();
    expect(container.textContent).not.toMatch(/WhatsApp|kuaför|berber|yakında/i);
  });

  it('SSS sayfada ve FAQPage verisinde aynı', () => {
    const { container } = render(<DepositPage />);
    const data = JSON.parse(
      container.querySelector('script[type="application/ld+json"]')?.textContent ?? '{}',
    ) as { '@type': string; mainEntity: { name: string }[] };
    expect(data['@type']).toBe('FAQPage');
    for (const item of data.mainEntity) {
      expect(screen.getByRole('heading', { level: 3, name: item.name })).toBeTruthy();
    }
    expect(data.mainEntity).toHaveLength(4);
  });

  it('canonical adresi /kapora/', () => {
    expect(metadata.alternates?.canonical).toMatch(/\/kapora\/$/);
  });
});
