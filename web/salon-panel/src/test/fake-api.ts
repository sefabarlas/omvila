import type { ManageSession } from '@/app/api';
import { createAccessFake } from './fake-access';
import type { AccessFakeOptions } from './fake-access';
import { createCalendarFake } from './fake-calendar';
import type { CalendarFakeOptions } from './fake-calendar';
import { createCustomersFake } from './fake-customers';
import type { CustomersFakeOptions } from './fake-customers';
import { createNotificationsFake } from './fake-notifications';
import type { NotificationsFakeOptions } from './fake-notifications';
import { createNotificationSettingsFake } from './fake-notification-settings';
import type { NotificationSettingsFakeOptions } from './fake-notification-settings';
import { createQueuesFake } from './fake-queues';
import type { QueuesFakeOptions } from './fake-queues';
import { createGiftVouchersFake } from './fake-gift-vouchers';
import { createProductsFake } from './fake-products';
import type { ProductsFakeOptions } from './fake-products';
import type { GiftVouchersFakeOptions } from './fake-gift-vouchers';
import { createLoyaltyFake } from './fake-loyalty';
import type { LoyaltyFakeOptions } from './fake-loyalty';
import { createPackagesFake } from './fake-packages';
import type { PackagesFakeOptions } from './fake-packages';
import { createSalesFake } from './fake-sales';
import type { SalesFakeOptions } from './fake-sales';
import { createReportsFake } from './fake-reports';
import type { ReportsFakeOptions } from './fake-reports';
import { createReviewsFake } from './fake-reviews';
import type { ReviewsFakeOptions } from './fake-reviews';
import { createSubscriptionFake } from './fake-subscription';
import type { SubscriptionFakeOptions } from './fake-subscription';

// Test için sahte API: üretilmiş istemcinin fetch'i yerine geçer (gerçek ağ yok). Veriler sözleşme örnekleriyle aynı.
export const ownerPermissions = [
  'settings.manage',
  'settings.payment',
  'service.manage',
  'staff.manage',
  'calendar.view',
  'calendar.view.all-staff',
  'appointment.create',
  'appointment.update',
  'appointment.cancel',
  'appointment.approve',
  'appointment.checkin',
  'appointment.deposit.mark',
  'appointment.complete',
  'payment.collect',
  'cash.close',
  'customer.view',
  'customer.phone.view',
  'customer.edit',
  'report.view',
  'commission.view',
  'timeoff.request',
  'waitlist.manage',
  'walkin.manage',
  'review.view',
  'review.reply',
  'customer.merge',
  'customer.import',
  'customer.export',
  'customer.kvkk',
  'package.sell',
  'package.manage',
  'product.manage',
  'stock.manage',
  'loyalty.adjust',
  'settings.roles',
  'subscription.manage',
];
export const staffPermissions = [
  'calendar.view',
  'appointment.create',
  'appointment.update',
  'appointment.cancel',
  'appointment.checkin',
  'customer.view',
  'customer.edit',
  'timeoff.request',
  'walkin.manage',
  'commission.view',
];

export function sessionFixture(overrides: Partial<ManageSession> = {}): ManageSession {
  return {
    user: {
      id: '0193a8f0-0000-7000-8000-000000000001',
      fullName: 'Defne Kaya',
      phoneMasked: '0532 *** ** 05',
    },
    brand: {
      id: '0193a8f0-0000-7000-8000-00000000000a',
      name: 'Kuaför Defne',
      slug: 'kuafor-defne',
      status: 'Onboarding',
    },
    membership: { role: 'Owner', branchIds: [], staffId: '0193a8f0-0000-7000-8000-0000000000c1' },
    permissions: ownerPermissions,
    branches: [{ id: '0193a8f0-0000-7000-8000-0000000000b1', name: 'Merkez' }],
    subscription: { status: 'Trialing', trialEndsOn: '2026-12-09' },
    ...overrides,
  };
}

