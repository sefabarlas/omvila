import type { components } from '@omvila/api-client-ts';
import { addDays, localDateTimeToUtc } from '@omvila/ui-web/time';
import type { ManageSession } from '@/app/api';
import { productPriceMinor } from './fake-products';
import { customersFixture } from './fake-customers';

// Sahte takvim ve randevu uçları (manageGetCalendar, manageGetAppointment, durum eylemleri, sürükle-bırak, "Yalnızca
// bu gün için aç"). Şekiller sözleşmeyle aynı; veriler salon-paneli/Main'den, kurgusal kişiler. Bugün Çarşamba 25 Kasım
// 2026, saat 12:00 (İstanbul); Pazar şube kapalı.
type CalendarView = components['schemas']['CalendarView'];
type CalendarAppointment = components['schemas']['CalendarAppointment'];
type AppointmentDetail = components['schemas']['AppointmentDetail'];
type AppointmentStatus = components['schemas']['AppointmentStatus'];
type AppointmentCreate = components['schemas']['ManageAppointmentCreate'];
type SlotSearchRequest = components['schemas']['SlotSearchRequest'];
type HistoryKind = components['schemas']['AppointmentHistoryEntry']['kind'];
type PaymentView = components['schemas']['PaymentView'];
type CompleteRequest = components['schemas']['ManageCompleteRequest'];

const tz = 'Europe/Istanbul';
export const calendarDate = '2026-11-25';
export const closedSunday = '2026-11-29';
export const staffIds = {
  defne: '0193a8f0-0000-7000-8000-0000000000c1',
  mert: '0193a8f0-0000-7000-8000-0000000000c2',
  can: '0193a8f0-0000-7000-8000-0000000000c3',
  zeynep: '0193a8f0-0000-7000-8000-0000000000c4',
} as const;

const staff = [
  { staffId: staffIds.defne, fullName: 'Defne Kaya', calendarColor: '#14857A' },
  { staffId: staffIds.mert, fullName: 'Mert Demir', calendarColor: '#C2410C' },
  { staffId: staffIds.zeynep, fullName: 'Zeynep Aksoy', calendarColor: '#7C3AED' },
  { staffId: staffIds.can, fullName: 'Can Yücel', calendarColor: '#2563EB' },
];

interface Row {
  id: string;
  staffId: string;
  date?: string;
  start: string;
  end: string;
  customer: string;
  service: string;
  status: AppointmentStatus;
  channel?: AppointmentDetail['channel'];
  seriesId?: string;
  gap?: [string, string];
  holdExpires?: string;
  deposit?: DepositState;
}

type DepositStatus = components['schemas']['DepositStatus'];

/** Kaporanın sahte hâli; saatler randevu gününde İstanbul yerel saatidir. */
interface DepositState {
  status: DepositStatus;
  amountMinor: number;
  code: string;
  reported?: string;
  reminded?: string;
  received?: string;
  refunded?: string;
  refundedMinor?: number;
  refundNote?: string;
  waived?: string;
}

const series = '0193a8f0-0000-7000-8000-00000000a5e1';
export const appointmentIds = {
  ayse: '0193a8f0-0000-7000-8000-00000000a001',
  selin: '0193a8f0-0000-7000-8000-00000000a002',
  derya: '0193a8f0-0000-7000-8000-00000000a003',
  ece: '0193a8f0-0000-7000-8000-00000000a004',
  pinar: '0193a8f0-0000-7000-8000-00000000a005',
  okan: '0193a8f0-0000-7000-8000-00000000a006',
  asli: '0193a8f0-0000-7000-8000-00000000a007',
  deryaNext: '0193a8f0-0000-7000-8000-00000000a008',
} as const;

/** Kaporalı randevular (CalendarFakeOptions.deposits): beş DepositStatus birer kez. */
export const depositAppointmentIds = {
  gizem: '0193a8f0-0000-7000-8000-00000000a101',
  buse: '0193a8f0-0000-7000-8000-00000000a102',
  nur: '0193a8f0-0000-7000-8000-00000000a103',
  kerem: '0193a8f0-0000-7000-8000-00000000a104',
  hande: '0193a8f0-0000-7000-8000-00000000a105',
} as const;

