import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { useToast } from '@omvila/ui-web/panel';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { Camera } from 'lucide-react';
import { useRef } from 'react';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';
import { staffDetailQuery, useUploadStaffPhoto } from './api';
import styles from './Staff.module.css';

// Sözleşme manageUploadStaffPhoto (guvenlik-kvkk.md § Dosya yükleme); sunucu ayrıca denetler.
const photoMaxBytes = 2 * 1024 * 1024;
const photoAccept = '.png,.jpg,.jpeg,image/png,image/jpeg';
const photoTypes = new Set(['image/png', 'image/jpeg']);

const photoErrors: Record<string, string> = {
  invalid_format: 'Fotoğraf PNG veya JPG olmalı.',
  too_large: 'Fotoğraf en fazla 2 MB olabilir.',
  too_small: 'Fotoğraf en az 400 × 400 piksel olmalı.',
};

function localProblem(file: File): string | undefined {
  if (file.type !== '' && !photoTypes.has(file.type)) return photoErrors.invalid_format;
  return file.size > photoMaxBytes ? photoErrors.too_large : undefined;
}

function serverProblem(error: unknown): string {
  if (!(error instanceof ApiProblem)) return errorMessage(undefined);
  const code = error.code === 'validation_failed' ? error.errors.photo?.[0] : undefined;
  return (code ? photoErrors[code] : undefined) ?? errorMessage(error.code);
}

/**
 * Seçili personel kartının avatar köşesindeki kamera düğmesi (salon-paneli/Personel; T-159). Kart kendisi düğme
 * olduğundan bu düğme kartın kardeşidir ve avatarın üstüne konumlanır. Seçilen dosya hemen yüklenir.
 */
export function StaffPhotoButton({ staffId, name }: { staffId: string; name: string }) {
  const api = useApi();
  const queryClient = useQueryClient();
  const toast = useToast();
  const detail = useQuery(staffDetailQuery(api, staffId));
  const upload = useUploadStaffPhoto();
  const input = useRef<HTMLInputElement>(null);
  const version = detail.data?.version;

  const send = async (file: File) => {
    const local = localProblem(file);
    if (local) {
      toast.show({ tone: 'hata', title: local });
      return;
    }

    if (!version) return;
    try {
      await upload.mutateAsync({ staffId, version, file });
      toast.show({ tone: 'basari', title: 'Fotoğraf kaydedildi' });
    } catch (error) {
      if (error instanceof ApiProblem && error.status === 412) {
        // Kayıt başka oturumda değişti: güncel sürümü alıp tekrar denemeye izin ver.
        await queryClient.invalidateQueries({ queryKey: queryKeys.staffDetail(staffId) });
      }

      toast.show({ tone: 'hata', title: serverProblem(error) });
    }
  };

  return (
    <>
      <input
        ref={input}
        type="file"
        accept={photoAccept}
        className={styles.visuallyHidden}
        aria-label={`${name} için fotoğraf dosyası`}
        tabIndex={-1}
        onChange={(event) => {
          const file = event.target.files?.[0];
          event.target.value = '';
          if (file) void send(file);
        }}
      />
      <button
        type="button"
        className={styles.photoButton}
        aria-label="Fotoğraf yükle"
        title={`Fotoğraf yükle · ${name}`}
        disabled={!version || upload.isPending}
        aria-busy={upload.isPending}
        onClick={() => input.current?.click()}
      >
        <Camera size={14} aria-hidden="true" />
      </button>
    </>
  );
}
