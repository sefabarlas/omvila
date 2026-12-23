import { beforeEach, describe, expect, it, vi } from 'vitest';
import { pricing } from './pricing';
import { faqPage, jsonLdText, organization, softwareApplication, website } from './structured-data';

beforeEach(() => {
  vi.stubEnv('NEXT_PUBLIC_SITE_URL', 'https://omvila.example.test');
});

describe('yapılandırılmış veri', () => {
  it('kurum ve site adresi kanonik kökten; kişi adı, adres ve telefon yok', () => {
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_AD', 'Defne Kaya');
    const org = organization();
    expect(org).toMatchObject({
      '@type': 'Organization',
      name: 'OMVILA',
      url: 'https://omvila.example.test/',
    });
    expect(JSON.stringify(org)).not.toMatch(/Defne|address|telephone|taxID/);
    expect(website()).toMatchObject({ '@type': 'WebSite', inLanguage: 'tr' });
  });

  it("teklifler pricing.json'dan, KDV hariç ve aylık", () => {
    const app = softwareApplication();
    expect(app.offers).toHaveLength(pricing.plans.length);
    expect(app.offers[0]).toMatchObject({
      name: 'Tekil',
      price: '549.00',
      priceCurrency: 'TRY',
      priceSpecification: { valueAddedTaxIncluded: false, unitCode: 'MON' },
    });
    // Uydurma iddia yok: puan ve yorum yazılmaz.
    expect(JSON.stringify(app)).not.toMatch(/aggregateRating|review/i);
  });

  it('fiyatı belli olmayan plan teklif olarak yazılmaz', () => {
    const plans = pricing.plans.map((plan) => ({ ...plan, monthlyPriceMinor: null }));
    expect(softwareApplication({ ...pricing, plans }).offers).toEqual([]);
  });

  it('SSS soruları sırasıyla', () => {
    expect(faqPage([{ question: 'Soru?', answer: 'Cevap.' }]).mainEntity).toEqual([
      {
        '@type': 'Question',
        name: 'Soru?',
        acceptedAnswer: { '@type': 'Answer', text: 'Cevap.' },
      },
    ]);
  });

  it('betik etiketi metinden kapatılamaz', () => {
    const text = jsonLdText({ name: '</script>' });
    expect(text).not.toContain('<');
    expect(JSON.parse(text)).toEqual({ name: '</script>' });
  });
});