// Saat 12:00'de: Gizem'in havale süresi 13:20'de (1 sa 20 dk), Buse 11:52'de "Havaleyi yaptım" dedi (GenelBakis,
// KaporaOnay); Nur'un kaporası alındı, Kerem'inki kısmen iade edildi, Hande kaporasız onaylandı.
const depositRows: Row[] = [
  {
    id: depositAppointmentIds.gizem,
    staffId: staffIds.mert,
    start: '14:30',
    end: '15:00',
    customer: 'Gizem Arslan',
    service: 'Fön',
    status: 'PendingApproval',
    holdExpires: '13:20',
    deposit: { status: 'Awaiting', amountMinor: 15000, code: 'OMV-7K2X' },
  },
  {
    id: depositAppointmentIds.buse,
    staffId: staffIds.defne,
    start: '15:30',
    end: '16:30',
    customer: 'Buse Kaya',
    service: 'Keratin',
    status: 'PendingApproval',
    holdExpires: '13:50',
    deposit: {
      status: 'CustomerReported',
      amountMinor: 30000,
      code: 'OMV-3H8P',
      reported: '11:52',
    },
  },
  {
    id: depositAppointmentIds.nur,
    staffId: staffIds.defne,
    start: '17:00',
    end: '17:45',
    customer: 'Nur Ateş',
    service: 'Fön',
    status: 'Confirmed',
    deposit: {
      status: 'Received',
      amountMinor: 15000,
      code: 'OMV-9MQ4',
      reported: '09:40',
      received: '10:05',
    },
  },
  {
    id: depositAppointmentIds.kerem,
    staffId: staffIds.mert,
    start: '16:00',
    end: '16:45',
    customer: 'Kerem Aydın',
    service: 'Saç kesimi',
    status: 'Confirmed',
    deposit: {
      status: 'Refunded',
      amountMinor: 15000,
      code: 'OMV-5TWB',
      received: '09:15',
      refunded: '11:20',
      refundedMinor: 10000,
    },
  },
  {
    id: depositAppointmentIds.hande,
    staffId: staffIds.can,
    start: '16:30',
    end: '17:15',
    customer: 'Hande Er',
    service: 'Saç kesimi',
    status: 'Confirmed',
    deposit: { status: 'Waived', amountMinor: 15000, code: 'OMV-2RNC', waived: '10:40' },
  },
];

const rows: Row[] = [
  {
    id: appointmentIds.ayse,
    staffId: staffIds.defne,
    start: '09:30',
    end: '10:15',
    customer: 'Ayşe Yılmaz',
    service: 'Saç kesimi',
    status: 'Completed',
  },
  // Aşamalı Boya (45 + 40 bekleme + 35), kabul kriteri 3.
  {
    id: appointmentIds.selin,
    staffId: staffIds.defne,
    start: '10:30',
    end: '12:30',
    customer: 'Selin Öztürk',
    service: 'Boya',
    status: 'CheckedIn',
    gap: ['11:15', '11:55'],
  },
  {
    id: appointmentIds.derya,
    staffId: staffIds.defne,
    start: '13:00',
    end: '13:45',
    customer: 'Derya Şahin',
    service: 'Saç kesimi',
    status: 'Confirmed',
    channel: 'Phone',
    seriesId: series,
  },
  {
    id: appointmentIds.deryaNext,
    staffId: staffIds.defne,
    date: '2026-12-23',
    start: '13:00',
    end: '13:45',
    customer: 'Derya Şahin',
    service: 'Saç kesimi',
    status: 'Confirmed',
    channel: 'Phone',
    seriesId: series,
  },
  {
    id: appointmentIds.ece,
    staffId: staffIds.zeynep,
    start: '10:30',
    end: '11:00',
    customer: 'Ece Koç',
    service: 'Kaş ve kirpik',
    status: 'NoShow',
  },
  {
    id: appointmentIds.pinar,
    staffId: staffIds.zeynep,
    start: '16:00',
    end: '17:00',
    customer: 'Pınar Yalçın',
    service: 'Cilt bakımı',
    status: 'PendingApproval',
    holdExpires: '13:35',
  },
  {
    id: appointmentIds.okan,
    staffId: staffIds.mert,
    start: '11:00',
    end: '11:30',
    customer: 'Okan Er',
    service: 'Saç kesimi',
    status: 'CheckedIn',
  },
  {
    id: appointmentIds.asli,
    staffId: staffIds.can,
    start: '14:00',
    end: '15:30',
    customer: 'Aslı Kurt',
    service: 'Balyaj',
    status: 'Confirmed',
  },
];

interface Stored {
  row: Row;
  date: string;
  staffId: string;
  startUtc: string;
  endUtc: string;
  status: AppointmentStatus;
  version: number;
  deposit?: DepositState | undefined;
  /** "Tamamla ve ödeme al" ile yazılan tahsilatlar. */
  payments?: PaymentView[];
}