export interface FakeApiOptions {
  /** Yenileme çerezi var mı (sayfa yenilendiğinde oturum sürer mi). */
  signedIn?: boolean;
  session?: ManageSession;
  /** Marka askıda: oturum, yenileme ve çıkış dışındaki uçlar 403 `brand_suspended` (dilim-13); testte değişir. */
  failing?: { suspended: boolean };
  /** Doğrulama sonucu: kayıtlı numara (SignedIn), kayıtsız (SignupRequired) veya hata kodu. */
  verify?: 'SignedIn' | 'SignupRequired' | 'otp_invalid' | 'otp_attempts_exceeded';
  /** İstek gövdeleri (yol → gövde listesi). */
  calls?: Record<string, unknown[]>;
  /** Tamamlanmış kurulum adımları (BusinessCreated kayıtla tamam). */
  doneSteps?: string[];
  /** Kaydetme yanıtı: 412 kayıt çakışması veya sunucu hata kodu (slug_unavailable, validation_failed:phone). */
  saveError?:
    | 'concurrency_conflict'
    | 'slug_unavailable'
    | 'phone_already_exists'
    | 'validation_failed:phone'
    | 'validation_failed:iban'
    | 'validation_failed:photo'
    | 'validation_failed:fullName'
    | 'validation_failed:logo'
    | 'validation_failed:gallery';
  /** Hazır listede bu adlar markada zaten hizmet: sunucu items[i].templateId = already_exists döner. */
  existingServiceNames?: string[];
  /** Pasif hizmetler (HizmetlerPasif); PUT ile durumları değişir. */
  inactiveServiceIds?: string[];
  /** Pasifleştirme 409 service_in_use; değer yanıtın meta'sıdır (HizmetPasifEngel). */
  serviceUsage?: Record<string, unknown>;
  /** Markanın yüklü logosu var mı (AyarlarIsletme: Logoyu değiştir ve Kaldır). */
  brandLogo?: boolean;
  /** Galerideki fotoğraf sayısı (AyarlarIsletme Galeri kartı; T-165). Ekleme, sıra ve kaldırma durumu değiştirir. */
  galleryPhotos?: number;
  /** Defne Kaya'nın fotoğrafı var mı (Personel kartında Kaldır; T-160 (1)). Yükleme ve kaldırma durumu değiştirir. */
  staffPhoto?: boolean;
  /** Aktif IBAN var mı (kapora ayarları; bank-account GET configured). */
  depositAvailable?: boolean;
  /** Şube eklerken plan sınırı (403 + meta.planLimit). */
  branchLimitReached?: boolean;
  /** Hizmetler dolu mu (yoksa HizmetlerBos). */
  withServices?: boolean;
  /** Yalnız işletme sahibi var (PersonelBos). */
  onlyOwner?: boolean;
  /** İzin eklerken etkilenen randevu sayısı. */
  affectedAppointments?: number;
  /** Takvim uçlarının hata yanıtları (sürükle-bırak, durum eylemleri). */
  calendar?: CalendarFakeOptions;
  /** Müşteri uçları (boş marka). */
  customers?: CustomersFakeOptions;
  /** Bildirim paneli uçları. */
  notifications?: NotificationsFakeOptions;
  /** Bildirim ve SMS ayarları uçları. */
  notificationSettings?: NotificationSettingsFakeOptions;
  /** Bekleme listesi ve kapıda sıra uçları. */
  queues?: QueuesFakeOptions;
  /** Kasa ve müşteri paketi uçları. */
  sales?: SalesFakeOptions;
  /** Değerlendirme uçları. */
  reviews?: ReviewsFakeOptions;
  /** Paket tanımları, müşteri paketleri, satış ve iade. */
  packages?: PackagesFakeOptions;
  /** Sadakat kartı kuralı ve müşteri kartı. */
  loyalty?: LoyaltyFakeOptions;
  /** Hediye çekleri (liste, satış, ayrıntı, kodla arama, iptal). */
  giftVouchers?: GiftVouchersFakeOptions;
  products?: ProductsFakeOptions;
  /** Genel bakış, raporlar ve Primim uçları. */
  reports?: ReportsFakeOptions;
  /** Kullanıcılar ve roller, KVKK ayarları, veri dışa aktarma, Google Takvim. */
  access?: AccessFakeOptions;
  /** Abonelik, fatura, havale bildirimi ve kontör satın alma. */
  subscription?: SubscriptionFakeOptions;
}

export const branchId = '0193a8f0-0000-7000-8000-0000000000b1';

export const branchFixture = {
  id: branchId,
  name: 'Merkez',
  slug: 'merkez',
  addressLine: 'Moda Cad. 42',
  district: 'Kadıköy',
  city: 'İstanbul',
  postalCode: null,
  latitude: null,
  longitude: null,
  phone: null,
  email: null,
  timeZone: 'Europe/Istanbul',
  slotIntervalMinutes: null,
  isActive: true,
  version: '5',
};

export const secondBranchId = '0193a8f0-0000-7000-8000-0000000000b2';
const categoryHair = '0193a8f0-0000-7000-8000-0000000000e1';
const categoryColor = '0193a8f0-0000-7000-8000-0000000000e2';
const staffDefne = '0193a8f0-0000-7000-8000-0000000000c1';
const staffMert = '0193a8f0-0000-7000-8000-0000000000c2';
const staffCan = '0193a8f0-0000-7000-8000-0000000000c3';
const staffPhotoUrl =
  'https://api.test/api/v1/public/staff-photos/0193a1b27c4d7e8f9a0b1c2d3e4f5a61.jpg';

export const categoriesFixture = [
  { id: categoryHair, name: 'Saç', sortOrder: 1, isActive: true, serviceCount: 2 },
  { id: categoryColor, name: 'Renk', sortOrder: 2, isActive: true, serviceCount: 0 },
];

const staffMember = (id: string, fullName: string, role: string) => ({
  id,
  fullName,
  displayName: null,
  title: null,
  photoUrl: null as string | null,
  calendarColor: '#0F6E5C',
  isBookableOnline: true,
  isActive: true,
  branchIds: [branchId],
  role,
  membershipStatus: 'Active',
});

