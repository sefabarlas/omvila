import { Button, IconButton, useToast } from '@omvila/ui-web/panel';
import { ChevronLeft, ChevronRight, Trash2, Upload } from 'lucide-react';
import { useRef, useState } from 'react';
import { useSession } from '@/app/session';
import { ImageCropModal } from '@/shared/crop/ImageCropModal';
import { useAddGalleryPhoto, useDeleteGalleryPhoto, useReorderGallery } from './api';
import type { Brand } from './api';
import { SettingsCard } from './SettingsLayout';
import { describeSaveError } from './save-error';
import styles from './Settings.module.css';

// Sözleşme manageAddBrandGalleryPhoto ve sureler-ve-ayarlar.md GalleryMaxPhotos (T-165); sunucu ayrıca denetler.
const galleryMaxPhotos = 10;
const photoMaxBytes = 2 * 1024 * 1024;
const photoAccept = '.png,.jpg,.jpeg,image/png,image/jpeg';
const photoTypes = new Set(['image/png', 'image/jpeg']);
const galleryAspect = 4 / 3;

const photoErrors = {
  invalid_format: 'Fotoğraf PNG veya JPG olmalı.',
  too_large: 'Fotoğraf en fazla 2 MB olabilir.',
  too_small: 'Kırpılan alanın kısa kenarı en az 400 piksel olmalı.',
  limit_reached: `En fazla ${String(galleryMaxPhotos)} fotoğraf eklenebilir.`,
  required: 'Fotoğraf seçin.',
  invalid: 'Sıra kaydedilemedi. Sayfayı yenileyin.',
} satisfies Record<string, string>;

function localProblem(file: File): string | null {
  if (file.type !== '' && !photoTypes.has(file.type)) return photoErrors.invalid_format;
  return file.size > photoMaxBytes ? photoErrors.too_large : null;
}

interface BrandGalleryFieldProps {
  brand: Brand;
  /** 412: başka biri kaydetti; sayfa "Kayıt çakışması" şeridini gösterir. */
  onConflict: () => void;
}

/**
 * Galeri kartı (salon-paneli/AyarlarIsletme; T-165): sayaç, "Fotoğraf ekle", 4:3 kutucuklar, sola/sağa taşı ve kaldır.
 * Seçilen dosya 4:3 kırpılır (GaleriKirp) ve hemen yüklenir; her işlem markanın sürümüyle (If-Match) gider.
 */
