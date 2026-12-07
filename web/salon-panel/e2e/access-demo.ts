import type { Page } from '@playwright/test';
import { ownerPermissions } from './calendar-demo';
import { sessionAs } from './support';

// Roller ve yetkiler (salon-paneli/AyarlarRoller) ve Personel'deki Google Takvim kartı (salon-paneli/Personel) için
// tasarımdaki veriler. Prism örneğinde kullanıcı listesi iki, matris üç satır ve personel tek kişi olduğu için yanıtı
// test verir. Kurgusal kişiler.
const corsJson = (body: unknown, status = 200) => ({
  status,
  contentType: 'application/json',
  headers: {
    'Access-Control-Allow-Origin': 'http://localhost:5180',
    'Access-Control-Allow-Credentials': 'true',
  },
  body: JSON.stringify(body),
});

export const kadikoy = '0193a8f0-0000-7000-8000-0000000000b1';
const nisantasi = '0193a8f0-0000-7000-8000-0000000000b2';
/** Prism'in personel ayrıntısı örneğinin kimliği: oturumdaki kullanıcının kendi personel kaydı. */
export const ownStaffId = '497f6eca-6276-4993-bfeb-53cbbbba6f08';

export const demoUsers = [
  ['0193a8f0-0000-7000-8000-000000000001', 'Defne Kaya', 'Owner', 'Active', ownStaffId],
  [
    '0193a8f0-0000-7000-8000-000000000003',
    'Can Yücel',
    'BranchManager',
    'Active',
    '0193a8f0-0000-7000-8000-0000000000c3',
  ],
  [
    '0193a8f0-0000-7000-8000-000000000002',
    'Mert Demir',
    'Staff',
    'Active',
    '0193a8f0-0000-7000-8000-0000000000c2',
  ],
  [
    '0193a8f0-0000-7000-8000-000000000004',
    'Deniz Kara',
    'Staff',
    'Invited',
    '0193a8f0-0000-7000-8000-0000000000c5',
  ],
].map(([userId, fullName, role, status, staffId], index) => ({
  userId,
  fullName,
  phoneMasked: `0532 *** ** ${String(10 + index)}`,
  role,
  branchIds: role === 'Owner' ? [] : [kadikoy],
  status,
  staffId,
  isCurrentUser: index === 0,
  version: `W/"${String(100 + index)}"`,
}));

const matrix = {
  rows: [
    ['CalendarAndAppointments', 'Branch', 'Own'],
    ['CustomerPhone', 'All', 'None'],
    ['CustomerCardAndNotes', 'All', 'All'],
    ['CashAndPayments', 'Branch', 'None'],
    ['ReportsAndCommission', 'Branch', 'Own'],
    ['ServicesAndPrices', 'Branch', 'None'],
    ['Settings', 'None', 'None'],
  ].map(([group, branchManager, staff]) => ({
    group,
    permissions: [],
    owner: 'All',
    branchManager,
    staff,
  })),
};

const staff = [
  [ownStaffId, 'Defne Kaya', 'Kurucu · kuaför', 'Owner', '#0F6E5C', true],
  ['0193a8f0-0000-7000-8000-0000000000c2', 'Mert Demir', 'Berber', 'Staff', '#C2410C', true],
  [
    '0193a8f0-0000-7000-8000-0000000000c4',
    'Zeynep Aksoy',
    'Renk ve bakım',
    'Staff',
    '#7C3AED',
    true,
  ],
  [
    '0193a8f0-0000-7000-8000-0000000000c3',
    'Can Yücel',
    'Kuaför',
    'BranchManager',
    '#1D4ED8',
    false,
  ],
].map(([id, fullName, title, role, calendarColor, isBookableOnline]) => ({
  id,
  fullName,
  displayName: fullName,
  title,
  photoUrl: null,
  calendarColor,
  isBookableOnline,
  isActive: true,
  branchIds: [kadikoy],
  role,
  membershipStatus: 'Active',
}));

async function fulfill(page: Page, pattern: RegExp, body: () => unknown) {
  await page.route(pattern, (route) =>
    route.request().method() === 'GET' ? route.fulfill(corsJson(body())) : route.fallback(),
  );
}

/** Tam yetkili sahip oturumunun özeti: settings.roles ile; şube Kadıköy, kendi personel kaydı Prism örneğindeki kişi. */
export const ownerSessionPatch = {
  permissions: [...ownerPermissions, 'settings.roles'],
  membership: { role: 'Owner', branchIds: [], staffId: ownStaffId },
  branches: [{ id: kadikoy, name: 'Kadıköy' }],
};

/** Sahip oturumu (ownerSessionPatch). */
export async function ownerSession(page: Page) {
  await sessionAs(page, ownerSessionPatch);
}

/** AyarlarRoller: dört kullanıcı ve yedi satırlık matris. */
export async function rolesDemo(page: Page) {
  await ownerSession(page);
  await fulfill(page, /\/api\/v1\/manage\/users$/, () => ({ items: demoUsers }));
  await fulfill(page, /\/api\/v1\/manage\/roles$/, () => matrix);
  // "Personele ek yetkiler" (B5, AyarlarRoller): iptal kapalı, kapora açık (tasarımdaki gibi).
  await fulfill(page, /\/api\/v1\/manage\/brand\/staff-permissions$/, () => ({
    staffCanCancelOwnAppointments: false,
    staffCanMarkDeposit: true,
    version: 'W/"4410"',
  }));
}

