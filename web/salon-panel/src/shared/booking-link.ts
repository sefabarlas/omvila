import { unwrap } from '@omvila/api-client-ts';
import { useToast } from '@omvila/ui-web/panel';
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';
import { useSession } from '@/app/session';
import { downloadFile } from './download';

export type OnboardingEvent =
  'BookingLinkCopied' | 'QrDownloaded' | 'StoryImageDownloaded' | 'SoloConfirmed';

/** Rezervasyon sayfası ayarları ve bağlantısı (manageGetBookingPageSettings). */
export function bookingPageQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.bookingPage(),
    queryFn: () => unwrap(api.GET('/api/v1/manage/brand/booking-page')),
  });
}

/** "https://r.omvila.com.tr/kuafor-defne" → "r.omvila.com.tr/kuafor-defne" */
export function displayUrl(url: string | undefined): string {
  return url ? url.replace(/^https?:\/\//, '').replace(/\/$/, '') : '';
}

/** Kurulum olayı (bağlantı kopyalandı…); adımlar ve oturum (marka durumu) yenilenir. */
export function useRecordOnboardingEvent() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (event: OnboardingEvent) =>
      unwrap(api.POST('/api/v1/manage/onboarding/events', { body: { event } })),
    onSuccess: () =>
      Promise.all([
        queryClient.invalidateQueries({ queryKey: queryKeys.onboarding() }),
        queryClient.invalidateQueries({ queryKey: queryKeys.session() }),
      ]),
  });
}

/**
 * Rezervasyon bağlantısını panoya kopyalar (genel bakış ve Ayarlar → Rezervasyon sayfası). Kopyalamak kurulumun
 * "bağlantıyı paylaşın" adımını tamamlar; olayı yalnız ayar yetkisi olan bildirir.
 */
export function useCopyBookingLink() {
  const toast = useToast();
  const { can } = useSession();
  const record = useRecordOnboardingEvent();
  return async (url: string) => {
    try {
      await navigator.clipboard.writeText(url);
      toast.show({ title: 'Bağlantı kopyalandı' });
      if (can('settings.manage')) {
        record.mutate('BookingLinkCopied');
      }
    } catch {
      toast.show({
        tone: 'hata',
        title: 'Bağlantı kopyalanamadı',
        message: 'Bağlantıyı seçip elle kopyalayın.',
      });
    }
  };
}

/**
 * QR masa kartını PNG olarak indirir (genel bakış ve Ayarlar → Rezervasyon sayfası). İndirmek kurulumun
 * `QrDownloaded` olayını bildirir; olayı yalnız ayar yetkisi olan bildirir.
 */
export function useDownloadQrCard() {
  const toast = useToast();
  const { session, can } = useSession();
  const record = useRecordOnboardingEvent();
  const [pending, setPending] = useState(false);
  const download = async (url: string) => {
    setPending(true);
    try {
      const { qrCardFileName, renderQrCard } = await import('./qr-card');
      downloadFile(await renderQrCard(url, session.brand.name), qrCardFileName(url));
      if (can('settings.manage')) {
        record.mutate('QrDownloaded');
      }
    } catch {
      toast.show({
        tone: 'hata',
        title: 'QR kartı hazırlanamadı',
        message: 'Sayfayı yenileyip tekrar deneyin.',
      });
    } finally {
      setPending(false);
    }
  };
  return { download, pending };
}

/**
 * Hikâye görselini PNG olarak indirir (genel bakış ve Ayarlar → Rezervasyon sayfası; bildirim-dagitim/Hikaye). Şube
 * adı yalnız tek şubeli markada yazar: bağlantı marka düzeyindedir. İndirmek `StoryImageDownloaded` olayını bildirir;
 * olayı yalnız ayar yetkisi olan bildirir.
 */
export function useDownloadStoryImage() {
  const toast = useToast();
  const { session, can } = useSession();
  const record = useRecordOnboardingEvent();
  const [pending, setPending] = useState(false);
  const download = async (url: string) => {
    setPending(true);
    try {
      const { renderStoryImage, storyFileName } = await import('./story-image');
      const branchName = session.branches.length === 1 ? session.branches[0]?.name : undefined;
      downloadFile(
        await renderStoryImage(url, session.brand.name, branchName),
        storyFileName(url),
      );
      if (can('settings.manage')) {
        record.mutate('StoryImageDownloaded');
      }
    } catch {
      toast.show({
        tone: 'hata',
        title: 'Hikâye görseli hazırlanamadı',
        message: 'Sayfayı yenileyip tekrar deneyin.',
      });
    } finally {
      setPending(false);
    }
  };
  return { download, pending };
}
