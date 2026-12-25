import { zodResolver } from '@hookform/resolvers/zod';
import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { Banner, Button, Modal, TextArea, useToast } from '@omvila/ui-web/panel';
import { branchToday } from '@omvila/ui-web/time';
import { useState } from 'react';
import type { ReactNode } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { useClock } from '@/app/clock';
import { platformTimeZone } from '@/app/config';
import { useChangeStatus } from './api';
import type { StatusChange } from './api';
import styles from './Brands.module.css';
import type { BrandDetail } from './labels';
import { reopenImpactText, suspendedForText, suspendImpactText } from './suspension';

const longText = (name: string) =>
  z
    .string()
    .trim()
    .min(3, `${name} en az 3 harfle yazın.`)
    .max(300, 'En fazla 300 karakter yazılabilir.');

const reopenSchema = z.object({ reason: longText('Nedeni') });
const suspendSchema = z.object({
  notice: z.enum(['given', 'urgent'], { error: 'Bildirim durumunu seçin.' }),
  messageToBrand: longText('Notu'),
  reason: longText('Nedeni'),
});

interface ModalProps {
  brand: BrandDetail;
  onClose: () => void;
  onRefresh: () => void;
}

type Failure = 'conflict' | { text: string };

/** Gönderim ve hata durumu iki pencerede ortaktır: 412 "Kayıt çakışması" + Yenile, diğerleri şeritte. */
function useSubmitStatus(brand: BrandDetail, onClose: () => void) {
  const change = useChangeStatus(brand);
  const toast = useToast();
  const [failure, setFailure] = useState<Failure | null>(null);
  const submit = async (body: StatusChange, title: string, message: string) => {
    setFailure(null);
    try {
      await change.mutateAsync(body);
      toast.show({ tone: 'basari', title, message });
      onClose();
    } catch (problem) {
      const api = problem instanceof ApiProblem ? problem : undefined;
      const stale = api?.status === 412 || api?.code === 'invalid_state_transition';
      setFailure(stale ? 'conflict' : { text: errorMessage(api?.code) });
    }
  };

  return { failure, setFailure, submit };
}

/** "Markayı askıya al" (PMarkaDetayAskiyaAl): bildirim seçimi önceden işaretli gelmez, üç alan da zorunludur. */
export function SuspendBrandModal({ brand, onClose, onRefresh }: ModalProps) {
  const { failure, setFailure, submit } = useSubmitStatus(brand, onClose);
  const form = useForm<z.infer<typeof suspendSchema>>({
    resolver: zodResolver(suspendSchema),
    defaultValues: { messageToBrand: '', reason: '' },
  });
  const { errors, isSubmitting } = form.formState;
  return (
    <StatusModal
      size="lg"
      formId="askiya-al"
      title="Markayı askıya al"
      description={`${brand.name} · ${brand.owner.fullName}`}
      onClose={onClose}
      onSubmit={form.handleSubmit(({ notice, messageToBrand, reason }) =>
        submit(
          { status: 'Suspended', reason, messageToBrand, noticeGiven: notice === 'given' },
          'Marka askıya alındı',
          `${brand.name} için panel ve online rezervasyon kapandı.`,
        ),
      )}
      action={
        <Button
          variant="danger"
          type="submit"
          form="askiya-al"
          loading={isSubmitting}
          loadingLabel="Askıya alınıyor…"
        >
          Askıya al
        </Button>
      }
    >
      <FailureBanner
        failure={failure}
        title="Marka askıya alınamadı."
        onRefresh={() => {
          setFailure(null);
          onRefresh();
        }}
      />
      <Banner
        tone="uyari"
        title="Panel ve OMVILA İşletme hemen kapanır, yeni online randevu alınmaz."
      >
        {suspendImpactText(brand.suspensionImpact)}
      </Banner>
      <fieldset
        className={styles.radios}
        aria-describedby={errors.notice ? 'bildirim-hata' : undefined}
      >
        <legend>Bildirim</legend>
        <Choice
          label="Önceden bildirildi"
          description="Salon telefonla veya e-postayla uyarıldı."
          input={<input type="radio" value="given" {...form.register('notice')} />}
        />
        <Choice
          label="Acil durum"
          description="Beklemek müşterilere veya OMVILA’ya zarar verir."
          input={<input type="radio" value="urgent" {...form.register('notice')} />}
        />
        {errors.notice ? (
          <p id="bildirim-hata" className={styles.radioError}>
            {errors.notice.message}
          </p>
        ) : null}
      </fieldset>
      <TextArea
        label="Salona yazılacak not"
        rows={2}
        hint={
          brand.hasBrandEmail === false
            ? 'İşletme e-postası kayıtlı değil: e-posta gitmez, not yalnız kapanan panelde görünür. Sahibi telefonla arayın.'
            : 'Sahibe e-postayla gider ve kapanan panelde görünür.'
        }
        error={errors.messageToBrand?.message}
        {...form.register('messageToBrand')}
      />
      <TextArea
        label="İç neden"
        rows={2}
        hint="Denetim kaydına yazılır; salon görmez."
        error={errors.reason?.message}
        {...form.register('reason')}
      />
    </StatusModal>
  );
}