export interface CalendarFakeOptions {
  /** Kaporalı randevular eklenir (Awaiting, CustomerReported, Received, Refunded, Waived). */
  deposits?: boolean;
  /** "Kapora geldi" ve iade yanıtı: kayıt çakışması (412) veya süresi dolmuş tutma (409 hold_expired). */
  depositError?: 'concurrency_conflict' | 'hold_expired';
  /** Müşteriye ulaşmayan son mesaj (T-177); kapora isteğinde otomatik iptal kapalıdır. */
  undeliveredEvent?: string;
  /** "Hatırlat" yanıtı: kontör yok (409 insufficient_credits). */
  remindError?: 'insufficient_credits';
  /** Sürükle-bırak yanıtı: dolu saat, kayıt çakışması veya çalışma saati dışı (onaylanınca geçer). */
  rescheduleError?: 'slot_taken' | 'concurrency_conflict' | 'outside_working_hours';
  /** Durum eylemlerinde (Geldi, geri al, iptal) 412. */
  actionConflict?: boolean;
  /** Yeni randevu: dolu saat (meta.alternatives ile). Salt okunur abonelikte 403 kendiliğinden döner. */
  createError?: 'slot_taken';
  /** Tekrarlayan randevuda atlanan tarihler. */
  skippedOccurrences?: string[];
  /** Onay ve red yanıtı: kayıt çakışması (412) veya süresi dolmuş tutma (409 hold_expired). */
  approvalError?: 'concurrency_conflict' | 'hold_expired';
  /** Bugün randevusuz şube (GenelBakisBos): takvim ve onay kuyruğu boş. */
  empty?: boolean;
  /** Onay kuyruğu 500 döner (hata hâli). */
  queueFails?: boolean;
  /** "Tamamla ve ödeme al" yanıtı: sunucu toplam uyuşmazlığı (meta.expectedAmountMinor) veya kayıt çakışması. */
  completeError?: 'payment_total_mismatch' | 'concurrency_conflict' | 'gift_voucher_unavailable';
}

/** Onay kuyruğunun "şimdi"si: test saatiyle aynı (25 Kasım 12:00 İstanbul). */
export const queueGeneratedUtc = '2026-11-25T09:00:00Z';

/** Yeni randevu boş saatleri (salon-paneli/YeniRandevu): dolu saatler üstü çizili. */
export const fakeSlotTimes = ['10:30', '11:15', '13:45', '14:30', '16:45', '17:30'];
export const fakeTakenTimes = ['09:00', '09:45', '15:15'];
const serviceMinutes: Record<string, { minutes: number; price: number; name: string }> = {
  '0193a8f0-0000-7000-8000-0000000000f1': { minutes: 45, price: 45000, name: 'Saç kesimi' },
  '0193a8f0-0000-7000-8000-0000000000f2': { minutes: 90, price: 180000, name: 'Keratin' },
};
const serviceOf = (id: string) =>
  serviceMinutes[id] ?? { minutes: 30, price: 30000, name: 'Hizmet' };
export const createdAppointmentId = '0193a8f0-0000-7000-8000-00000000a0ff';

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

const shift = (iso: string, ms: number) => new Date(Date.parse(iso) + ms).toISOString();

