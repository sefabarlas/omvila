import { existsSync } from 'node:fs';
import path from 'node:path';
import { act, fireEvent, render, screen, within } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import sitemap from '@/app/sitemap';
import { guideList, guidePath, guides, nextGuides } from '@/lib/guides';
import DepositGuidePage from './kuafor-kapora-iadesi/page';
import PriceListPage from './kuafor-fiyat-listesi/page';
import SessionFormPage from './musteri-takip-formu/page';
import GuidesPage from './page';
import BookPage from './randevu-defteri-excel/page';
import MessagesPage, { metadata } from './randevu-mesaji-ornekleri/page';
import NoShowPage from './randevuya-gelmeyen-musteri/page';

function jsonLd(container: HTMLElement): Record<string, unknown>[] {
  return [...container.querySelectorAll('script[type="application/ld+json"]')].map(
    (script) => JSON.parse(script.textContent) as Record<string, unknown>,
  );
}

class NoopObserver {
  observe = vi.fn();
  disconnect = vi.fn();
}

describe('rehber', () => {
  beforeEach(() => {
    vi.stubGlobal('IntersectionObserver', NoopObserver);
  });

  it('liste her yazıya bağlanır; yazılar site haritasında', () => {
    render(<GuidesPage />);
    const urls = sitemap().map((entry) => new URL(entry.url).pathname);
    expect(urls).toContain('/rehber/');
    for (const guide of guideList) {
      const link = screen.getByRole('link', { name: new RegExp(guide.name) });
      // Sondaki eğik çizgiyi Next derlemede ekler (trailingSlash).
      expect(`${link.getAttribute('href')?.replace(/\/$/, '') ?? ''}/`).toBe(guidePath(guide));
      expect(urls).toContain(guidePath(guide));
    }
  });

  it('yazı sonunda sıradaki üç yazı görünür, sondan başa döner', () => {
    expect(nextGuides(guides.messages).map((g) => g.slug)).toEqual(
      guideList.slice(1, 4).map((g) => g.slug),
    );
    expect(nextGuides(guides.noShow).map((g) => g.slug)).toEqual(
      guideList.slice(0, 3).map((g) => g.slug),
    );
  });

  it.each([
    ['mesaj örnekleri', MessagesPage, 11],
    ['gelmeyen müşteri', NoShowPage, 4],
  ])('%s: mesajlar tek SMS’e sığar, WhatsApp anılmaz', (_name, Page, count) => {
    const { container } = render(<Page />);
    const buttons = screen.getAllByRole('button', { name: /metnini kopyala$/ });
    expect(buttons).toHaveLength(count);
    for (const button of buttons) {
      const text = button.parentElement?.nextElementSibling?.textContent ?? '';
      expect(text.length).toBeGreaterThan(0);
      expect(text.length, text).toBeLessThanOrEqual(150);
    }
    expect(container.textContent).not.toMatch(/WhatsApp|!/);
  });

  it('kanonik adres sayfanın kendi adresidir', () => {
    expect(metadata.alternates?.canonical).toMatch(/\/rehber\/randevu-mesaji-ornekleri\/$/);
  });

  it('Kopyala metni panoya yazar ve bildirir; pano kapalıysa elle kopyalamayı söyler', async () => {
    const writeText = vi.fn().mockResolvedValueOnce(undefined).mockRejectedValueOnce(new Error());
    Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true });
    render(<MessagesPage />);
    const copy = async () => {
      await act(async () => {
        fireEvent.click(screen.getByRole('button', { name: 'Aynı gün metnini kopyala' }));
        await Promise.resolve();
      });
    };
    await copy();
    expect(writeText).toHaveBeenCalledWith('Bugün 14:30’da Kuaför Defne’de görüşmek üzere.');
    fireEvent.click(screen.getByRole('button', { name: 'Kopyalandı' }));
    expect(await screen.findByRole('button', { name: 'Metni seçip kopyalayın' })).toBeTruthy();
  });

  it.each([
    ['randevu defteri', BookPage, 'Örnek randevu defteri', 5],
    ['seans takibi', SessionFormPage, 'Örnek paket takibi', 4],
    ['fiyat listesi', PriceListPage, 'Belirsiz ve net hizmet adları', 6],
  ])('%s şablonu sitede durur ve üyeliksiz iner', (_name, Page, table, rows) => {
    render(<Page />);
    const link = screen.getByRole('link', { name: 'Şablonu indir' });
    const href = link.getAttribute('href') ?? '';
    expect(link.hasAttribute('download')).toBe(true);
    expect(existsSync(path.join(process.cwd(), 'public', href))).toBe(true);
    const example = screen.getByRole('region', { name: table });
    expect(within(example).getAllByRole('row')).toHaveLength(rows);
  });

  it('kapora yazısı resmî kaynakları ve hukuki notu gösterir; kartla ödeme anılmaz', () => {
    const { container } = render(<DepositGuidePage />);
    const sources = screen.getAllByRole('link', { name: /madde \d/ });
    expect(sources).toHaveLength(2);
    for (const link of sources) {
      expect(link.getAttribute('href')).toMatch(/^https:\/\/www\.mevzuat\.gov\.tr\//);
    }
    expect(screen.getByText(/hukuki danışmanlık yerine geçmez/)).toBeTruthy();
    expect(container.textContent).not.toMatch(/kredi kartı|kartla|WhatsApp/i);
  });

  it('fiyat listesi yazısı resmî kaynakları ve hukuki notu gösterir', () => {
    render(<PriceListPage />);
    const sources = screen.getAllByRole('link', { name: /Resmî Gazete/ });
    expect(sources).toHaveLength(2);
    for (const link of sources) {
      expect(link.getAttribute('href')).toMatch(/^https:\/\/www\.resmigazete\.gov\.tr\//);
    }
    expect(screen.getByText(/hukuki danışmanlık yerine geçmez/)).toBeTruthy();
  });

  it('yapılandırılmış veri sayfada görünen başlık ve tarihle aynı', () => {
    const { container } = render(<BookPage />);
    const data = jsonLd(container);
    expect(data.map((item) => item['@type'])).toEqual(['Article', 'BreadcrumbList', 'FAQPage']);
    const heading = screen.getByRole('heading', { level: 1 }).textContent;
    expect(data[0]).toMatchObject({ headline: heading, dateModified: '2026-12-26' });
    expect(container.querySelector('time')?.getAttribute('datetime')).toBe('2026-12-26');
  });
});
