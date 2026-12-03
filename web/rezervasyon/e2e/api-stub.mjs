// Uçtan uca testlerin API önü: salon kartı (publicGetBrand) sunucuda okunduğu için page.route ile yanıtlanamaz.
// Bu küçük sunucu salon kartlarını test verisiyle verir, diğer her isteği olduğu gibi Prism mock'a iletir.
// Kurgusal salonlar: kuafor-defne (tek şube), kuafor-defne-subeler (iki şube, Sube.png), kuafor-defne-kapali
// (online randevu kapalı, Durumlar.png). Bağımlılık yok (node:http).
import http from 'node:http';

const port = Number(process.env.STUB_PORT ?? 4011);
const prism = new URL(process.env.PRISM_URL ?? 'http://localhost:4010');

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
  rating: null,
  branches: [branch({})],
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