/** Takvim uçlarını karşılar; ilgisiz istekte null döner (fakeFetch devam eder). */
export function createCalendarFake(session: ManageSession, options: CalendarFakeOptions = {}) {
  const store: Stored[] = [...rows, ...(options.deposits ? depositRows : [])]
    .filter(() => !options.empty)
    .map((row) => {
      const date = row.date ?? calendarDate;
      return {
        row,
        date,
        staffId: row.staffId,
        startUtc: localDateTimeToUtc(date, row.start, tz),
        endUtc: localDateTimeToUtc(date, row.end, tz),
        status: row.status,
        version: 1,
        deposit: row.deposit ? { ...row.deposit } : undefined,
      };
    });
  /** Test saatinin yerel karşılığı ("şimdi" 12:00 İstanbul); eylem anları buna yazılır. */
  const nowLocal = '12:00';
  const awaited = (s: Stored) =>
    s.status === 'PendingApproval' &&
    (s.deposit?.status === 'Awaiting' || s.deposit?.status === 'CustomerReported');
  const money = (amountMinor: number) => ({ amountMinor, currency: 'TRY' as const });
  const localUtc = (s: Stored, time: string | undefined) =>
    time ? localDateTimeToUtc(s.date, time, tz) : null;

  const depositView = (s: Stored): NonNullable<AppointmentDetail['deposit']> | null => {
    const d = s.deposit;
    if (!d) {
      return null;
    }

    return {
      required: money(d.amountMinor),
      status: d.status,
      transferCode: d.code,
      customerReportedUtc: localUtc(s, d.reported),
      receivedUtc: localUtc(s, d.received),
      remindedUtc: localUtc(s, d.reminded),
      refundedUtc: localUtc(s, d.refunded),
      ...(d.refundedMinor !== undefined ? { refundedAmount: money(d.refundedMinor) } : {}),
    };
  };

  /** Geçmiş: oluşturma ve kapora olayları zaman sırasıyla. */
  const history = (s: Stored): AppointmentDetail['history'] => {
    const d = s.deposit;
    const entries: [string | undefined, HistoryKind, string | null][] = [
      [
        s.row.status === 'PendingApproval' || d ? '11:35' : undefined,
        'Created',
        'Online talep oluşturuldu, kodla doğrulandı',
      ],
      // Onay bildirimi işletmeye yazıldı (RandevuPanel "İşletmeye bildirim gönderildi").
      [s.row.status === 'PendingApproval' || d ? '11:35' : undefined, 'NotificationSent', null],
      [d?.reported, 'DepositReported', null],
      [d?.reminded, 'DepositReminded', null],
      [d?.received, 'DepositReceived', null],
      [d?.waived, 'DepositWaived', null],
      [d?.refunded, 'DepositRefunded', d?.refundNote ?? null],
    ];
    return entries
      .filter((entry): entry is [string, HistoryKind, string | null] => entry[0] !== undefined)
      .sort((a, b) => a[0].localeCompare(b[0]))
      .map(([time, kind, detail]) => ({
        occurredUtc: localDateTimeToUtc(s.date, time, tz),
        kind,
        detail,
      }));
  };
  const opened = new Map<string, { start: string; end: string }[]>();

  /** Randevunun tahsilatları: alınan kapora havalesi ve tamamlamada yazılanlar (eskiden yeniye). */
  const payments = (s: Stored): PaymentView[] => {
    const d = s.deposit;
    const deposit: PaymentView[] =
      d?.received !== undefined
        ? [
            {
              id: `${s.row.id.slice(0, -4)}d${s.row.id.slice(-3)}`,
              branchId: session.branches[0]?.id ?? '',
              method: 'Transfer',
              amount: money(d.amountMinor),
              isDeposit: true,
              status: d.refundedMinor ? 'PartiallyRefunded' : 'Recorded',
              ...(d.refundedMinor ? { refundedAmount: money(d.refundedMinor) } : {}),
              paidUtc: localDateTimeToUtc(s.date, d.received, tz),
              purpose: 'Appointment',
              appointmentId: s.row.id,
              recordedAfterDayClose: false,
            },
          ]
        : [];
    return [...deposit, ...(s.payments ?? [])];
  };

  const toItem = (s: Stored): CalendarAppointment => {
    const offset = Date.parse(s.startUtc) - Date.parse(localDateTimeToUtc(s.date, s.row.start, tz));
    const at = (time: string) => shift(localDateTimeToUtc(s.date, time, tz), offset);
    return {
      appointmentId: s.row.id,
      itemId: `${s.row.id.slice(0, -4)}b${s.row.id.slice(-3)}`,
      staffId: s.staffId,
      startUtc: s.startUtc,
      endUtc: s.endUtc,
      status: s.status,
      displayStatus: awaited(s)
        ? 'DepositPending'
        : s.status === 'Draft'
          ? 'PendingApproval'
          : s.status,
      ...(s.deposit
        ? { depositStatus: s.deposit.status, depositAmount: money(s.deposit.amountMinor) }
        : {}),
      customerName: s.row.customer,
      serviceName: s.row.service,
      isNewCustomer: false,
      isRecurring: s.row.seriesId !== undefined,
      holdExpiresUtc: s.row.holdExpires ? localDateTimeToUtc(s.date, s.row.holdExpires, tz) : null,
      segments: s.row.gap
        ? [
            { startUtc: s.startUtc, endUtc: at(s.row.gap[0]), staffBusy: true },
            { startUtc: at(s.row.gap[0]), endUtc: at(s.row.gap[1]), staffBusy: false },
            { startUtc: at(s.row.gap[1]), endUtc: s.endUtc, staffBusy: true },
          ]
        : [{ startUtc: s.startUtc, endUtc: s.endUtc, staffBusy: true }],
    };
  };

  const toDetail = (s: Stored): AppointmentDetail => {
    const item = toItem(s);
    return {
      id: s.row.id,
      branchId: session.branches[0]?.id ?? '',
      status: s.status,
      displayStatus: item.displayStatus,
      channel: s.row.channel ?? 'Online',
      startUtc: s.startUtc,
      endUtc: s.endUtc,
      timeZone: tz,
      customer: {
        brandCustomerId: `${s.row.id.slice(0, -4)}c${s.row.id.slice(-3)}`,
        fullName: s.row.customer,
        phone: '+905327602118',
        visitCount: 6,
        isNew: false,
      },
      items: [
        {
          id: item.itemId,
          serviceId: '0193a8f0-0000-7000-8000-0000000000f1',
          serviceName: s.row.service,
          staffId: s.staffId,
          staffName: staff.find((m) => m.staffId === s.staffId)?.fullName ?? null,
          startUtc: s.startUtc,
          endUtc: s.endUtc,
          price: { amountMinor: 45000, currency: 'TRY' },
          status: 'Active',
          segments: item.segments,
        },
      ],
      total: { amountMinor: 45000, currency: 'TRY' },
      // "Salonda ödenecek" alınan kapora kadar düşer (A3).
      amountDue: money(
        s.status === 'Completed' ? 0 : s.deposit?.received ? 45000 - s.deposit.amountMinor : 45000,
      ),
      deposit: depositView(s),
      isRecurring: item.isRecurring,
      seriesId: s.row.seriesId ?? null,
      noShowAtUtc: s.status === 'Confirmed' ? shift(s.startUtc, 15 * 60_000) : null,
      cancellation:
        s.status === 'Cancelled' && s.row.status === 'PendingApproval'
          ? { cancelledUtc: queueGeneratedUtc, cancelledBy: 'Salon', reason: 'DeclinedBySalon' }
          : null,
      holdExpiresUtc: s.status === 'PendingApproval' ? (item.holdExpiresUtc ?? null) : null,
      undeliveredMessage: options.undeliveredEvent
        ? {
            eventCode: options.undeliveredEvent,
            autoCancelDisabled: options.undeliveredEvent === 'deposit.awaiting',
          }
        : null,
      customerNote: s.row.status === 'PendingApproval' ? 'Parfümsüz ürün tercih ediyorum.' : null,
      history: history(s),
      ...(session.permissions.includes('payment.collect') ? { payments: payments(s) } : {}),
      ...(s.status === 'Completed' && s.payments ? { completedUtc: queueGeneratedUtc } : {}),
      version: String(s.version),
    };
  };

  const calendar = (url: URL): CalendarView => {
    const from = url.searchParams.get('from') ?? calendarDate;
    const to = url.searchParams.get('to') ?? from;
    const requested = url.searchParams.get('staffIds')?.split(',') ?? [];
    const own = session.membership.staffId;
    const visible = staff.filter(
      (m) =>
        (session.permissions.includes('calendar.view.all-staff') || m.staffId === own) &&
        (requested.length === 0 || requested.includes(m.staffId)),
    );
    const dates: string[] = [];
    for (let d = from; d <= to; d = addDays(d, 1)) {
      dates.push(d);
    }

    const items = store.filter(
      (s) =>
        s.status !== 'Cancelled' &&
        dates.includes(s.date) &&
        visible.some((m) => m.staffId === s.staffId),
    );
    return {
      branchId: session.branches[0]?.id ?? '',
      timeZone: tz,
      from,
      to,
      staff: visible.map((m) => ({
        ...m,
        photoUrl: null,
        appointmentCount: items.filter((s) => s.staffId === m.staffId).length,
        hasGapAvailability: items.some((s) => s.staffId === m.staffId && s.row.gap),
      })),
      days: dates.map((date) => {
        const closed = date === closedSunday && !opened.has(date);
        const intervals = opened.get(date) ?? (closed ? [] : [{ start: '09:00', end: '19:00' }]);
        return {
          date,
          isClosed: closed,
          branchIntervals: intervals,
          staffHours: visible.map((m) => ({
            staffId: m.staffId,
            intervals:
              m.staffId === staffIds.zeynep && !closed && !opened.has(date)
                ? [{ start: '10:00', end: '19:00' }]
                : intervals,
          })),
        };
      }),
      appointments: items.map(toItem),
      timeOffs: visible.some((m) => m.staffId === staffIds.mert)
        ? [
            {
              id: '0193a8f0-0000-7000-8000-0000000000aa',
              staffId: staffIds.mert,
              type: 'Break',
              startUtc: localDateTimeToUtc(calendarDate, '17:00', tz),
              endUtc: localDateTimeToUtc(calendarDate, '19:00', tz),
              isAllDay: false,
            },
          ]
        : [],
    };
  };

  return async (request: Request): Promise<Response | null> => {
    const url = new URL(request.url);
    const path = url.pathname;
    if (path === '/api/v1/manage/calendar' && request.method === 'GET') {
      return json(200, calendar(url));
    }

    if (path === '/api/v1/manage/approval-queue' && request.method === 'GET') {
      if (!session.permissions.includes('appointment.approve')) {
        return json(403, { code: 'forbidden' });
      }

      if (options.queueFails) {
        return json(500, { code: 'internal_error' });
      }

      const items = store
        .filter((s) => s.status === 'PendingApproval')
        .map((s) => {
          const item = toItem(s);
          return {
            appointmentId: s.row.id,
            branchId: session.branches[0]?.id ?? '',
            branchName: session.branches[0]?.name ?? '',
            timeZone: tz,
            customerName: s.row.customer,
            isNewCustomer: false,
            serviceSummary: s.row.service,
            staffName: staff.find((m) => m.staffId === s.staffId)?.fullName ?? null,
            startUtc: s.startUtc,
            endUtc: s.endUtc,
            holdExpiresUtc: item.holdExpiresUtc ?? s.startUtc,
            createdUtc: localDateTimeToUtc(s.date, '11:35', tz),
            channel: s.row.channel ?? 'Online',
            ...(s.deposit
              ? { depositStatus: s.deposit.status, depositAmount: money(s.deposit.amountMinor) }
              : {}),
          };
        })
        .sort((a, b) => a.holdExpiresUtc.localeCompare(b.holdExpiresUtc));
      return json(200, {
        generatedUtc: queueGeneratedUtc,
        totalCount: items.length,
        earliestHoldExpiresUtc: items[0]?.holdExpiresUtc ?? null,
        items,
      });
    }

    if (/^\/api\/v1\/manage\/branches\/[^/]+\/overrides$/.test(path) && request.method === 'POST') {
      const body = (await request.clone().json()) as {
        fromDate: string;
        kind: string;
        intervals?: { start: string; end: string }[];
      };
      if (body.kind !== 'ExtraOpening') {
        return null;
      }

      opened.set(body.fromDate, body.intervals ?? []);
      return json(201, {
        id: '0193a8f0-0000-7000-8000-0000000000da',
        date: body.fromDate,
        kind: 'ExtraOpening',
        isClosed: false,
        intervals: body.intervals ?? [],
        note: null,
      });
    }

    if (/^\/api\/v1\/manage\/branches\/[^/]+\/availability\/slots$/.test(path)) {
      const body = (await request.clone().json()) as SlotSearchRequest;
      const staffId = body.items[0]?.staffId ?? staffIds.defne;
      const staffName = staff.find((m) => m.staffId === staffId)?.fullName ?? '';
      return json(200, {
        timeZone: tz,
        date: body.date,
        slots: fakeSlotTimes.map((time) => {
          let cursor = localDateTimeToUtc(body.date, time, tz);
          const items = body.items.map((item) => {
            const service = serviceOf(item.serviceId);
            const start = cursor;
            cursor = shift(cursor, service.minutes * 60_000);
            return {
              serviceId: item.serviceId,
              staffId,
              staffName,
              startUtc: start,
              endUtc: cursor,
              price: { amountMinor: service.price, currency: 'TRY' },
            };
          });
          const minutes =
            (Date.parse(cursor) - Date.parse(localDateTimeToUtc(body.date, time, tz))) / 60_000;
          const [h = 0, m = 0] = time.split(':').map(Number);
          const end = h * 60 + m + minutes;
          return {
            startUtc: localDateTimeToUtc(body.date, time, tz),
            localTime: time,
            endLocalTime: `${String(Math.floor(end / 60)).padStart(2, '0')}:${String(end % 60).padStart(2, '0')}`,
            period: h < 12 ? 'Morning' : h < 17 ? 'Afternoon' : 'Evening',
            items,
            total: {
              amountMinor: items.reduce((sum, item) => sum + item.price.amountMinor, 0),
              currency: 'TRY',
            },
          };
        }),
        unavailableTimes: fakeTakenTimes,
      });
    }

    if (path === '/api/v1/manage/appointments' && request.method === 'POST') {
      const body = (await request.clone().json()) as AppointmentCreate;
      if (session.subscription.status === 'ReadOnly') {
        return json(403, { code: 'subscription_read_only' });
      }

      if (options.createError === 'slot_taken') {
        return json(409, {
          code: 'slot_taken',
          meta: {
            alternatives: [
              localDateTimeToUtc(calendarDate, '14:45', tz),
              localDateTimeToUtc(calendarDate, '15:15', tz),
            ],
          },
        });
      }

      const local = new Intl.DateTimeFormat('en-GB', {
        timeZone: tz,
        hour: '2-digit',
        minute: '2-digit',
        hourCycle: 'h23',
      }).format(new Date(body.startUtc));
      if ((local < '09:00' || local >= '19:00') && !body.allowOutsideWorkingHours) {
        return json(409, { code: 'outside_working_hours' });
      }

      const minutes = body.items.reduce((sum, item) => sum + serviceOf(item.serviceId).minutes, 0);
      const name =
        body.newCustomer?.fullName ??
        customersFixture.find((c) => c.id === body.brandCustomerId)?.fullName ??
        '';
      const stored: Stored = {
        row: {
          id: createdAppointmentId,
          staffId: body.items[0]?.staffId ?? staffIds.defne,
          start: local,
          end: local,
          customer: name,
          service: body.items.map((item) => serviceOf(item.serviceId).name).join(', '),
          status: 'Confirmed',
          channel: body.channel,
        },
        date: calendarDate,
        staffId: body.items[0]?.staffId ?? staffIds.defne,
        startUtc: new Date(body.startUtc).toISOString(),
        endUtc: shift(body.startUtc, minutes * 60_000),
        status: 'Confirmed',
        version: 1,
      };
      store.push(stored);
      return json(201, {
        appointment: { ...toDetail(stored), isRecurring: body.recurrence !== undefined },
        skippedOccurrences: body.recurrence ? (options.skippedOccurrences ?? []) : [],
      });
    }

    const match = /^\/api\/v1\/manage\/appointments\/([^/]+)(\/[a-z-]+(?:\/[a-z-]+)?)?$/.exec(path);
    const stored = match ? store.find((s) => s.row.id === match[1]) : undefined;
    if (!match) {
      return null;
    }

    if (!stored) {
      return json(404, { code: 'not_found' });
    }

    const action = match[2] ?? '';
    if (action === '' && request.method === 'GET') {
      return json(200, toDetail(stored));
    }

    const save = (status: AppointmentStatus) => {
      stored.status = status;
      stored.version += 1;
      return json(200, toDetail(stored));
    };

    // Kapora uçları (manageMarkDepositReceived, manageRemindDeposit, manageMarkDepositRefunded): izin
    // appointment.deposit.mark; "Hatırlat" If-Match almaz, para kaydeden ikisi Idempotency-Key ister.
    if (action.startsWith('/deposit/')) {
      if (!session.permissions.includes('appointment.deposit.mark')) {
        return json(403, { code: 'forbidden' });
      }

      const deposit = stored.deposit;
      if (action === '/deposit/remind') {
        if (!deposit || !awaited(stored)) {
          return json(409, { code: 'invalid_state_transition' });
        }

        if (deposit.reminded) {
          return json(409, { code: 'deposit_reminder_already_sent' });
        }

        if (options.remindError) {
          return json(409, { code: options.remindError });
        }

        deposit.reminded = nowLocal;
        return new Response(null, { status: 204 });
      }

      if (request.headers.get('If-Match') !== String(stored.version)) {
        return json(412, { code: 'concurrency_conflict' });
      }

      if (!request.headers.get('Idempotency-Key')) {
        return json(400, { code: 'validation_failed' });
      }

      if (options.depositError === 'concurrency_conflict') {
        return json(412, { code: 'concurrency_conflict' });
      }

      if (action === '/deposit/mark-received') {
        if (options.depositError === 'hold_expired') {
          return json(409, { code: 'hold_expired' });
        }

        if (!deposit || !awaited(stored)) {
          return json(409, { code: 'invalid_state_transition' });
        }

        deposit.status = 'Received';
        deposit.received = nowLocal;
        return save('Confirmed');
      }

      if (action === '/deposit/refund') {
        const body = (await request.clone().json()) as {
          amount: { amountMinor: number };
          note?: string | null;
        };
        if (deposit?.status !== 'Received') {
          return json(409, { code: 'invalid_state_transition' });
        }

        if (body.amount.amountMinor <= 0 || body.amount.amountMinor > deposit.amountMinor) {
          return json(400, { code: 'validation_failed', errors: { amount: ['out_of_range'] } });
        }

        deposit.status = 'Refunded';
        deposit.refunded = nowLocal;
        deposit.refundedMinor = body.amount.amountMinor;
        if (body.note) {
          deposit.refundNote = body.note;
        }
        return save(stored.status);
      }

      return null;
    }

    if (request.headers.get('If-Match') !== String(stored.version)) {
      return json(412, { code: 'concurrency_conflict' });
    }

    switch (action) {
      case '/complete': {
        if (!session.permissions.includes('appointment.complete')) {
          return json(403, { code: 'forbidden' });
        }

        if (!request.headers.get('Idempotency-Key')) {
          return json(400, { code: 'validation_failed' });
        }

        if (options.completeError === 'concurrency_conflict') {
          return json(412, { code: 'concurrency_conflict' });
        }

        if (stored.status !== 'CheckedIn') {
          return json(409, { code: 'invalid_state_transition' });
        }

        const body = (await request.clone().json()) as CompleteRequest;
        const detail = toDetail(stored);
        const expected =
          detail.amountDue.amountMinor -
          ((body.packageRedemptions?.length ?? 0) + (body.loyaltyRewardRedemption ? 1 : 0)) *
            45000 +
          (body.productLines ?? []).reduce(
            (sum, l) => sum + productPriceMinor(l.productId) * l.quantity,
            0,
          );
        if (options.completeError === 'gift_voucher_unavailable') {
          return json(409, {
            code: 'gift_voucher_unavailable',
            meta: { giftVoucherId: body.giftVoucherRedemptions?.[0]?.giftVoucherId },
          });
        }

        const paid = [...body.payments, ...(body.giftVoucherRedemptions ?? [])].reduce(
          (sum, p) => sum + p.amount.amountMinor,
          0,
        );
        if (options.completeError === 'payment_total_mismatch' || paid !== expected) {
          return json(409, {
            code: 'payment_total_mismatch',
            meta: { expectedAmountMinor: expected },
          });
        }

        stored.payments = [
          ...body.payments.map((p, i) => ({
            id: `${stored.row.id.slice(0, -4)}e${String(i)}${stored.row.id.slice(-2)}`,
            branchId: session.branches[0]?.id ?? '',
            method: p.method,
            amount: p.amount,
            isDeposit: false,
            status: 'Recorded' as const,
            paidUtc: queueGeneratedUtc,
            purpose: 'Appointment' as const,
            appointmentId: stored.row.id,
            isBalanceAfterDeposit: stored.deposit?.received !== undefined,
            recordedAfterDayClose: false,
          })),
          ...(body.packageRedemptions ?? []).map((r, i) => ({
            id: `${stored.row.id.slice(0, -4)}f${String(i)}${stored.row.id.slice(-2)}`,
            branchId: session.branches[0]?.id ?? '',
            method: 'PackageRedemption' as const,
            amount: money(0),
            isDeposit: false,
            status: 'Recorded' as const,
            paidUtc: queueGeneratedUtc,
            purpose: 'Appointment' as const,
            appointmentId: r.appointmentItemId,
            recordedAfterDayClose: false,
          })),
        ];
        return save('Completed');
      }
      case '/check-in':
        if (options.actionConflict) {
          return json(412, { code: 'concurrency_conflict' });
        }

        return stored.status === 'Confirmed'
          ? save('CheckedIn')
          : json(409, { code: 'invalid_state_transition' });
      case '/undo-no-show':
        return stored.status === 'NoShow'
          ? save('CheckedIn')
          : json(409, { code: 'invalid_state_transition' });
      case '/cancel': {
        if (options.actionConflict) {
          return json(412, { code: 'concurrency_conflict' });
        }

        const body = (await request.clone().json()) as { scope?: string };
        if (body.scope === 'ThisAndFollowing' && stored.row.seriesId) {
          for (const other of store) {
            if (other.row.seriesId === stored.row.seriesId && other.startUtc > stored.startUtc) {
              other.status = 'Cancelled';
            }
          }
        }

        return save('Cancelled');
      }
      case '/approve':
      case '/decline':
        if (!session.permissions.includes('appointment.approve')) {
          return json(403, { code: 'forbidden' });
        }

        if (options.approvalError === 'concurrency_conflict') {
          return json(412, { code: 'concurrency_conflict' });
        }

        if (options.approvalError === 'hold_expired') {
          return json(409, { code: 'hold_expired' });
        }

        if (stored.status !== 'PendingApproval') {
          return json(409, { code: 'invalid_state_transition' });
        }

        if (action === '/approve' && stored.deposit && awaited(stored)) {
          const body = (await request
            .clone()
            .json()
            .catch(() => null)) as { waiveDeposit?: boolean } | null;
          if (body?.waiveDeposit !== true) {
            return json(409, { code: 'deposit_required' });
          }

          stored.deposit.status = 'Waived';
          stored.deposit.waived = nowLocal;
        }

        return save(action === '/approve' ? 'Confirmed' : 'Cancelled');
      case '/reschedule': {
        const body = (await request.clone().json()) as {
          startUtc: string;
          items?: { itemId: string; staffId: string }[];
          allowOutsideWorkingHours?: boolean;
        };
        if (options.rescheduleError === 'slot_taken') {
          return json(409, { code: 'slot_taken', meta: { alternatives: [] } });
        }

        if (options.rescheduleError === 'concurrency_conflict') {
          return json(412, { code: 'concurrency_conflict' });
        }

        if (options.rescheduleError === 'outside_working_hours' && !body.allowOutsideWorkingHours) {
          return json(409, { code: 'outside_working_hours' });
        }

        const duration = Date.parse(stored.endUtc) - Date.parse(stored.startUtc);
        stored.startUtc = new Date(body.startUtc).toISOString();
        stored.endUtc = shift(stored.startUtc, duration);
        stored.staffId = body.items?.[0]?.staffId ?? stored.staffId;
        stored.version += 1;
        return json(200, toDetail(stored));
      }
      default:
        return null;
    }
  };
}