/** "Markayı yeniden aç" (PMarkaDetayYenidenAc). */
export function ReopenBrandModal({ brand, onClose, onRefresh }: ModalProps) {
  const { failure, setFailure, submit } = useSubmitStatus(brand, onClose);
  const today = branchToday(useClock(), platformTimeZone);
  const form = useForm<z.infer<typeof reopenSchema>>({
    resolver: zodResolver(reopenSchema),
    defaultValues: { reason: '' },
  });
  const since = brand.suspension
    ? ` · ${suspendedForText(brand.suspension.suspendedUtc, today)}`
    : '';
  return (
    <StatusModal
      size="md"
      formId="yeniden-ac"
      title="Markayı yeniden aç"
      description={`${brand.name}${since}`}
      onClose={onClose}
      onSubmit={form.handleSubmit(({ reason }) =>
        submit({ status: 'Active', reason }, 'Marka yeniden açıldı', `${brand.name} paneli açık.`),
      )}
      action={
        <Button
          variant="primary"
          type="submit"
          form="yeniden-ac"
          loading={form.formState.isSubmitting}
          loadingLabel="Açılıyor…"
        >
          Yeniden aç
        </Button>
      }
    >
      <FailureBanner
        failure={failure}
        title="Marka açılamadı."
        onRefresh={() => {
          setFailure(null);
          onRefresh();
        }}
      />
      <Banner tone="bilgi" title="Panel ve online rezervasyon hemen açılır.">
        {reopenImpactText(brand)}
      </Banner>
      <TextArea
        label="İç neden"
        rows={2}
        hint="Denetim kaydına yazılır; salon görmez."
        error={form.formState.errors.reason?.message}
        {...form.register('reason')}
      />
    </StatusModal>
  );
}

function StatusModal({
  size,
  formId,
  title,
  description,
  action,
  onClose,
  onSubmit,
  children,
}: {
  size: 'md' | 'lg';
  formId: string;
  title: string;
  description: string;
  action: ReactNode;
  onClose: () => void;
  onSubmit: () => Promise<void>;
  children: ReactNode;
}) {
  return (
    <Modal
      open
      size={size}
      onClose={onClose}
      title={title}
      description={description}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          {action}
        </>
      }
    >
      <form
        id={formId}
        className={styles.form}
        noValidate
        onSubmit={(event) => {
          event.preventDefault();
          void onSubmit();
        }}
      >
        {children}
      </form>
    </Modal>
  );
}

function FailureBanner({
  failure,
  title,
  onRefresh,
}: {
  failure: Failure | null;
  title: string;
  onRefresh: () => void;
}) {
  if (failure === null) {
    return null;
  }

  if (failure !== 'conflict') {
    return (
      <Banner tone="hata" title={title}>
        {failure.text}
      </Banner>
    );
  }

  return (
    <Banner
      tone="uyari"
      title="Kayıt çakışması."
      action={
        <Button size="sm" onClick={onRefresh}>
          Yenile
        </Button>
      }
    >
      Marka başka biri tarafından değiştirildi. Güncel bilgilerle yeniden deneyin.
    </Banner>
  );
}

function Choice({
  label,
  description,
  input,
}: {
  label: string;
  description: string;
  input: ReactNode;
}) {
  return (
    <label className={styles.radio}>
      {input}
      <span>
        {label}
        <small>{description}</small>
      </span>
    </label>
  );
}
