import { ApiProblem } from '@omvila/api-client-ts';
import { useToast } from '@omvila/ui-web/panel';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { Camera } from 'lucide-react';
import { useRef } from 'react';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';
import { localPhotoProblem, photoAccept, photoProblemMessage } from '@/shared/photo-upload';
import { staffDetailQuery, useUploadStaffPhoto } from './api';
import styles from './Staff.module.css';

/**
 * Seçili personel kartının avatar köşesindeki kamera düğmesi (salon-paneli/Personel; T-160). Kart kendisi düğme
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
    const local = localPhotoProblem(file);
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

      toast.show({ tone: 'hata', title: photoProblemMessage(error) });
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
