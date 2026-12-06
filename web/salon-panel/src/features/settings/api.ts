import { ifMatch, unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';

export type Brand = components['schemas']['Brand'];
export type BrandUpdate = components['schemas']['BrandUpdate'];
export type BrandSettings = components['schemas']['BrandSettings'];
export type BookingPageSettings = components['schemas']['BookingPageSettings'];
export type BookingPageSettingsUpdate = components['schemas']['BookingPageSettingsUpdate'];
export type CoverColor = BookingPageSettings['coverColor'];

/** İşletme bilgileri (manageGetBrand). */
export function brandQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.brand(),
    queryFn: () => unwrap(api.GET('/api/v1/manage/brand')),
  });
}

/** Randevu kuralları (manageGetBrandSettings). */
export function brandSettingsQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.brandSettings(),
    queryFn: () => unwrap(api.GET('/api/v1/manage/brand/settings')),
  });
}

/** İşletme bilgilerini kaydeder; ad oturum özetinde de görünür (kenar menü, üst bar). */
export function useUpdateBrand() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, body }: { version: string; body: BrandUpdate }) =>
      unwrap(api.PATCH('/api/v1/manage/brand', { params: { header: ifMatch(version) }, body })),
    onSuccess: async (brand) => {
      queryClient.setQueryData(queryKeys.brand(), brand);
      await queryClient.invalidateQueries({ queryKey: queryKeys.session() });
    },
  });
}

/** Logoyu yükler (manageUploadBrandLogo; multipart). Dosya hemen kaydedilir; yanıt güncel işletme ve sürümdür (T-159). */
export function useUploadBrandLogo() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, file }: { version: string; file: File }) =>
      unwrap(
        api.PUT('/api/v1/manage/brand/logo', {
          params: { header: ifMatch(version) },
          // Üretilmiş tip ikili alanı string sayar; gerçek gövde FormData'dır.
          body: { logo: file as unknown as string },
          bodySerializer: (body) => {
            const form = new FormData();
            form.append('logo', body.logo as unknown as Blob);
            return form;
          },
        }),
      ),
    onSuccess: async (brand) => {
      queryClient.setQueryData(queryKeys.brand(), brand);
      await queryClient.invalidateQueries({ queryKey: queryKeys.session() });
    },
  });
}

/** Logoyu kaldırır (manageDeleteBrandLogo). Yanıt logosuz işletme ve yeni sürümdür; panel yeniden baş harfleri gösterir. */
export function useDeleteBrandLogo() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version }: { version: string }) =>
      unwrap(api.DELETE('/api/v1/manage/brand/logo', { params: { header: ifMatch(version) } })),
    onSuccess: async (brand) => {
      queryClient.setQueryData(queryKeys.brand(), brand);
      await queryClient.invalidateQueries({ queryKey: queryKeys.session() });
    },
  });
}

/** Galeriye kırpılmış fotoğraf ekler (manageAddBrandGalleryPhoto). Yanıt güncel işletme ve yeni sürümdür. */
export function useAddGalleryPhoto() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, file }: { version: string; file: File }) =>
      unwrap(
        api.POST('/api/v1/manage/brand/gallery', {
          params: { header: ifMatch(version) },
          // Üretilmiş tip ikili alanı string sayar; gerçek gövde FormData'dır.
          body: { photo: file as unknown as string },
          bodySerializer: (body) => {
            const form = new FormData();
            form.append('photo', body.photo as unknown as Blob);
            return form;
          },
        }),
      ),
    onSuccess: (brand) => {
      queryClient.setQueryData(queryKeys.brand(), brand);
    },
  });
}

/** Galeri sırasını kaydeder (manageReorderBrandGallery); liste galerideki kimliklerin tamamıdır. */
export function useReorderGallery() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, photoIds }: { version: string; photoIds: string[] }) =>
      unwrap(
        api.PUT('/api/v1/manage/brand/gallery/order', {
          params: { header: ifMatch(version) },
          body: { photoIds },
        }),
      ),
    onSuccess: (brand) => {
      queryClient.setQueryData(queryKeys.brand(), brand);
    },
  });
}

/** Galeriden fotoğraf kaldırır (manageDeleteBrandGalleryPhoto). */
export function useDeleteGalleryPhoto() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, photoId }: { version: string; photoId: string }) =>
      unwrap(
        api.DELETE('/api/v1/manage/brand/gallery/{photoId}', {
          params: { header: ifMatch(version), path: { photoId } },
        }),
      ),
    onSuccess: (brand) => {
      queryClient.setQueryData(queryKeys.brand(), brand);
    },
  });
}

/** Randevu kurallarını kaydeder ("Değişiklikleri kaydet"). */
export function useUpdateBrandSettings() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, body }: { version: string; body: BrandSettings }) =>
      unwrap(
        api.PUT('/api/v1/manage/brand/settings', {
          params: { header: ifMatch(version) },
          body,
        }),
      ),
    onSuccess: (settings) => {
      queryClient.setQueryData(queryKeys.brandSettings(), settings);
    },
  });
}

/** Rezervasyon sayfası ayarlarını kaydeder; bağlantı adı değişirse paylaşılan adres de değişir. */
export function useUpdateBookingPage() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, body }: { version: string; body: BookingPageSettingsUpdate }) =>
      unwrap(
        api.PUT('/api/v1/manage/brand/booking-page', {
          params: { header: ifMatch(version) },
          body,
        }),
      ),
    onSuccess: async (settings) => {
      queryClient.setQueryData(queryKeys.bookingPage(), settings);
      await queryClient.invalidateQueries({ queryKey: queryKeys.session() });
    },
  });
}

/**
 * Gönderilecek gövde: pasif denetimin değeri formdan gelmeyebilir (react-hook-form), o zaman kayıtlı değer korunur.
 * Salt okunur alanlar (depositAvailable, version) gövdeye girmez.
 */
export function brandSettingsBody(
  current: BrandSettings,
  values: Partial<BrandSettings>,
): BrandSettings {
  const pick = <K extends keyof BrandSettings>(key: K) => values[key] ?? current[key];
  return {
    requiresApproval: pick('requiresApproval'),
    approvalTimeoutMinutes: pick('approvalTimeoutMinutes'),
    allowStaffSelection: pick('allowStaffSelection'),
    allowAnyStaffOption: pick('allowAnyStaffOption'),
    cancellationCutoffHours: pick('cancellationCutoffHours'),
    rescheduleCutoffHours: pick('rescheduleCutoffHours'),
    noShowAfterMinutes: pick('noShowAfterMinutes'),
    minNoticeMinutes: pick('minNoticeMinutes'),
    maxAdvanceDays: pick('maxAdvanceDays'),
    slotIntervalMinutes: pick('slotIntervalMinutes'),
    defaultBranchTransferMinutes: pick('defaultBranchTransferMinutes'),
    depositPolicy: pick('depositPolicy'),
    riskyCustomerNoShowThreshold: pick('riskyCustomerNoShowThreshold'),
    maskCustomerPhoneFromStaff: pick('maskCustomerPhoneFromStaff'),
    // Sözleşmede deprecated ama PUT gövdesinde hâlâ zorunlu: okunan değer olduğu gibi geri gönderilir; düzenleme
    // notification-settings ile yapılır (acik-sorular.md T-62 (4)).
    // eslint-disable-next-line @typescript-eslint/no-deprecated
    reminderOffsetsMinutes: pick('reminderOffsetsMinutes'),
    // eslint-disable-next-line @typescript-eslint/no-deprecated
    reviewInviteEnabled: pick('reviewInviteEnabled'),
  };
}
