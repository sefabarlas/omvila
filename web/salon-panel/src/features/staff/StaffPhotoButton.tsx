import { ApiProblem } from '@omvila/api-client-ts';
import { Button, useToast } from '@omvila/ui-web/panel';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { Camera, Trash2 } from 'lucide-react';
import { useRef, useState } from 'react';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';
import { ImageCropModal } from '@/shared/crop/ImageCropModal';
import {
  localPhotoProblem,
  photoAccept,
  photoErrors,
  photoProblemMessage,
} from '@/shared/photo-upload';
import { staffDetailQuery, useDeleteStaffPhoto, useUploadStaffPhoto } from './api';
import styles from './Staff.module.css';

/**
 * Seçili personel kartının fotoğraf eylemleri (salon-paneli/Personel, FotografKirp; T-160). Kart kendisi düğme
 * olduğundan bunlar kartın kardeşidir: avatar köşesinde kamera, fotoğraf varken sağ üstte "Kaldır". Seçilen dosya
 * kare kırpılır (yuvarlak önizleme), "Kaydet" ile yüklenir. Kaldırma onay sormaz; kart baş harflere döner.
 */
export function StaffPhotoButton({
  staffId,
  name,
  hasPhoto,
}: {
  staffId: string;
  name: string;
  hasPhoto: boolean;
}) {
  const api = useApi();
  const queryClient = useQueryClient();
  const toast = useToast();
  const detail = useQuery(staffDetailQuery(api, staffId));
  const upload = useUploadStaffPhoto();
  const remove = useDeleteStaffPhoto();
  const input = useRef<HTMLInputElement>(null);
  const [picked, setPicked] = useState<File | null>(null);
  const version = detail.data?.version;
  const busy = upload.isPending || remove.isPending;

  const fail = async (error: unknown) => {
    if (error instanceof ApiProblem && error.status === 412) {
      // Kayıt başka oturumda değişti: güncel sürümü alıp tekrar denemeye izin ver.
      await queryClient.invalidateQueries({ queryKey: queryKeys.staffDetail(staffId) });
    }

    toast.show({ tone: 'hata', title: photoProblemMessage(error) });
  };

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
      await fail(error);
    }
  };

  const clear = async () => {
    if (!version) return;
    try {
      await remove.mutateAsync({ staffId, version });
      toast.show({ tone: 'basari', title: 'Fotoğraf kaldırıldı' });
    } catch (error) {
      await fail(error);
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
          if (!file) return;
          const local = localPhotoProblem(file);
          if (local) {
            toast.show({ tone: 'hata', title: local });
            return;
          }

          setPicked(file);
        }}
      />
      <button
        type="button"
        className={styles.photoButton}
        aria-label="Fotoğraf yükle"
        title={`Fotoğraf yükle · ${name}`}
        disabled={!version || busy}
        aria-busy={upload.isPending}
        onClick={() => input.current?.click()}
      >
        <Camera size={14} aria-hidden="true" />
      </button>
      {hasPhoto ? (
        <Button
          className={styles.photoRemove}
          variant="ghost"
          size="sm"
          aria-label="Fotoğrafı kaldır"
          title={`Fotoğrafı kaldır · ${name}`}
          icon={<Trash2 size={14} aria-hidden="true" />}
          loading={remove.isPending}
          loadingLabel="Kaldırılıyor…"
          disabled={!version || upload.isPending}
          onClick={() => void clear()}
        >
          Kaldır
        </Button>
      ) : null}
      <ImageCropModal
        file={picked}
        mode="photo"
        title="Fotoğrafı kırpın"
        tooSmallMessage={photoErrors.too_small}
        invalidMessage={photoErrors.invalid_format}
        onCancel={() => {
          setPicked(null);
        }}
        onCrop={(file) => {
          setPicked(null);
          void send(file);
        }}
      />
    </>
  );
}