export const staffFixture = [
  staffMember(staffDefne, 'Defne Kaya', 'Owner'),
  staffMember(staffMert, 'Mert Demir', 'Staff'),
  staffMember(staffCan, 'Can Yücel', 'Staff'),
];

const serviceBase = {
  description: null,
  bufferBeforeMinutes: 0,
  bufferAfterMinutes: 0,
  requiresApproval: null,
  minNoticeMinutes: null,
  maxAdvanceDays: null,
  resourceTypeId: null,
  isActive: true,
  stages: [],
};

export const servicesFixture = [
  {
    ...serviceBase,
    id: '0193a8f0-0000-7000-8000-0000000000f1',
    categoryId: categoryHair,
    name: 'Saç kesimi',
    durationMinutes: 45,
    price: { amountMinor: 45000, currency: 'TRY' },
    priceDisplay: 'Fixed',
    isBranchPrice: false,
    deposit: { mode: 'Never' },
    isOnlineBookable: true,
    sortOrder: 1,
    staffIds: [staffDefne, staffMert, staffCan],
    version: '4',
  },
  {
    ...serviceBase,
    id: '0193a8f0-0000-7000-8000-0000000000f2',
    categoryId: categoryHair,
    name: 'Keratin',
    description: 'Uzunluğa göre',
    durationMinutes: 90,
    price: { amountMinor: 180000, currency: 'TRY' },
    priceDisplay: 'StartingFrom',
    isBranchPrice: false,
    deposit: { mode: 'Always', amount: { amountMinor: 30000, currency: 'TRY' } },
    isOnlineBookable: false,
    sortOrder: 2,
    staffIds: [staffDefne],
    version: '2',
  },
];

/** Personel ayrıntısı: Defne'nin Merkez saatleri ve hizmetleri (Keratin 75 dk özel). */
export function staffDetail(person: (typeof staffFixture)[number]) {
  const isDefne = person.fullName === 'Defne Kaya';
  return {
    ...person,
    phoneMasked: '0532 *** ** 05',
    phone: isDefne ? '+905324187705' : person.fullName === 'Mert Demir' ? '+905382741905' : null,
    bio: null,
    serviceCommissionPercent: isDefne ? 24 : 20,
    saleCommissionPercent: 10,
    services: isDefne
      ? [
          { serviceId: '0193a8f0-0000-7000-8000-0000000000f1', durationOverrideMinutes: null },
          {
            serviceId: '0193a8f0-0000-7000-8000-0000000000f2',
            durationOverrideMinutes: 75,
            surcharge: { amountMinor: 20000, currency: 'TRY' },
          },
        ]
      : [],
    workingHours: [
      {
        branchId: '0193a8f0-0000-7000-8000-0000000000b1',
        hours: {
          days: [2, 3, 4, 5].map((dayOfWeek) => ({
            dayOfWeek,
            intervals: [
              { start: '10:00', end: '13:00' },
              { start: '13:45', end: '19:00' },
            ],
          })),
          version: '6',
        },
      },
    ],
    googleCalendarStatus: null,
    version: '7',
  };
}

export const templatesFixture = [
  {
    id: '0193a8f0-0000-7000-8000-000000000a01',
    categoryName: 'Saç',
    name: 'Saç kesimi',
    defaultDurationMinutes: 45,
  },
  {
    id: '0193a8f0-0000-7000-8000-000000000a02',
    categoryName: 'Saç',
    name: 'Fön',
    defaultDurationMinutes: 30,
  },
  {
    id: '0193a8f0-0000-7000-8000-000000000a03',
    categoryName: 'Renk',
    name: 'Boya',
    defaultDurationMinutes: 120,
  },
];

export const workingHoursFixture = {
  days: [
    { dayOfWeek: 2, intervals: [{ start: '10:00', end: '20:00' }] },
    { dayOfWeek: 6, intervals: [{ start: '09:00', end: '19:00' }] },
  ],
  // Haftalık saatlerin sürümü şube satırının sürümüdür (T-29).
  version: branchFixture.version,
};

const closedDay = (id: string, date: string, note: string) => ({
  id,
  date,
  kind: 'Closure',
  isClosed: true,
  intervals: [],
  note,
});

export const overridesFixture = [
  {
    id: '0193a8f0-0000-7000-8000-0000000000d1',
    date: '2026-12-31',
    kind: 'ShortDay',
    isClosed: false,
    intervals: [{ start: '10:00', end: '16:00' }],
    note: 'Erken kapanış',
  },
  closedDay('0193a8f0-0000-7000-8000-0000000000d2', '2027-01-01', 'Yılbaşı'),
  closedDay('0193a8f0-0000-7000-8000-0000000000d3', '2027-03-20', 'Ramazan Bayramı'),
  closedDay('0193a8f0-0000-7000-8000-0000000000d4', '2027-03-21', 'Ramazan Bayramı'),
  closedDay('0193a8f0-0000-7000-8000-0000000000d5', '2027-03-22', 'Ramazan Bayramı'),
];

