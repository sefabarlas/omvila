import { initials } from '@omvila/ui-web/format';
import { Button, useToast } from '@omvila/ui-web/panel';
import { Trash2, Upload } from 'lucide-react';
import { useRef, useState } from 'react';
import { useSession } from '@/app/session';
import { ImageCropModal } from '@/shared/crop/ImageCropModal';
import { useDeleteBrandLogo, useUploadBrandLogo } from './api';
import type { Brand } from './api';
import { describeSaveError } from './save-error';
import styles from './Settings.module.css';

// Sözleşme manageUploadBrandLogo (guvenlik-kvkk.md § Dosya yükleme); sunucu ayrıca denetler.
const logoMaxBytes = 2 * 1024 * 1024;
const logoAccept = '.png,.jpg,.jpeg,image/png,image/jpeg';
const logoTypes = new Set(['image/png', 'image/jpeg']);

const logoErrors = {
  invalid_format: 'Logo PNG veya JPG olmalı.',
  too_large: 'Logo en fazla 2 MB olabilir.',
  too_small: 'Logo en az 400 × 400 piksel olmalı.',
} satisfies Record<string, string>;

function localProblem(file: File): string | null {
  if (file.type !== '' && !logoTypes.has(file.type)) return logoErrors.invalid_format;
  return file.size > logoMaxBytes ? logoErrors.too_large : null;
}

interface BrandLogoFieldProps {
  brand: Brand;
  /** 412: başka biri kaydetti; sayfa "Kayıt çakışması" şeridini gösterir. */
  onConflict: () => void;
}

/**
 * Marka kartındaki logo satırı (salon-paneli/AyarlarIsletme; T-159): önizleme, açıklama ve eylemler.
 * Logo yokken "Logo yükle"; logo varken "Logoyu değiştir" ve "Kaldır". Seçilen dosya kare kırpılır (LogoKirp;
 * T-159 (7)): geniş logo sığdırılabilir, boş alan saydam; "Kaydet" yükler.
 */
export function BrandLogoField({ brand, onConflict }: BrandLogoFieldProps) {
  const { can } = useSession();
  const toast = useToast();
  const upload = useUploadBrandLogo();
  const remove = useDeleteBrandLogo();
  const input = useRef<HTMLInputElement>(null);
  const [problem, setProblem] = useState<string | null>(null);
  const [picked, setPicked] = useState<File | null>(null);
  // Açılmayan adres (silinmiş dosya, ağ) kırık resim yerine baş harfleri gösterir.
  const [brokenUrl, setBrokenUrl] = useState<string | null>(null);
  const showLogo = brand.logoUrl != null && brand.logoUrl !== brokenUrl;

  const send = async (file: File) => {
    const local = localProblem(file);
    setProblem(local);
    if (local) return;
    try {
      await upload.mutateAsync({ version: brand.version, file });
      toast.show({ tone: 'basari', title: 'Logo kaydedildi' });
    } catch (error) {
      handleFailure(error);
    }
  };

  const hasLogo = brand.logoUrl != null;

  const handleFailure = (error: unknown) => {
    const view = describeSaveError(error);
    if (view.conflict) {
      onConflict();
      return;
    }

    const code = view.fields.logo?.[0];
    setProblem(
      code ? ((logoErrors as Record<string, string>)[code] ?? view.message) : view.message,
    );
  };

  const clear = async () => {
    setProblem(null);
    try {
      await remove.mutateAsync({ version: brand.version });
      toast.show({ tone: 'basari', title: 'Logo kaldırıldı' });
    } catch (error) {
      handleFailure(error);
    }
  };

  return (
    <div className={styles.logoRow}>
      <span className={styles.logoPreview}>
        {showLogo ? (
          <img
            src={brand.logoUrl ?? undefined}
            alt="Logo"
            onError={() => {
              setBrokenUrl(brand.logoUrl ?? null);
            }}
          />
        ) : (
          <span aria-hidden="true">{initials(brand.name)}</span>
        )}
      </span>
      <div className={styles.logoText}>
        <strong>Logo</strong>
        <span className={styles.logoHint}>
          PNG veya JPG · en az 400 × 400 piksel · en fazla 2 MB. Rezervasyon sayfasında ve müşteri
          uygulamasında görünür. Logo yokken baş harfler ve yalnız Logo yükle görünür.
        </span>
        {problem ? (
          <span className={styles.fieldError} role="alert">
            {problem}
          </span>
        ) : null}
      </div>
      {can('settings.manage') ? (
        <>
          <input
            ref={input}
            type="file"
            accept={logoAccept}
            className={styles.visuallyHidden}
            aria-label="Logo dosyası"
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
          <div className={styles.logoActions}>
            <Button
              variant="secondary"
              icon={<Upload size={16} aria-hidden="true" />}
              loading={upload.isPending}
              loadingLabel="Yükleniyor…"
              disabled={remove.isPending}
              onClick={() => input.current?.click()}
            >
              {hasLogo ? 'Logoyu değiştir' : 'Logo yükle'}
            </Button>
            {hasLogo ? (
              <Button
                variant="ghost"
                icon={<Trash2 size={16} aria-hidden="true" />}
                loading={remove.isPending}
                loadingLabel="Kaldırılıyor…"
                disabled={upload.isPending}
                onClick={() => void clear()}
              >
                Kaldır
              </Button>
            ) : null}
          </div>
          <ImageCropModal
            file={picked}
            mode="logo"
            title="Logoyu kırpın"
            tooSmallMessage={logoErrors.too_small}
            invalidMessage={logoErrors.invalid_format}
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
    </div>
  );
}
