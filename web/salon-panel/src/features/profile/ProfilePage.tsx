import { zodResolver } from '@hookform/resolvers/zod';
import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatPhone, initials, normalizePersonName, personNameError } from '@omvila/ui-web/format';
import { Button, TextField, useToast } from '@omvila/ui-web/panel';
import { useSuspenseQuery } from '@tanstack/react-query';
import { Camera, Check, Upload } from 'lucide-react';
import { useRef, useState } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { useApi } from '@/app/api-context';
import { ConflictBanner } from '@/shared/ConflictBanner';
import { Page } from '@/shared/Page';
import { personNameMessages } from '@/shared/person-name';
import { ImageCropModal } from '@/shared/crop/ImageCropModal';
import {
  localPhotoProblem,
  photoAccept,
  photoErrors,
  photoProblemMessage,
} from '@/shared/photo-upload';
import { myProfileQuery, useUpdateMyProfile, useUploadMyPhoto } from './api';
import type { MyProfile, MyProfileUpdate } from './api';
import styles from './Profile.module.css';

const formId = 'profilim';

const schema = z.object({
  fullName: z.string().superRefine((value, context) => {
    const error = personNameError(value);
    if (error) context.addIssue({ code: 'custom', message: personNameMessages[error] });
  }),
  title: z.string().trim().max(60, 'Unvan en fazla 60 karakter olabilir.'),
});

type FormValues = z.infer<typeof schema>;

function toForm(profile: MyProfile): FormValues {
  return { fullName: profile.fullName, title: profile.title ?? '' };
}

/**
 * Profilim (salon-paneli/Profilim; T-160): kişinin kendi fotoğrafı ve adı. Unvan yalnız staff.manage
 * (canEditTitle) ile düzenlenir; telefon giriş numarasıdır, buradan değişmez. Profil menüsünden açılır.
 */
export function ProfilePage() {
  const api = useApi();
  const toast = useToast();
  const query = useSuspenseQuery(myProfileQuery(api));
  const profile = query.data;
  const update = useUpdateMyProfile();
  const [conflict, setConflict] = useState(false);
  const form = useForm<FormValues>({
    resolver: zodResolver(schema),
    defaultValues: toForm(profile),
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    const body: MyProfileUpdate = { fullName: normalizePersonName(values.fullName) };
    if (profile.canEditTitle) body.title = values.title === '' ? null : values.title;
    try {
      const saved = await update.mutateAsync({ version: profile.version, body });
      form.reset(toForm(saved));
      setConflict(false);
      toast.show({ tone: 'basari', title: 'Değişiklikler kaydedildi' });
    } catch (error) {
      if (error instanceof ApiProblem && error.status === 412) {
        setConflict(true);
        return;
      }

      const code = error instanceof ApiProblem ? error.errors.fullName?.[0] : undefined;
      if (code && code in personNameMessages) {
        form.setError('fullName', {
          message: personNameMessages[code as keyof typeof personNameMessages],
        });
        return;
      }

      toast.show({
        tone: 'hata',
        title: errorMessage(error instanceof ApiProblem ? error.code : undefined),
      });
    }
  });

  const reload = async () => {
    const fresh = await query.refetch();
    if (fresh.data) form.reset(toForm(fresh.data));
    setConflict(false);
  };

  return (
    <Page
      title="Profilim"
      context="Yalnız size ait bilgiler"
      action={
        <Button
          variant="primary"
          type="submit"
          form={formId}
          icon={<Check size={16} aria-hidden="true" />}
          loading={update.isPending}
          loadingLabel="Kaydediliyor…"
        >
          Değişiklikleri kaydet
        </Button>
      }
    >
      {conflict ? <ConflictBanner onReload={() => void reload()} /> : null}
      <div className={styles.sections}>
        <PhotoCard profile={profile} onConflict={() => void reload()} />
        <form id={formId} noValidate onSubmit={(e) => void onSubmit(e)}>
          <section className={styles.card} aria-label="Bilgiler">
            <div className={styles.cardHead}>
              <h2 className={styles.cardTitle}>Bilgiler</h2>
              <p className={styles.cardText}>
                Adınız takvimde, müşteri bildirimlerinde ve rezervasyon sayfasında görünür.
              </p>
            </div>
            <div className={styles.grid}>
              <TextField
                className={styles.full}
                label="Adınız soyadınız"
                autoComplete="name"
                error={errors.fullName?.message}
                {...form.register('fullName')}
              />
              <TextField
                label="Cep telefonu"
                value={formatPhone(profile.phone)}
                readOnly
                disabled
                hint="Giriş numaranız; buradan değişmez"
              />
              <TextField
                label="Unvan"
                maxLength={60}
                disabled={!profile.canEditTitle}
                hint="Personel rolünde salt okunur"
                error={errors.title?.message}
                {...form.register('title')}
              />
            </div>
          </section>
        </form>
      </div>
    </Page>
  );
}