/** Galeri fotoğrafı (sözleşme GalleryPhoto); kimlik ve adres sıra numarasından. */
export function galleryPhotoFixture(index: number) {
  const suffix = String(index).padStart(2, '0');
  return {
    id: `0193a8f0-0000-7000-8000-0000000009${suffix}`,
    url: `https://api.test/api/v1/public/gallery-photos/0193a1b27c4d7e8f9a0b1c2d3e4f59${suffix}.jpg`,
  };
}

const logoFixtureUrl =
  'https://api.test/api/v1/public/brand-logos/0193a1b27c4d7e8f9a0b1c2d3e4f5a60.png';

export const brandFixture = {
  id: '0193a8f0-0000-7000-8000-00000000000a',
  name: 'Kuaför Defne',
  slug: 'kuafor-defne',
  industryCode: 'hair_salon',
  status: 'Onboarding',
  shortDescription: null,
  logoUrl: null,
  phone: '+902163451212',
  email: null,
  instagram: '@kuafordefne',
  website: null,
  legalName: null,
  taxOffice: null,
  taxNumber: null,
  version: '7',
};

export function brandSettingsFixture(depositAvailable: boolean) {
  return {
    requiresApproval: false,
    approvalTimeoutMinutes: 120,
    allowStaffSelection: true,
    allowAnyStaffOption: true,
    cancellationCutoffHours: 24,
    rescheduleCutoffHours: 12,
    noShowAfterMinutes: 15,
    minNoticeMinutes: 60,
    maxAdvanceDays: 60,
    slotIntervalMinutes: 15,
    defaultBranchTransferMinutes: 0,
    depositPolicy: 'RiskyCustomersOnly',
    riskyCustomerNoShowThreshold: 2,
    maskCustomerPhoneFromStaff: true,
    reminderOffsetsMinutes: [1440, 120],
    reviewInviteEnabled: true,
    depositAvailable,
    version: '3',
  };
}

export const bookingPageFixture = {
  slug: 'kuafor-defne',
  url: 'https://omvila.com/kuafor-defne',
  coverColor: 'petrol',
  showReviews: true,
  showPrices: true,
  preAppointmentNote: null,
  version: '1',
};

/** Kapora hesabı (sözleşme örnekleri: tanimli / tanimsiz). */
export function bankAccountFixture(configured: boolean) {
  return configured
    ? {
        configured: true,
        isActive: true,
        accountHolderName: 'Defne Kaya',
        bankName: 'Ziraat Bankası',
        ibanMasked: 'TR29 •••• 6789 01',
        ibanLast4: '8901',
        transferCodePrefix: 'OMV',
        transferWindowMinutes: 120,
        updatedUtc: '2026-11-20T10:15:00Z',
        version: 'W/"5521"',
      }
    : {
        configured: false,
        isActive: false,
        transferCodePrefix: 'OMV',
        transferWindowMinutes: 120,
        version: 'W/"0"',
      };
}

const stepKeys = ['BusinessCreated', 'WorkingHours', 'Services', 'Staff', 'ShareBookingLink'];

