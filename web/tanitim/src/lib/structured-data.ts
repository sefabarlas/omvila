import { pricing } from './pricing';
import type { Plan, Pricing } from './pricing';
import { site, siteUrl } from './site';

// schema.org verisi (JSON-LD, T-185): arama motorları ve yapay zekâ araçları ürünü, fiyatı ve SSS'yi buradan okur.
// Yalnız sayfada da görünen bilgi yazılır; puan, yorum ve müşteri sayısı yok (uydurma iddia yasağı). Hizmet
// sağlayıcının adı, adresi ve telefonu bilerek yazılmaz (T-155 (5)).

const context = 'https://schema.org';

function organizationId(): string {
  return `${siteUrl()}/#kurum`;
}

export function organization() {
  return {
    '@context': context,
    '@type': 'Organization',
    '@id': organizationId(),
    name: 'OMVILA',
    url: `${siteUrl()}/`,
    logo: `${siteUrl()}/imza/omvila-logo-imza.png`,
    description: 'Randevuyla çalışan her işletme için online randevu ve işletme yönetimi.',
    email: site.supportEmail,
  };
}

export function website() {
  return {
    '@context': context,
    '@type': 'WebSite',
    name: 'OMVILA',
    url: `${siteUrl()}/`,
    inLanguage: 'tr',
    publisher: { '@id': organizationId() },
  };
}

/** Kuruş → schema.org tutarı: 54900 → "549.00". */
function schemaPrice(amountMinor: number): string {
  const minor = String(amountMinor % 100).padStart(2, '0');
  return `${String(Math.trunc(amountMinor / 100))}.${minor}`;
}

function planOffer(plan: Plan, amountMinor: number, currency: string) {
  const price = schemaPrice(amountMinor);
  return {
    '@type': 'Offer',
    name: plan.name,
    description: plan.audience,
    url: `${siteUrl()}/fiyatlar/`,
    price,
    priceCurrency: currency,
    priceSpecification: {
      '@type': 'UnitPriceSpecification',
      price,
      priceCurrency: currency,
      unitCode: 'MON',
      valueAddedTaxIncluded: false,
    },
  };
}

export function softwareApplication(data: Pricing = pricing) {
  return {
    '@context': context,
    '@type': 'SoftwareApplication',
    name: 'OMVILA',
    url: `${siteUrl()}/`,
    description:
      'Randevuyla çalışan işletmeler için online randevu, ekip takvimi, hatırlatma, kapora takibi ve bekleme listesi.',
    applicationCategory: 'BusinessApplication',
    operatingSystem: 'Web',
    inLanguage: 'tr',
    publisher: { '@id': organizationId() },
    offers: data.plans.flatMap((plan) =>
      plan.monthlyPriceMinor === null
        ? []
        : [planOffer(plan, plan.monthlyPriceMinor, data.currency)],
    ),
  };
}

export function faqPage(items: { question: string; answer: string }[]) {
  return {
    '@context': context,
    '@type': 'FAQPage',
    mainEntity: items.map((item) => ({
      '@type': 'Question',
      name: item.question,
      acceptedAnswer: { '@type': 'Answer', text: item.answer },
    })),
  };
}

/** <script> içine güvenle yazılan JSON: "<" kaçırılır, metin betik etiketini kapatamaz. */
export function jsonLdText(data: object): string {
  return JSON.stringify(data).replaceAll('<', '\\u003c');
}