const interval = (start: string, end: string) => ({ start, end });
/** Tasarımdaki çalışma saatleri (salon-paneli/Personel): Pazartesi ve Pazar kapalı, Sal–Cuma öğle arası. */
const designHours = {
  days: [
    ...[2, 3, 4].map((dayOfWeek) => ({
      dayOfWeek,
      intervals: [interval('10:00', '13:00'), interval('13:45', '19:00')],
    })),
    { dayOfWeek: 5, intervals: [interval('10:00', '14:00'), interval('14:45', '20:00')] },
    { dayOfWeek: 6, intervals: [interval('09:00', '18:00')] },
  ],
};

/**
 * Personel ayrıntısı: Prism örneğinin ad alanları ("string") ve şubesi listeyle eşleşmediği için kişi listedeki
 * kayıttan, saatler tasarımdan; prim oranları ve Google Takvim durumu Prism örneğinden. `services` verilirse kişinin
 * verdiği hizmetler onlardır (Prism örneğindeki hizmet kimliği kataloğa uymaz).
 */
async function staffDetail(page: Page, services?: readonly unknown[]) {
  await page.route(/\/api\/v1\/manage\/staff\/[^/?]+$/, async (route) => {
    if (route.request().method() !== 'GET') {
      await route.fallback();
      return;
    }

    const id = /staff\/([^/?]+)$/.exec(route.request().url())?.[1];
    const summary = staff.find((s) => s.id === id);
    if (!summary) {
      await route.fallback();
      return;
    }

    const response = await route.fetch();
    const detail = (await response.json()) as Record<string, unknown>;
    await route.fulfill(
      corsJson({
        ...detail,
        ...summary,
        phoneMasked: null,
        bio: null,
        workingHours: [{ branchId: kadikoy, hours: designHours }],
        ...(services ? { services } : {}),
      }),
    );
  });
}

/** Personel: dört kişi; seçili kişi (Defne Kaya) oturumdaki kullanıcı, Google Takvim bağlı (Prism örneği). */
export async function staffDemo(page: Page, services?: readonly unknown[]) {
  await ownerSession(page);
  await fulfill(page, /\/api\/v1\/manage\/staff(\?.*)?$/, () => ({ items: staff }));
  await staffDetail(page, services);
}

/** PersonelBos: yalnız işletme sahibi (Defne Kaya, oturumdaki kullanıcı). */
export async function ownerOnlyStaffDemo(page: Page) {
  await ownerSession(page);
  await fulfill(page, /\/api\/v1\/manage\/staff(\?.*)?$/, () => ({ items: staff.slice(0, 1) }));
}

/** PersonelEkle: sahip oturumunda iki şube (tasarımdaki "Çalıştığı şubeler": Kadıköy, Nişantaşı). */
export async function twoBranchSession(page: Page) {
  await sessionAs(page, {
    ...ownerSessionPatch,
    branches: [...ownerSessionPatch.branches, { id: nisantasi, name: 'Nişantaşı' }],
  });
}

/**
 * IzinEkle (tasarımdaki "Bu tarihlerde … 5 randevusu var", "İzin her iki şubede de geçerlidir."): iki şubeli sahip
 * oturumu; seçilen tarihlerde kişinin takviminde beş randevu (Prism örneğindeki blok çoğaltılır) ve izin kaydı aynı beş
 * randevuyu etkiler. Uyarı kaydetmeden önce görünür.
 */
export async function timeOffDemo(page: Page) {
  await staffDemo(page);
  await twoBranchSession(page);
  const five = (sample: Record<string, unknown> | undefined, staffId: string | null) =>
    Array.from({ length: 5 }, (_, i) => ({
      ...sample,
      appointmentId: `0193a1b2-7c4d-7e00-9a11-3f5e2a6b8d0${String(i)}`,
      itemId: `0193a1b2-7c4d-7e00-9a11-3f5e2a6b8e0${String(i)}`,
      staffId,
      status: 'Confirmed',
      startUtc: `2026-12-0${String(2 + (i % 3))}T${String(7 + i).padStart(2, '0')}:00:00Z`,
      endUtc: `2026-12-0${String(2 + (i % 3))}T${String(8 + i).padStart(2, '0')}:00:00Z`,
    }));
  await page.route(/\/api\/v1\/manage\/calendar\?/, async (route) => {
    const staffId = new URL(route.request().url()).searchParams.get('staffIds');
    const response = await route.fetch();
    const view = (await response.json()) as { appointments: Record<string, unknown>[] };
    await route.fulfill(corsJson({ ...view, appointments: five(view.appointments[0], staffId) }));
  });
  await page.route(/\/api\/v1\/manage\/staff\/[^/]+\/time-off$/, async (route) => {
    if (route.request().method() !== 'POST') {
      await route.fallback();
      return;
    }

    const response = await route.fetch();
    const created = (await response.json()) as {
      timeOff: unknown;
      affectedAppointments: Record<string, unknown>[];
    };
    const staffId = /staff\/([^/]+)\/time-off/.exec(route.request().url())?.[1] ?? null;
    await route.fulfill(
      corsJson(
        { ...created, affectedAppointments: five(created.affectedAppointments[0], staffId) },
        201,
      ),
    );
  });
}