export function fakeFetch({
  signedIn = true,
  session = sessionFixture(),
  failing,
  verify = 'SignedIn',
  calls = {},
  doneSteps = ['BusinessCreated'],
  saveError,
  existingServiceNames = [],
  inactiveServiceIds = [],
  serviceUsage,
  brandLogo = false,
  galleryPhotos = 0,
  staffPhoto = false,
  depositAvailable = false,
  branchLimitReached = false,
  withServices = false,
  onlyOwner = false,
  affectedAppointments = 0,
  calendar = {},
  customers = {},
  notifications = {},
  notificationSettings = {},
  queues = {},
  sales = {},
  reviews = {},
  packages = {},
  loyalty = {},
  giftVouchers = {},
  products = {},
  reports = {},
  access = {},
  subscription = {},
}: FakeApiOptions = {}) {
  // Defne'nin fotoğrafı yükleme ve kaldırmayla değişir; liste ve ayrıntı aynı durumu okur.
  let defnePhoto = staffPhoto;
  const inactiveServices = new Set(inactiveServiceIds);
  const withStaffPhoto = (person: (typeof staffFixture)[number]) =>
    person.id === staffDefne && defnePhoto ? { ...person, photoUrl: staffPhotoUrl } : person;
  // Galeri ekleme, sıra ve kaldırmayla değişir; her yanıt yeni sürümle güncel galeriyi döner.
  let gallery = Array.from({ length: galleryPhotos }, (_, index) => galleryPhotoFixture(index));
  const brandWithGallery = () => ({
    ...brandFixture,
    ...(brandLogo ? { logoUrl: logoFixtureUrl } : {}),
    gallery,
    version: '8',
  });

  const accessFake = createAccessFake(access);
  const queuesFake = createQueuesFake(queues);
  const salesFake = createSalesFake(session, sales);
  const packagesFake = createPackagesFake(session, packages);
  const loyaltyFake = createLoyaltyFake(session, loyalty);
  const giftVouchersFake = createGiftVouchersFake(session, giftVouchers);
  const productsFake = createProductsFake(session, products);
  const calendarFake = createCalendarFake(session, calendar);
  const customersFake = createCustomersFake(session, customers);
  const notificationsFake = createNotificationsFake(notifications);
  const notificationSettingsFake = createNotificationSettingsFake(notificationSettings);
  const reviewsFake = createReviewsFake(reviews);
  const reportsFake = createReportsFake(session, reports);
  const subscriptionFake = createSubscriptionFake(session, subscription);
  const json = (status: number, body: unknown) =>
    Promise.resolve(
      new Response(JSON.stringify(body), {
        status,
        headers: { 'Content-Type': 'application/json' },
      }),
    );
  // Seçili şube ve haftalık saatleri tek sürüm paylaşır; ikisinin kaydı da sürümü ilerletir (T-29).
  type Versioned = Record<string, unknown> & { version: string };
  let branchState: Versioned = { ...branchFixture };
  let hoursState: Versioned = { ...workingHoursFixture };
  const branchVersionMatches = (request: Request) =>
    request.headers.get('If-Match') === branchState.version;
  const bumpBranchVersion = () => String(Number(branchState.version) + 1);
  return async (request: Request): Promise<Response> => {
    const path = new URL(request.url).pathname;
    if (failing?.suspended && !/\/(session|auth\/[a-z/]+)$/.test(path)) {
      return json(403, { code: 'brand_suspended' });
    }

    if (request.method !== 'GET') {
      const ifMatch = request.headers.get('If-Match');
      if (ifMatch !== null) {
        (calls[`${request.method} ${path} If-Match`] ??= []).push(ifMatch);
      }

      const key = request.headers.get('Idempotency-Key');
      if (key !== null) {
        (calls[`${path} Idempotency-Key`] ??= []).push(key);
      }

      (calls[path] ??= []).push(
        await request
          .clone()
          .json()
          .catch(() => null),
      );
    }

    const accessResponse = await accessFake(request);
    if (accessResponse) {
      return accessResponse;
    }

    const queuesResponse = await queuesFake(request);
    if (queuesResponse) {
      return queuesResponse;
    }

    const calendarResponse = await calendarFake(request);
    if (calendarResponse) {
      return calendarResponse;
    }

    const loyaltyResponse = await loyaltyFake(request);
    if (loyaltyResponse) {
      return loyaltyResponse;
    }

    const productsResponse = await productsFake(request);
    if (productsResponse) {
      return productsResponse;
    }

    const giftVouchersResponse = await giftVouchersFake(request);
    if (giftVouchersResponse) {
      return giftVouchersResponse;
    }

    const packagesResponse = await packagesFake(request);
    if (packagesResponse) {
      return packagesResponse;
    }

    const salesResponse = await salesFake(request);
    if (salesResponse) {
      return salesResponse;
    }

    const customersResponse = await customersFake(request);
    if (customersResponse) {
      return customersResponse;
    }

    const subscriptionResponse = await subscriptionFake(request);
    if (subscriptionResponse) {
      return subscriptionResponse;
    }

    const reportsResponse = reportsFake(request);
    if (reportsResponse) {
      return reportsResponse;
    }

    const reviewsResponse = await reviewsFake.handle(request);
    if (reviewsResponse) {
      return reviewsResponse;
    }

    const notificationsResponse = await notificationsFake(request);
    if (notificationsResponse) {
      return notificationsResponse;
    }

    const notificationSettingsResponse = await notificationSettingsFake(request);
    if (notificationSettingsResponse) {
      return notificationSettingsResponse;
    }

    if (path === '/api/v1/manage/auth/otp/request') {
      return json(202, {
        otpId: '0193a8f0-0000-7000-8000-0000000000f1',
        expiresInSeconds: 180,
        resendAfterSeconds: 60,
        phoneMasked: '0532 *** ** 05',
      });
    }

    if (path === '/api/v1/manage/auth/otp/verify') {
      switch (verify) {
        case 'SignedIn':
          return json(200, { result: 'SignedIn', accessToken: 'jeton', expiresInSeconds: 900 });
        case 'SignupRequired':
          return json(200, { result: 'SignupRequired', signupToken: 'kayit-jetonu' });
        case 'otp_invalid':
          return json(422, { code: 'otp_invalid', meta: { attemptsLeft: 4 } });
        case 'otp_attempts_exceeded':
          return json(429, { code: 'otp_attempts_exceeded', meta: { retryAfterSeconds: 300 } });
      }
    }

    if (path === '/api/v1/manage/onboarding') {
      const steps = stepKeys.map((key) => ({ key, done: doneSteps.includes(key) }));
      return json(200, {
        steps,
        completedCount: steps.filter((st) => st.done).length,
        totalCount: steps.length,
      });
    }

    if (path === '/api/v1/manage/onboarding/events') {
      return Promise.resolve(new Response(null, { status: 204 }));
    }

    const saveFailure = (): Promise<Response> | null => {
      switch (saveError) {
        case 'concurrency_conflict':
          return json(412, { code: 'concurrency_conflict' });
        case 'slug_unavailable':
          return json(409, { code: 'slug_unavailable' });
        case 'validation_failed:phone':
          return json(400, { code: 'validation_failed', errors: { phone: ['invalid_format'] } });
        case 'phone_already_exists':
          return json(409, { code: 'phone_already_exists' });
        case 'validation_failed:iban':
          return json(400, { code: 'validation_failed', errors: { iban: ['invalid_format'] } });
        default:
          return null;
      }
    };
    const body = async () => (await request.clone().json()) as Record<string, unknown>;

    const services = (withServices ? servicesFixture : []).map((service) => ({
      ...service,
      isActive: !inactiveServices.has(service.id),
    }));
    if (path === '/api/v1/manage/services') {
      if (request.method === 'GET') {
        // Nişantaşı'nda saç kesimi şube fiyatıyla (kabul kriteri 9).
        const atSecond = new URL(request.url).searchParams.get('branchId') === secondBranchId;
        return json(200, {
          items: services.map((service) =>
            atSecond && service.name === 'Saç kesimi'
              ? { ...service, price: { amountMinor: 55000, currency: 'TRY' }, isBranchPrice: true }
              : service,
          ),
        });
      }

      const created = await body();
      // Sunucu gibi: aynı adlı etkin hizmet 400 validation_failed, errors.name = [already_exists].
      if (services.some((service) => service.name === created.name)) {
        return json(400, { code: 'validation_failed', errors: { name: ['already_exists'] } });
      }

      if (
        created.deposit &&
        (created.deposit as { mode: string }).mode === 'Always' &&
        !depositAvailable
      ) {
        return json(409, { code: 'deposit_unavailable_no_iban' });
      }

      return json(201, {
        ...serviceBase,
        ...created,
        id: '0193a8f0-0000-7000-8000-0000000000f9',
        version: '1',
      });
    }

    const serviceMatch = /^\/api\/v1\/manage\/services\/([^/]+)$/.exec(path);
    if (serviceMatch && serviceMatch[1] !== 'from-templates') {
      const service = servicesFixture.find((item) => item.id === serviceMatch[1]);
      if (!service) {
        return json(404, { code: 'not_found' });
      }

      if (request.method === 'GET') {
        return json(200, { ...service, isActive: !inactiveServices.has(service.id) });
      }

      const failure = saveFailure();
      if (failure) {
        return failure;
      }

      const write = await body();
      if (write.isActive === false && !inactiveServices.has(service.id) && serviceUsage) {
        return json(409, { code: 'service_in_use', meta: serviceUsage });
      }

      if (write.isActive === true && existingServiceNames.includes(service.name)) {
        return json(400, { code: 'validation_failed', errors: { name: ['already_exists'] } });
      }

      if (write.isActive === false) {
        inactiveServices.add(service.id);
      } else {
        inactiveServices.delete(service.id);
      }

      return json(200, { ...service, ...write, version: '9' });
    }

    if (/^\/api\/v1\/manage\/services\/[^/]+\/branch-prices\/[^/]+$/.test(path)) {
      return request.method === 'DELETE'
        ? Promise.resolve(new Response(null, { status: 204 }))
        : json(200, await body());
    }

    if (path === '/api/v1/manage/services/from-templates') {
      const { items } = (await body()) as { items: { templateId: string }[] };
      const taken: Record<string, string[]> = {};
      items.forEach((item, index) => {
        const template = templatesFixture.find((t) => t.id === item.templateId);
        if (template && existingServiceNames.includes(template.name)) {
          taken[`items[${String(index)}].templateId`] = ['already_exists'];
        }
      });
      return Object.keys(taken).length > 0
        ? json(400, { code: 'validation_failed', errors: taken })
        : json(201, { items: items.map(() => servicesFixture[0]) });
    }

    if (path === '/api/v1/manage/service-categories') {
      if (request.method === 'GET') {
        return json(200, { items: withServices ? categoriesFixture : [] });
      }

      const { name } = (await body()) as { name: string };
      // Sunucu gibi: aynı ad 400 validation_failed, errors.name = [already_exists].
      return categoriesFixture.some((category) => category.name === name) && withServices
        ? json(400, { code: 'validation_failed', errors: { name: ['already_exists'] } })
        : json(201, {
            id: '0193a8f0-0000-7000-8000-0000000000e9',
            name,
            sortOrder: 3,
            isActive: true,
            serviceCount: 0,
          });
    }

    if (path.startsWith('/api/v1/manage/industries/')) {
      return json(200, { items: templatesFixture });
    }

    if (path === '/api/v1/manage/me/profile') {
      // Profilim (T-160): oturumdaki kullanıcının personel kaydı; staffId yoksa 404, unvan yalnız staff.manage.
      const staffId = session.membership.staffId;
      if (!staffId) {
        return json(404, { code: 'not_found' });
      }

      const profile = {
        staffId,
        fullName: session.user.fullName,
        title: 'Kurucu · kuaför',
        photoUrl: null,
        phone: '+905321234505',
        canEditTitle: session.permissions.includes('staff.manage'),
        version: '7',
      };
      if (request.method === 'GET') {
        return json(200, profile);
      }

      if (saveError === 'validation_failed:fullName') {
        return json(400, { code: 'validation_failed', errors: { fullName: ['invalid_format'] } });
      }

      return saveFailure() ?? json(200, { ...profile, ...(await body()), version: '8' });
    }

    const team = (onlyOwner ? staffFixture.slice(0, 1) : staffFixture).map(withStaffPhoto);
    if (path === '/api/v1/manage/staff') {
      if (request.method === 'GET') {
        return json(200, { items: team });
      }

      const created = await body();
      return json(201, {
        ...staffDetail(staffMember(staffDefne, 'Defne Kaya', 'Owner')),
        ...created,
        id: '0193a8f0-0000-7000-8000-0000000000c9',
        role: created.role,
        membershipStatus: created.phone ? 'Invited' : null,
      });
    }

    const staffMatch = /^\/api\/v1\/manage\/staff\/([^/]+)(\/.*)?$/.exec(path);
    if (staffMatch) {
      const found = staffFixture.find((item) => item.id === staffMatch[1]);
      const person = found ? withStaffPhoto(found) : undefined;
      if (!person) {
        return json(404, { code: 'not_found' });
      }

      const rest = staffMatch[2] ?? '';
      if (rest === '' && request.method === 'GET') {
        return json(200, staffDetail(person));
      }

      if (rest === '' && request.method === 'PATCH') {
        const patch = await body();
        return (
          saveFailure() ??
          json(200, {
            ...staffDetail(person),
            ...patch,
            ...(patch.phone ? { membershipStatus: 'Invited' } : {}),
            version: '8',
          })
        );
      }

      if (rest === '/photo') {
        // Sunucu gibi: küçük resim 400 validation_failed, errors.photo = [too_small] (T-160).
        if (saveError === 'validation_failed:photo') {
          return json(400, { code: 'validation_failed', errors: { photo: ['too_small'] } });
        }

        const failure = saveFailure();
        if (failure) return failure;
        const removing = request.method === 'DELETE';
        if (person.id === staffDefne) defnePhoto = !removing;
        return json(200, {
          ...staffDetail(person),
          photoUrl: removing ? null : staffPhotoUrl,
          version: '8',
        });
      }

      if (rest === '/services' || rest.endsWith('/working-hours')) {
        return (
          saveFailure() ?? json(200, { ...staffDetail(person), ...(await body()), version: '8' })
        );
      }

      if (rest === '/time-off') {
        const created = await body();
        return json(201, {
          timeOff: { id: '0193a8f0-0000-7000-8000-0000000000aa', staffId: person.id, ...created },
          affectedAppointments: Array.from({ length: affectedAppointments }, (_, i) => ({
            appointmentId: `0193a8f0-0000-7000-8000-00000000af0${String(i)}`,
            staffId: person.id,
            startUtc: `2026-12-0${String(2 + (i % 2))}T08:00:00Z`,
            endUtc: `2026-12-0${String(2 + (i % 2))}T09:00:00Z`,
          })),
        });
      }
    }

    const branchBase = `/api/v1/manage/branches/${branchId}`;
    if (path === '/api/v1/manage/branches' && request.method === 'POST') {
      if (branchLimitReached) {
        return json(403, { code: 'forbidden', meta: { planLimit: 1 } });
      }

      const created = await body();
      return json(201, {
        ...branchFixture,
        ...created,
        id: '0193a8f0-0000-7000-8000-0000000000b2',
        version: '1',
      });
    }

    if (path === branchBase) {
      if (request.method === 'GET') {
        return json(200, branchState);
      }

      const failure = saveFailure();
      if (failure) {
        return failure;
      }

      if (!branchVersionMatches(request)) {
        return json(412, { code: 'concurrency_conflict' });
      }

      branchState = { ...branchState, ...(await body()), version: bumpBranchVersion() };
      hoursState = { ...hoursState, version: branchState.version };
      return json(200, branchState);
    }

    // İkinci şube (Nişantaşı) yalnız pazartesi açık (salon-paneli/PersonelEkle "Pazartesi").
    if (
      path === `/api/v1/manage/branches/${secondBranchId}/working-hours` &&
      request.method === 'GET'
    ) {
      return json(200, {
        days: [{ dayOfWeek: 1, intervals: [{ start: '10:00', end: '19:00' }] }],
        version: '3',
      });
    }

    if (path === `${branchBase}/working-hours`) {
      if (request.method === 'GET') {
        return json(200, hoursState);
      }

      const failure = saveFailure();
      if (failure) {
        return failure;
      }

      if (!branchVersionMatches(request)) {
        return json(412, { code: 'concurrency_conflict' });
      }

      branchState = { ...branchState, version: bumpBranchVersion() };
      hoursState = { ...(await body()), version: branchState.version };
      return json(200, hoursState);
    }

    if (path === `${branchBase}/overrides`) {
      if (request.method === 'GET') {
        return json(200, { items: overridesFixture });
      }

      const created = await body();
      return json(201, {
        ...closedDay('0193a8f0-0000-7000-8000-0000000000d9', String(created.fromDate), ''),
        ...created,
      });
    }

    if (path.startsWith(`${branchBase}/overrides/`) && request.method === 'DELETE') {
      return Promise.resolve(new Response(null, { status: 204 }));
    }

    if (path === '/api/v1/manage/brand/gallery') {
      // Sunucu gibi: galeri doluyken 400 validation_failed, errors.photo = [limit_reached] (T-165).
      if (saveError === 'validation_failed:gallery') {
        return json(400, { code: 'validation_failed', errors: { photo: ['limit_reached'] } });
      }

      const failure = saveFailure();
      if (failure) return failure;
      gallery = [...gallery, galleryPhotoFixture(gallery.length)];
      return json(200, brandWithGallery());
    }

    if (path === '/api/v1/manage/brand/gallery/order') {
      const failure = saveFailure();
      if (failure) return failure;
      const { photoIds } = (await body()) as { photoIds: string[] };
      gallery = photoIds.map((id) => gallery.find((photo) => photo.id === id) ?? { id, url: '' });
      return json(200, brandWithGallery());
    }

    if (path.startsWith('/api/v1/manage/brand/gallery/') && request.method === 'DELETE') {
      const failure = saveFailure();
      if (failure) return failure;
      const photoId = path.slice('/api/v1/manage/brand/gallery/'.length);
      gallery = gallery.filter((photo) => photo.id !== photoId);
      return json(200, brandWithGallery());
    }

    if (path === '/api/v1/manage/brand/logo' && request.method === 'DELETE') {
      return saveFailure() ?? json(200, { ...brandFixture, logoUrl: null, version: '8' });
    }

    if (path === '/api/v1/manage/brand/logo') {
      // Sunucu gibi: küçük resim 400 validation_failed, errors.logo = [too_small] (T-159).
      if (saveError === 'validation_failed:logo') {
        return json(400, { code: 'validation_failed', errors: { logo: ['too_small'] } });
      }

      return (
        saveFailure() ??
        json(200, {
          ...brandFixture,
          logoUrl: logoFixtureUrl,
          version: '8',
        })
      );
    }

    if (path === '/api/v1/manage/brand') {
      if (request.method === 'GET') {
        const stored = brandLogo ? { ...brandFixture, logoUrl: logoFixtureUrl } : brandFixture;
        return json(200, gallery.length > 0 ? { ...stored, gallery } : stored);
      }

      return saveFailure() ?? json(200, { ...brandFixture, ...(await body()), version: '8' });
    }

    if (path === '/api/v1/manage/brand/settings') {
      const settings = brandSettingsFixture(depositAvailable);
      if (request.method === 'GET') {
        return json(200, settings);
      }

      return saveFailure() ?? json(200, { ...settings, ...(await body()), version: '4' });
    }

    if (path === '/api/v1/manage/brand/bank-account') {
      if (!session.permissions.includes('settings.payment')) {
        return json(403, { code: 'forbidden' });
      }

      const account = bankAccountFixture(depositAvailable);
      if (request.method === 'GET') {
        return json(200, account);
      }

      const saved = await body();
      if (!account.configured && saved.iban === undefined) {
        return json(400, { code: 'validation_failed', errors: { iban: ['required'] } });
      }

      const iban = typeof saved.iban === 'string' ? saved.iban : '';
      return (
        saveFailure() ??
        json(200, {
          ...bankAccountFixture(true),
          ...saved,
          iban: undefined,
          ...(iban === ''
            ? {}
            : {
                ibanMasked: `${iban.slice(0, 4)} •••• ${iban.slice(-6, -2)} ${iban.slice(-2)}`,
                ibanLast4: iban.slice(-4),
              }),
          version: 'W/"5540"',
        })
      );
    }

    if (path === '/api/v1/manage/brand/booking-page') {
      if (request.method === 'GET') {
        return json(200, bookingPageFixture);
      }

      const saved = await body();
      return (
        saveFailure() ??
        json(200, {
          ...bookingPageFixture,
          ...saved,
          url: `https://omvila.com/${String(saved.slug)}`,
          version: '2',
        })
      );
    }

    if (path === '/api/v1/manage/auth/signup') {
      return json(201, { result: 'SignedIn', accessToken: 'jeton', expiresInSeconds: 900 });
    }

    if (path === '/api/v1/manage/auth/logout') {
      // Sunucu yenileme çerezini siler: sonraki yenileme 401.
      signedIn = false;
      return new Response(null, { status: 204 });
    }

    if (path === '/api/v1/manage/auth/refresh') {
      return signedIn
        ? json(200, { accessToken: 'jeton', expiresInSeconds: 900 })
        : json(401, { code: 'unauthorized' });
    }

    if (path === '/api/v1/manage/session') {
      return request.headers.get('Authorization') === 'Bearer jeton'
        ? json(200, session)
        : json(401, { code: 'unauthorized' });
    }

    return json(404, { code: 'not_found' });
  };
}