export function BrandGalleryField({ brand, onConflict }: BrandGalleryFieldProps) {
  const { can } = useSession();
  const toast = useToast();
  const add = useAddGalleryPhoto();
  const reorder = useReorderGallery();
  const remove = useDeleteGalleryPhoto();
  const input = useRef<HTMLInputElement>(null);
  const [problem, setProblem] = useState<string | null>(null);
  const [picked, setPicked] = useState<File | null>(null);
  const photos = brand.gallery ?? [];
  const full = photos.length >= galleryMaxPhotos;
  const manage = can('settings.manage');
  const busy = add.isPending || reorder.isPending || remove.isPending;

  const handleFailure = (error: unknown) => {
    const view = describeSaveError(error);
    if (view.conflict) {
      onConflict();
      return;
    }

    const code = view.fields.photo?.[0] ?? view.fields.photoIds?.[0];
    setProblem(
      code ? ((photoErrors as Record<string, string>)[code] ?? view.message) : view.message,
    );
  };

  const send = async (file: File) => {
    const local = localProblem(file);
    setProblem(local);
    if (local) return;
    try {
      await add.mutateAsync({ version: brand.version, file });
      toast.show({ tone: 'basari', title: 'Fotoğraf eklendi' });
    } catch (error) {
      handleFailure(error);
    }
  };

  const move = async (index: number, offset: -1 | 1) => {
    const ids = photos.map((photo) => photo.id);
    const target = index + offset;
    const current = ids[index];
    const other = ids[target];
    if (current === undefined || other === undefined) return;
    ids[index] = other;
    ids[target] = current;
    setProblem(null);
    try {
      await reorder.mutateAsync({ version: brand.version, photoIds: ids });
    } catch (error) {
      handleFailure(error);
    }
  };

  const drop = async (photoId: string) => {
    setProblem(null);
    try {
      await remove.mutateAsync({ version: brand.version, photoId });
      toast.show({ tone: 'basari', title: 'Fotoğraf kaldırıldı' });
    } catch (error) {
      handleFailure(error);
    }
  };

  const aside = (
    <div className={styles.galleryAside}>
      <span className={styles.logoHint}>
        {photos.length} / {galleryMaxPhotos} fotoğraf
      </span>
      {manage ? (
        <Button
          variant="secondary"
          icon={<Upload size={16} aria-hidden="true" />}
          loading={add.isPending}
          loadingLabel="Yükleniyor…"
          disabled={full || reorder.isPending || remove.isPending}
          onClick={() => input.current?.click()}
        >
          Fotoğraf ekle
        </Button>
      ) : null}
    </div>
  );

  return (
    <SettingsCard
      title="Galeri"
      description={`Rezervasyon sayfasında işletme kartında görünür. PNG veya JPG · en fazla 2 MB · en fazla ${String(galleryMaxPhotos)} fotoğraf · 4:3 kırpılır. Kişilerin yüzü görünen fotoğraflar için onaylarını alın.`}
      aside={aside}
    >
      {problem ? (
        <span className={styles.fieldError} role="alert">
          {problem}
        </span>
      ) : null}
      {photos.length === 0 ? (
        <div className={styles.galleryEmpty}>
          <strong>Henüz fotoğraf yok</strong>
          <span className={styles.logoHint}>
            İşletmenizin ve işlerinizin fotoğraflarını ekleyin.
          </span>
        </div>
      ) : (
        <ul className={styles.galleryGrid} aria-label="Galeri fotoğrafları">
          {photos.map((photo, index) => (
            <li key={photo.id} className={styles.galleryItem}>
              <img
                src={photo.url}
                alt={`Galeri fotoğrafı ${String(index + 1)} / ${String(photos.length)}`}
                className={styles.galleryImage}
              />
              <div className={styles.galleryItemBar}>
                <span className={styles.galleryIndex}>{index + 1}</span>
                {manage ? (
                  <span className={styles.galleryItemActions}>
                    <IconButton
                      size="sm"
                      label="Sola taşı"
                      icon={<ChevronLeft size={16} aria-hidden="true" />}
                      disabled={index === 0 || busy}
                      onClick={() => void move(index, -1)}
                    />
                    <IconButton
                      size="sm"
                      label="Sağa taşı"
                      icon={<ChevronRight size={16} aria-hidden="true" />}
                      disabled={index === photos.length - 1 || busy}
                      onClick={() => void move(index, 1)}
                    />
                    <IconButton
                      size="sm"
                      label="Fotoğrafı kaldır"
                      icon={<Trash2 size={16} aria-hidden="true" />}
                      disabled={busy}
                      onClick={() => void drop(photo.id)}
                    />
                  </span>
                ) : null}
              </div>
            </li>
          ))}
        </ul>
      )}
      {manage ? (
        <>
          <input
            ref={input}
            type="file"
            accept={photoAccept}
            className={styles.visuallyHidden}
            aria-label="Galeri fotoğrafı dosyası"
            tabIndex={-1}
            onChange={(event) => {
              const file = event.target.files?.[0];
              event.target.value = '';
              if (!file) return;
              const local = localProblem(file);
              setProblem(local);
              if (!local) setPicked(file);
            }}
          />
          <ImageCropModal
            file={picked}
            mode="photo"
            aspect={galleryAspect}
            title="Fotoğrafı kırpın"
            hint="4:3 kırpılır, rezervasyon sayfasında bu oranla görünür. Kırpılan alanın kısa kenarı en az 400 piksel olmalı."
            fileName="galeri"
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
      ) : null}
    </SettingsCard>
  );
}
