import { zodResolver } from '@hookform/resolvers/zod';
import { ApiProblem } from '@omvila/api-client-ts';
import { personelRenkleri } from '@omvila/design-tokens';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatPhone, parseMobilePhone } from '@omvila/ui-web/format';
import {
  Button,
  Checkbox,
  Drawer,
  Modal,
  Select,
  Switch,
  TextField,
  useToast,
} from '@omvila/ui-web/panel';
import { useState } from 'react';
import type { CSSProperties } from 'react';
import { useForm, useWatch } from 'react-hook-form';
import { z } from 'zod';
import { useSession } from '@/app/session';
import { useUpdateStaff } from './api';
import type { StaffDetail, StaffUpdate } from './api';
import { membershipLabel, roleLabel } from './labels';
import styles from './Staff.module.css';

const phoneMessage = 'Cep telefonu 10 haneli olmalı: 0538 274 19 05';
const percentMessage = 'Prim 0 ile 100 arasında olmalı.';

function percent(value: string): number | null {
  const n = Number(value.replace('%', '').replace(',', '.'));
  return value.trim() !== '' && Number.isFinite(n) && n >= 0 && n <= 100 ? n : null;
}

function schemaFor(hadPhone: boolean) {
  return z
    .object({
      fullName: z.string().trim().min(2, 'Ad soyad en az 2 karakter olmalı.').max(120),
      phone: z.string().trim(),
      title: z.string().trim().max(60),
      role: z.enum(['Staff', 'BranchManager']),
      calendarColor: z.string(),
      serviceCommission: z.string().trim(),
      saleCommission: z.string().trim(),
      isBookableOnline: z.boolean(),
      sendInvite: z.boolean(),
    })
    .superRefine((v, ctx) => {
      if (v.phone === '' && hadPhone) {
        ctx.addIssue({
          code: 'custom',
          path: ['phone'],
          message: 'Cep telefonu girin. Girişi kapatmak için personeli pasifleştirin.',
        });
      } else if (v.phone !== '' && parseMobilePhone(v.phone) === null) {
        ctx.addIssue({ code: 'custom', path: ['phone'], message: phoneMessage });
      }

      for (const field of ['serviceCommission', 'saleCommission'] as const) {
        if (percent(v[field]) === null) {
          ctx.addIssue({ code: 'custom', path: [field], message: percentMessage });
        }
      }
    });
}

type FormValues = z.infer<ReturnType<typeof schemaFor>>;

const roles = [
  { value: 'Staff', label: 'Personel' },
  { value: 'BranchManager', label: 'Şube müdürü' },
];

/**
 * Personeli düzenle (salon-paneli/PersonelDuzenle, #489): ad, telefon, unvan, rol, takvim rengi, prim, online ve
 * pasifleştirme. Telefon değişince eski numara giriş yapamaz, yeni numaraya davet gider (T-182); sahibin telefonu, rolü
 * ve etkinliği buradan değişmez. Rolü yalnız işletme sahibi değiştirir (şube müdürü yönetici atayamaz).
 */
