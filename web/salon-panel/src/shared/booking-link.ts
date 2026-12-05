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

/** "https://omvila.com.tr/kuafor-defne" → "omvila.com.tr/kuafor-defne" */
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

/** Bağlantının paylaşım görselleri: QR masa kartı ve hikâye görseli (bildirim-dagitim/QrKart, Hikaye). */
export type ShareImage = 'qr' | 'story';

const shareImageText: Record<ShareImage, { event: OnboardingEvent; error: string }> = {
  qr: { event: 'QrDownloaded', error: 'QR kartı hazırlanamadı' },
  story: { event: 'StoryImageDownloaded', error: 'Hikâye görseli hazırlanamadı' },
};

async function renderShareImage(
  image: ShareImage,
  url: string,
  brandName: string,
  branchName: string | null,
): Promise<{ blob: Blob; fileName: string }> {
  if (image === 'qr') {
    const { qrCardFileName, renderQrCard } = await import('./qr-card');
    return { blob: await renderQrCard(url, brandName), fileName: qrCardFileName(url) };
  }

  const { renderStory, storyFileName } = await import('./story-image');
  return { blob: await renderStory(url, brandName, branchName), fileName: storyFileName(url) };
}

/**
 * Paylaşım görselini PNG olarak indirir (genel bakış ve Ayarlar → Rezervasyon sayfası). İndirmek kurulumun
 * `QrDownloaded` / `StoryImageDownloaded` olayını bildirir; olayı yalnız ayar yetkisi olan bildirir. Bağlantı bütün
 * şubeler için ortak olduğundan hikâyede şube adı yalnız tek şubeli markada yazar.
 */
export function useDownloadShareImage() {
  const toast = useToast();
  const { session, can } = useSession();
  const record = useRecordOnboardingEvent();
  const [pending, setPending] = useState<ShareImage | null>(null);
  const download = async (image: ShareImage, url: string) => {
    setPending(image);
    try {
      const branchName = session.branches.length === 1 ? (session.branches[0]?.name ?? null) : null;
      const { blob, fileName } = await renderShareImage(image, url, session.brand.name, branchName);
      downloadFile(blob, fileName);
      if (can('settings.manage')) {
        record.mutate(shareImageText[image].event);
      }
    } catch {
      toast.show({
        tone: 'hata',
        title: shareImageText[image].error,
        message: 'Sayfayı yenileyip tekrar deneyin.',
      });
    } finally {
      setPending(null);
    }
  };
  return { download, pending };
}
