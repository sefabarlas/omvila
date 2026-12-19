// Uçtan uca testlerin API önü: salon kartı (publicGetBrand) sunucuda okunduğu için page.route ile yanıtlanamaz.
// Bu küçük sunucu salon kartlarını test verisiyle verir, diğer her isteği olduğu gibi Prism mock'a iletir.
// Kurgusal salonlar: kuafor-defne (tek şube), kuafor-defne-subeler (iki şube, Sube.png), kuafor-defne-kapali
// (online randevu kapalı, Durumlar.png). Bağımlılık yok (node:http).
import { readFileSync } from 'node:fs';
import http from 'node:http';

const port = Number(process.env.STUB_PORT ?? 4011);
const prism = new URL(process.env.PRISM_URL ?? 'http://localhost:4010');

// Galeri (T-165; Sube.png, Main.png): gerçek fotoğraf yok; soyut görseller açık temanın tokenlarıyla çizilir.
const tokenCss = readFileSync(
  new URL('../../../packages/design-tokens/dist/mobil.css', import.meta.url),
  'utf8',
);
const token = (name) => new RegExp(`--${name}:\\s*([^;]+);`).exec(tokenCss)?.[1]?.trim() ?? 'gray';
const galleryArt = [
  ['blok-kum', 'zemin-marka', 'blok-vurgu'],
  ['zemin-marka', 'marka', 'blok-kum'],
  ['zemin-vurgu-yumusak', 'blok-vurgu', 'zemin-marka'],
  ['zemin-marka-yumusak', 'marka', 'vurgu'],
].map(
  ([back, first, second], index) =>
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 300"><rect width="400" height="300" fill="${token(back)}"/>` +
    `<circle cx="${String(130 + index * 20)}" cy="150" r="90" fill="${token(first)}"/>` +
    `<rect x="230" y="${String(70 + index * 10)}" width="110" height="150" fill="${token(second)}"/></svg>`,
);
const galleryPath = /^\/test-gallery\/(\d)\.svg$/;
const gallery = galleryArt.map((_, index) => ({
  id: `0190a000-0000-7000-8000-00000000090${String(index)}`,
  url: `http://localhost:${String(port)}/test-gallery/${String(index)}.svg`,
}));

const branch = (overrides) => ({
  id: '0190a000-0000-7000-8000-000000000002',
  name: 'Kadıköy',
  addressLine: 'Moda Cad. 42',
  district: 'Kadıköy',
  city: 'İstanbul',
  phone: '+905321234567',
  latitude: 40.987,
  longitude: 29.026,
  timeZone: 'Europe/Istanbul',
  openNow: true,
  todayClosesAt: '20:00',
  nextOpeningUtc: null,
  ...overrides,
});

const brand = (overrides) => ({
  id: '0190a000-0000-7000-8000-000000000001',
  name: 'Kuaför Defne',
  slug: 'kuafor-defne',
  shortDescription: 'Saç, bakım ve makyajda 12 yıllık deneyim.',
  logoUrl: null,
  industryLabel: 'Kuaför',
  coverColor: 'petrol',
  showPrices: true,
  bookingEnabled: true,
  privacyNoticeVersion: '2026-12-03',
  // Canlıdaki durum (T-177): WhatsApp ve SMS ikisi de açık; Bilgileriniz'de "SMS ile al" görünür (H-07 K3).
  messageChannels: { whatsAppEnabled: true, smsEnabled: true },
  rating: null,
  branches: [branch({})],
  gallery,
  ...overrides,
});

const brands = {
  'kuafor-defne': brand({}),
  'kuafor-defne-subeler': brand({
    slug: 'kuafor-defne-subeler',
    branches: [
      branch({}),
      branch({
        id: '0190a000-0000-7000-8000-000000000003',
        name: 'Nişantaşı',
        addressLine: 'Abdi İpekçi Cad. 18',
        district: 'Şişli',
        phone: '+905321234568',
        openNow: false,
        todayClosesAt: null,
        // Açılış saati verilmez: "Yarın 10:00'da açılır" etiketi saate bağlıdır; şube adımı sunucuda gerçek saatle,
        // tarayıcıda testin sabit saatiyle çizilince hidrasyon uyuşmazlığı olur. Etiket "Şu an kapalı".
        nextOpeningUtc: null,
      }),
    ],
  }),
  'kuafor-defne-kapali': brand({ slug: 'kuafor-defne-kapali', bookingEnabled: false }),
};

// Standart metnin kısaltılmış hâli (api StandardPrivacyNotice; Aydinlatma.png).
const privacyNotice = {
  brandName: 'Kuaför Defne',
  version: '2026-12-03',
  updatedOn: '2026-12-03',
  text: [
    'Kuaför Defne olarak, randevunuz için paylaştığınız kişisel verileri 6698 sayılı Kişisel Verilerin Korunması Kanunu (KVKK) uyarınca aşağıda anlatıldığı gibi işliyoruz.',
    'Veri sorumlusu: Randevu kayıtlarınızın veri sorumlusu Kuaför Defne. Randevu sistemi OMVILA tarafından sağlanır; OMVILA verilerinizi veri işleyen olarak yalnız bizim adımıza ve talimatımızla işler.',
    'İşlenen veriler ve amaçlar: Ad soyad ve cep telefonu numaranızı randevuyu oluşturmak, onaylamak ve size ulaşmak için işliyoruz. Hukuki sebebi sözleşmenin kurulması ve ifasıdır (KVKK md. 5/2-c).',
    'Kampanya ve indirim mesajları yalnız ayrıca onay verirseniz gönderilir. Onay vermemeniz randevu almanızı etkilemez.',
    'Saklama: Verileriniz son randevunuzdan sonra 3 yıl saklanır; süre dolunca silinir veya anonim hale getirilir.',
    "Haklarınız: KVKK'nın 11. maddesindeki haklarınız için 0532 123 45 67 üzerinden bize başvurabilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz yanıtlanır.",
  ].join('\n\n'),
};

const brandPath = /^\/api\/v1\/public\/brands\/([a-z0-9-]+)$/;
const noticePath = /^\/api\/v1\/public\/brands\/([a-z0-9-]+)\/privacy-notice$/;

http
  .createServer((request, response) => {
    const url = new URL(request.url ?? '/', prism);
    const art = galleryArt[Number(galleryPath.exec(url.pathname)?.[1] ?? -1)];
    if (art) {
      response.writeHead(200, { 'Content-Type': 'image/svg+xml' });
      response.end(art);
      return;
    }

    const slug = request.method === 'GET' ? brandPath.exec(url.pathname)?.[1] : undefined;
    const noticeSlug = request.method === 'GET' ? noticePath.exec(url.pathname)?.[1] : undefined;
    if (noticeSlug && brands[noticeSlug]) {
      response.writeHead(200, { 'Content-Type': 'application/json' });
      response.end(JSON.stringify({ ...privacyNotice, brandName: brands[noticeSlug].name }));
      return;
    }
    const stub = slug ? brands[slug] : undefined;
    if (stub) {
      response.writeHead(200, { 'Content-Type': 'application/json' });
      response.end(JSON.stringify(stub));
      return;
    }

    const upstream = http.request(
      url,
      { method: request.method, headers: { ...request.headers, host: prism.host } },
      (reply) => {
        response.writeHead(reply.statusCode ?? 502, reply.headers);
        reply.pipe(response);
      },
    );
    upstream.on('error', () => {
      response.writeHead(502);
      response.end();
    });
    request.pipe(upstream);
  })
  .listen(port, () => {
    console.log(`api-stub http://localhost:${String(port)} -> ${prism.origin}`);
  });