export function EditStaffDrawer({
  staff,
  onClose,
  onDeactivated,
}: {
  staff: StaffDetail;
  onClose: () => void;
  onDeactivated: () => void;
}) {
  const toast = useToast();
  const { session, channels } = useSession();
  const update = useUpdateStaff();
  const [confirming, setConfirming] = useState(false);
  const isOwner = staff.role === 'Owner';
  const isSelf = staff.id === session.membership.staffId;
  const canChangeRole = !isOwner && session.membership.role === 'Owner';
  const canDeactivate = !isOwner && !isSelf;
  // Davet yalnız SMS'le gider; SMS açılana kadar gizli (T-176 (8) (g)).
  const canInvite = channels.smsEnabled;
  const initialPhone = staff.phone ? formatPhone(staff.phone) : '';
  const form = useForm<FormValues>({
    resolver: zodResolver(schemaFor(staff.phone != null)),
    defaultValues: {
      fullName: staff.fullName,
      phone: initialPhone,
      title: staff.title ?? '',
      role: staff.role === 'BranchManager' ? 'BranchManager' : 'Staff',
      calendarColor: staff.calendarColor,
      serviceCommission: String(staff.serviceCommissionPercent),
      saleCommission: String(staff.saleCommissionPercent),
      isBookableOnline: staff.isBookableOnline,
      sendInvite: true,
    },
  });
  const { errors } = form.formState;
  const phone = useWatch({ control: form.control, name: 'phone' });
  const nextPhone = parseMobilePhone(phone);
  const phoneChanged = nextPhone !== null && nextPhone !== (staff.phone ?? null);
  const status = membershipLabel(staff.membershipStatus);

  const save = async (body: StaffUpdate, done: () => void) => {
    try {
      await update.mutateAsync({ staffId: staff.id, version: staff.version, body });
      done();
    } catch (problem) {
      if (problem instanceof ApiProblem && problem.code === 'phone_already_exists') {
        form.setError('phone', { message: errorMessage(problem.code) });
        return;
      }

      if (problem instanceof ApiProblem && problem.errors.phone) {
        form.setError('phone', { message: phoneMessage });
        return;
      }

      toast.show({
        tone: 'hata',
        title: errorMessage(problem instanceof ApiProblem ? problem.code : undefined),
      });
    }
  };

  const onSubmit = form.handleSubmit((values) =>
    save(
      {
        fullName: values.fullName,
        title: values.title === '' ? null : values.title,
        calendarColor: values.calendarColor,
        serviceCommissionPercent: percent(values.serviceCommission) ?? 0,
        saleCommissionPercent: percent(values.saleCommission) ?? 0,
        isBookableOnline: values.isBookableOnline,
        ...(canChangeRole ? { role: values.role } : {}),
        ...(phoneChanged && nextPhone
          ? { phone: nextPhone, sendInvite: canInvite && values.sendInvite }
          : {}),
      },
      () => {
        toast.show({
          title: `${values.fullName} kaydedildi`,
          ...(phoneChanged && canInvite && values.sendInvite
            ? { message: "Yeni numaraya davet SMS'i sıraya alındı." }
            : {}),
        });
        onClose();
      },
    ),
  );

  const deactivate = () =>
    save({ isActive: false }, () => {
      toast.show({ title: `${staff.fullName} pasifleştirildi` });
      setConfirming(false);
      onDeactivated();
      onClose();
    });

  return (
    <Drawer
      open
      size="lg"
      onClose={onClose}
      title="Personeli düzenle"
      description={[staff.fullName, roleLabel(staff.role), status].filter(Boolean).join(' · ')}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            type="submit"
            form="personel-duzenle"
            loading={update.isPending && !confirming}
            loadingLabel="Kaydediliyor…"
          >
            Kaydet
          </Button>
        </>
      }
    >
      <form
        id="personel-duzenle"
        className={styles.form}
        noValidate
        onSubmit={(e) => void onSubmit(e)}
      >
        <TextField
          label="Ad soyad"
          error={errors.fullName?.message}
          {...form.register('fullName')}
        />
        <TextField
          label="Cep telefonu"
          type="tel"
          inputMode="tel"
          placeholder="0538 274 19 05"
          hint={
            isOwner
              ? 'İşletme sahibinin numarası buradan değişmez'
              : "OMVILA İşletme'ye bu numarayla girer"
          }
          disabled={isOwner}
          error={errors.phone?.message}
          {...form.register('phone')}
        />
        <TextField
          label="Unvan"
          placeholder="Renk uzmanı"
          maxLength={60}
          hint="Rezervasyon sayfasında görünür"
          {...form.register('title')}
        />
        {canChangeRole ? <Select label="Rol" options={roles} {...form.register('role')} /> : null}
        {phoneChanged && staff.phone ? (
          <div className={`${styles.full ?? ''} ${styles.phoneNotice ?? ''}`} role="status">
            <p className={styles.groupTitle}>Telefon değişiyor</p>
            <p className={styles.groupHint}>
              {formatPhone(staff.phone)} artık giriş yapamaz, açık oturumları kapanır.{' '}
              {staff.fullName} yeni numarayla giriş yaptığında hesabı açılır.
            </p>
            {canInvite ? (
              <Checkbox
                label="Davet SMS'i gönder"
                description="Yeni numaraya giriş bağlantısı gider"
                {...form.register('sendInvite')}
              />
            ) : null}
          </div>
        ) : null}
        {phoneChanged && !staff.phone && canInvite ? (
          <div className={styles.full}>
            <Checkbox
              label="Davet SMS'i gönder"
              description="Yeni numaraya giriş bağlantısı gider"
              {...form.register('sendInvite')}
            />
          </div>
        ) : null}
        <fieldset className={styles.group}>
          <legend className={styles.groupTitle}>Takvim rengi</legend>
          <p className={styles.groupHint}>Takvimde bu kişinin sütununu ve randevularını ayırır.</p>
          <div className={styles.swatches}>
            {personelRenkleri.map((color, index) => (
              <label
                key={color}
                className={styles.swatch}
                style={{ '--renk': color } as CSSProperties}
              >
                <input
                  type="radio"
                  className={styles.swatchInput}
                  value={color}
                  aria-label={`Renk ${String(index + 1)}`}
                  {...form.register('calendarColor')}
                />
              </label>
            ))}
          </div>
        </fieldset>
        <fieldset className={styles.group}>
          <legend className={styles.groupTitle}>Prim</legend>
          <p className={styles.groupHint}>
            Yeni tamamlanan randevulara ve satışlara uygulanır; geçmiş prim değişmez.
          </p>
          <div className={styles.form}>
            <TextField
              label="Hizmet primi"
              inputMode="decimal"
              prefix="%"
              error={errors.serviceCommission?.message}
              {...form.register('serviceCommission')}
            />
            <TextField
              label="Paket satışı primi"
              inputMode="decimal"
              prefix="%"
              error={errors.saleCommission?.message}
              {...form.register('saleCommission')}
            />
          </div>
        </fieldset>
        <div className={styles.full}>
          <Switch
            label="Online randevuya açık"
            description="Rezervasyon sayfasında personel olarak görünür"
            {...form.register('isBookableOnline')}
          />
        </div>
        {canDeactivate ? (
          <section
            className={`${styles.full ?? ''} ${styles.dangerZone ?? ''}`}
            aria-label="Personeli pasifleştir"
          >
            <p className={styles.groupTitle}>Personeli pasifleştir</p>
            <p className={styles.groupHint}>{deactivateText}</p>
            <div>
              <Button
                variant="danger"
                onClick={() => {
                  setConfirming(true);
                }}
              >
                Personeli pasifleştir
              </Button>
            </div>
          </section>
        ) : null}
      </form>
      {confirming ? (
        <Modal
          open
          onClose={() => {
            setConfirming(false);
          }}
          title={`${staff.fullName} pasifleştirilsin mi?`}
          description={deactivateText}
          footer={
            <>
              <Button
                onClick={() => {
                  setConfirming(false);
                }}
              >
                Vazgeç
              </Button>
              <Button
                variant="danger"
                loading={update.isPending}
                loadingLabel="Pasifleştiriliyor…"
                onClick={() => void deactivate()}
              >
                Pasifleştir
              </Button>
            </>
          }
        />
      ) : null}
    </Drawer>
  );
}

const deactivateText =
  'Uygulamaya giremez, rezervasyon sayfasında görünmez. Gelecek randevuları yerinde kalır; takvimden başka personele aktarın veya iptal edin.';