/** Fotoğraf kartı: önizleme, köşede kamera ve "Fotoğraf yükle"; seçilen dosya kare kırpılır, "Kaydet" ile yüklenir. */
function PhotoCard({ profile, onConflict }: { profile: MyProfile; onConflict: () => void }) {
  const toast = useToast();
  const upload = useUploadMyPhoto();
  const input = useRef<HTMLInputElement>(null);
  const [problem, setProblem] = useState<string>();
  const [picked, setPicked] = useState<File | null>(null);
  // Açılmayan adres (silinmiş dosya, ağ) kırık resim yerine baş harfleri gösterir.
  const [brokenUrl, setBrokenUrl] = useState<string | null>(null);
  const showPhoto = profile.photoUrl != null && profile.photoUrl !== brokenUrl;

  const send = async (file: File) => {
    const local = localPhotoProblem(file);
    setProblem(local);
    if (local) return;
    try {
      await upload.mutateAsync({ profile, file });
      toast.show({ tone: 'basari', title: 'Fotoğraf kaydedildi' });
    } catch (error) {
      if (error instanceof ApiProblem && error.status === 412) {
        onConflict();
        return;
      }

      setProblem(photoProblemMessage(error));
    }
  };

  const pick = () => input.current?.click();
  return (
    <section className={styles.card} aria-label="Fotoğraf">
      <h2 className={styles.cardTitle}>Fotoğraf</h2>
      <div className={styles.photoRow}>
        <span className={styles.photoFrame}>
          <span className={styles.photo}>
            {showPhoto ? (
              <img
                src={profile.photoUrl ?? undefined}
                alt="Fotoğrafınız"
                onError={() => {
                  setBrokenUrl(profile.photoUrl ?? null);
                }}
              />
            ) : (
              <span aria-hidden="true">{initials(profile.fullName)}</span>
            )}
          </span>
          <button
            type="button"
            className={styles.camera}
            aria-label="Fotoğraf seç"
            title="Fotoğraf yükle"
            disabled={upload.isPending}
            onClick={pick}
          >
            <Camera size={16} aria-hidden="true" />
          </button>
        </span>
        <div className={styles.photoText}>
          <span className={styles.cardText}>
            PNG veya JPG · en az 400 × 400 piksel · en fazla 2 MB. Takvimde, rezervasyon sayfasında
            ve uygulamada görünür; fotoğraf yoksa baş harfleriniz görünür.
          </span>
          {problem ? (
            <span className={styles.fieldError} role="alert">
              {problem}
            </span>
          ) : null}
          <input
            ref={input}
            type="file"
            accept={photoAccept}
            className={styles.visuallyHidden}
            aria-label="Fotoğraf dosyası"
            tabIndex={-1}
            onChange={(event) => {
              const file = event.target.files?.[0];
              event.target.value = '';
              if (!file) return;
              const local = localPhotoProblem(file);
              setProblem(local);
              if (!local) setPicked(file);
            }}
          />
          <div>
            <Button
              variant="secondary"
              icon={<Upload size={16} aria-hidden="true" />}
              loading={upload.isPending}
              loadingLabel="Yükleniyor…"
              onClick={pick}
            >
              Fotoğraf yükle
            </Button>
          </div>
        </div>
      </div>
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
    </section>
  );
}
