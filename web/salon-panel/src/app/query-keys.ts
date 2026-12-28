// Sorgu anahtarları tek yerden (kodlama-typescript.md § API erişimi).
export const queryKeys = {
  session: () => ['session'] as const,
  onboarding: () => ['onboarding'] as const,
  bookingPage: () => ['booking-page'] as const,
  brand: () => ['brand'] as const,
  brandSettings: () => ['brand-settings'] as const,
  bankAccount: () => ['bank-account'] as const,
  /** Sadakat kartı kuralı (manageGetLoyaltyProgram). */
  loyaltyProgram: () => ['loyalty-program'] as const,
  notificationSettings: () => ['notification-settings'] as const,
  smsOverview: () => ['sms-overview'] as const,
  branch: (branchId: string) => ['branch', branchId] as const,
  workingHours: (branchId: string) => ['branch', branchId, 'working-hours'] as const,
  overrides: (branchId: string, from: string) => ['branch', branchId, 'overrides', from] as const,
  services: (branchId: string | undefined) => ['services', branchId ?? 'brand'] as const,
  serviceCategories: () => ['service-categories'] as const,
  serviceTemplates: (industryCode: string) => ['service-templates', industryCode] as const,
  /** Profilim (manageGetMyProfile). */
  myProfile: () => ['my-profile'] as const,
  staff: () => ['staff'] as const,
  staffDetail: (staffId: string) => ['staff', staffId] as const,
  /** Takvim (gün: from = to; hafta: tek personel). Önek ['calendar'] bütün takvim sorgularını geçersizler. */
  calendar: (branchId: string, from: string, to: string, staffId?: string) =>
    ['calendar', branchId, from, to, staffId ?? 'all'] as const,
  appointment: (appointmentId: string) => ['appointment', appointmentId] as const,
  /** Onay kuyruğu (manageListPendingApprovals); önek ['approval-queue'] bütün şubeleri geçersizler. */
  approvalQueue: (branchId: string | undefined) => ['approval-queue', branchId ?? 'all'] as const,
  /** Yeni randevu boş saatleri (hizmetler ve personel). */
  slots: (branchId: string, date: string, serviceIds: readonly string[], staffId: string) =>
    ['slots', branchId, date, serviceIds.join(','), staffId] as const,
  /** Müşteri listesi (arama + filtre); önek ['customers'] bütün müşteri sorgularını geçersizler. */
  customers: (q: string, filter: string) => ['customers', 'list', q, filter] as const,
  /** Yeni randevu müşteri araması (önek ['customers'] ile birlikte geçersizlenir). */
  customerSearch: (q: string) => ['customers', 'picker', q] as const,
  /** Tekrar zamanı listesi (dilim 7); önek ['customers'] ile birlikte geçersizlenir. */
  rebookDue: (limit: number) => ['customers', 'rebook-due', limit] as const,
  rebookDueSummary: ['customers', 'rebook-due', 'summary'] as const,
  customer: (brandCustomerId: string) => ['customers', brandCustomerId] as const,
  customerAppointments: (brandCustomerId: string) =>
    ['customers', brandCustomerId, 'appointments'] as const,
  /** Müşterinin paketleri ("Paketten" seçeneği); önek ['customers'] ile birlikte geçersizlenir. */
  customerPackages: (brandCustomerId: string) =>
    ['customers', brandCustomerId, 'packages'] as const,
  /** Müşterinin sadakat kartı (manageGetCustomerLoyaltyCard); önek ['customers'] ile birlikte geçersizlenir. */
  customerLoyaltyCard: (brandCustomerId: string) =>
    ['customers', brandCustomerId, 'loyalty-card'] as const,
  /** Kasa (şube + yerel gün); önek ['cash'] bütün kasa sorgularını geçersizler. */
  cashDay: (branchId: string, date: string) => ['cash', branchId, date] as const,
  /** Müşteri kartı Paketler sekmesi (imleçli); "Paketten" sorgusundan ayrı anahtar, aynı önek. */
  customerPackageList: (brandCustomerId: string) =>
    ['customers', brandCustomerId, 'packages', 'list'] as const,
  customerPayments: (brandCustomerId: string) =>
    ['customers', brandCustomerId, 'payments'] as const,
  customerReviews: (brandCustomerId: string) => ['customers', brandCustomerId, 'reviews'] as const,
  customerDeletionPreview: (brandCustomerId: string) =>
    ['customers', brandCustomerId, 'deletion'] as const,
  /** Müşteri kartı "SMS gönder" penceresi (şablonlar ve kontör; T-140). */
  customerSmsOptions: (brandCustomerId: string) => ['customers', brandCustomerId, 'sms'] as const,
  /** KVKK silme talepleri (Ayarlar → KVKK ve veri). */
  deletionRequests: () => ['deletion-requests'] as const,
  /** Değerlendirmeler; önek ['reviews'] bütün filtreleri geçersizler. */
  reviews: (filter: string, branchId: string | undefined) =>
    ['reviews', filter, branchId ?? 'all'] as const,
  /** Bildirim paneli (zil): ilk sayfa ve okunmamış sayısı. */
  notifications: () => ['notifications'] as const,
  /** Bekleme listesi (manageListWaitlist); önek ['waitlist'] bütün şubeleri geçersizler. */
  waitlist: (branchId: string) => ['waitlist', branchId] as const,
  /** Paket tanımları ve üst kartlar (manageListPackages); önek ['packages']. */
  packages: (branchId: string) => ['packages', branchId] as const,
  /** Müşteri paketleri sekmesi ve "Süresi yaklaşanlar"; önek ['customer-packages']. */
  allCustomerPackages: (branchId: string, filter: string, q: string) =>
    ['customer-packages', branchId, filter, q] as const,
  /** Hediye çekleri listesi ve üst bloklar (manageListGiftVouchers); önek ['gift-vouchers'] ayrıntıyı da tazeler. */
  giftVouchers: (status: string, q: string) => ['gift-vouchers', 'list', status, q] as const,
  /** Kasada kodla arama (manageLookupGiftVoucher); kod normalleştirilmiş (tiresiz, büyük harf). */
  giftVoucherLookup: (code: string) => ['gift-vouchers', 'lookup', code] as const,
  /** Hediye çeki ayrıntısı (manageGetGiftVoucher). */
  giftVoucher: (giftVoucherId: string) => ['gift-vouchers', 'detail', giftVoucherId] as const,
  /** Kapıda sıra (manageListWalkIns); önek ['walk-ins'] takvim ve Genel bakış sayısını da tazeler. */
  walkIns: (branchId: string) => ['walk-ins', branchId] as const,
  /** Genel bakış bento ve doluluk (manageGetOverview); önek ['overview'] onay, sıra ve tahsilat değişince geçersizlenir. */
  overview: (branchId: string) => ['overview', branchId] as const,
  /** Raporlar (manageGetReportOverview, manageGetCommissionReport); önek ['reports']. */
  reportOverview: (branchId: string, from: string, to: string) =>
    ['reports', 'overview', branchId, from, to] as const,
  commissionReport: (branchId: string, from: string, to: string) =>
    ['reports', 'commissions', branchId, from, to] as const,
  /** Primim (manageGetMyCommissionSummary); önek ['reports']. */
  myCommission: (month: string) => ['reports', 'mine', month] as const,
  /** Ayarlar → Roller ve yetkiler: kullanıcılar (manageListUsers) ve rol matrisi (manageGetRoleMatrix). */
  users: () => ['users'] as const,
  roleMatrix: () => ['role-matrix'] as const,
  /** Ayarlar → Roller "Personele ek yetkiler" (manageGetStaffPermissionSettings; T-162). */
  staffPermissions: () => ['staff-permissions'] as const,
  /** Ayarlar → KVKK ve veri: aydınlatma metni ve saklama süresi (manageGetPrivacySettings). */
  privacySettings: () => ['privacy-settings'] as const,
  /** Markanın son "Tüm verileri dışa aktar" isteği (manageGetLatestDataExport); istek yoksa null. */
  latestDataExport: () => ['data-export', 'latest'] as const,
  /** Oturumdaki personelin Google Takvim bağlantısı (manageGetGoogleCalendarStatus). */
  googleCalendar: () => ['google-calendar'] as const,
  /** OMVILA aboneliği (manageGetSubscription); önek ['subscription'] faturaları da kapsar. */
  subscription: () => ['subscription'] as const,
  invoices: () => ['subscription', 'invoices'] as const,
  subscriptionPlans: () => ['subscription', 'plans'] as const,
  /** Ürünler (C3; şube stoğu); önek ['products'] liste, ayrıntı ve sayım sorgularını kapsar. */
  products: (branchId: string, filter: string, q: string) =>
    ['products', 'list', branchId, filter, q] as const,
  product: (productId: string, branchId: string) =>
    ['products', 'detail', productId, branchId] as const,
  /** Ürün satışı ayrıntısı (UrunIade). */
  productSale: (productSaleId: string) => ['product-sales', productSaleId] as const,
  /** SMS kontör paketleri (manageListCreditPackages). */
  creditPackages: () => ['credit-packages'] as const,
};
