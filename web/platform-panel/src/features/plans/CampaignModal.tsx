import { zodResolver } from '@hookform/resolvers/zod';
import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatCount } from '@omvila/ui-web/format';
import { Banner, Button, Modal, TextField, useToast } from '@omvila/ui-web/panel';
import { branchToday } from '@omvila/ui-web/time';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { useClock } from '@/app/clock';
import { platformTimeZone } from '@/app/config';
import { useSaveTrialCampaign } from './api';
import type { TrialCampaign, TrialCampaignList } from './api';
import { ConflictBanner } from './ConflictBanner';
import { parseCountField } from './labels';
import styles from './Plans.module.css';

const isoDate = /^\d{4}-\d{2}-\d{2}$/;

// Sözleşme sınırları (AdminTrialCampaignInput): ad 2–60, site metni 10–120. En az değer standart denemedir; en çok değeri
// sunucu bilir (Platform:TrialCampaignMaxDays, TrialCampaignMaxCredits) ve alan hatası olarak döner.
function schemaFor(today: string, minDays: number, minCredits: number) {
  const count = (min: number, unit: string) =>
    z
      .string()
      .refine(
        (v) => typeof parseCountField(v, min) === 'number',
        `En az ${formatCount(min)} ${unit} yazın.`,
      );
  return z
    .object({
      name: z
        .string()
        .trim()
        .min(2, 'Ad 2–60 karakter olmalı.')
        .max(60, 'Ad 2–60 karakter olmalı.'),
      startsOn: z
        .string()
        .regex(isoDate, 'Başlangıç tarihini seçin.')
        .refine((v) => v >= today, 'Başlangıç bugünden önce olamaz.'),
      endsOn: z.string().regex(isoDate, 'Son kayıt gününü seçin.'),
      trialDays: count(minDays, 'gün'),
      trialCredits: count(minCredits, 'SMS'),
      siteText: z
        .string()
        .trim()
        .min(10, 'Metin 10–120 karakter olmalı.')
        .max(120, 'Metin 10–120 karakter olmalı.'),
    })
    .refine((v) => v.endsOn >= v.startsOn, {
      path: ['endsOn'],
      error: 'Son gün başlangıçtan önce olamaz.',
    });
}

type Form = z.infer<ReturnType<typeof schemaFor>>;

const serverMessages: Record<keyof Form, string> = {
  name: 'Ad 2–60 karakter olmalı.',
  startsOn: 'Başlangıç bugünden önce olamaz.',
  endsOn: 'Son gün başlangıçtan önce olamaz.',
  trialDays: 'Bu süre izin verilen aralığın dışında.',
  trialCredits: 'Bu hediye izin verilen aralığın dışında.',
  siteText: 'Metin 10–120 karakter olmalı.',
};

/** PKampanyaEkle: kampanya ekleme ve planlanan kampanyayı düzenleme (adminCreateTrialCampaign, adminUpdateTrialCampaign). */
export function CampaignModal({
  list,
  campaign,
  onClose,
  onRefresh,
}: {
  list: TrialCampaignList;
  campaign: TrialCampaign | null;
  onClose: () => void;
  onRefresh: () => void;
}) {
  const toast = useToast();
  const today = branchToday(useClock(), platformTimeZone);
  const save = useSaveTrialCampaign();
  const minCredits = list.standardTrialCredits ?? 0;
  const form = useForm<Form>({
    resolver: zodResolver(schemaFor(today, list.standardTrialDays, minCredits)),
    defaultValues: {
      name: campaign?.name ?? '',
      startsOn: campaign?.startsOn ?? '',
      endsOn: campaign?.endsOn ?? '',
      trialDays: campaign ? String(campaign.trialDays) : '',
      trialCredits: campaign ? String(campaign.trialCredits) : '',
      siteText: campaign?.siteText ?? '',
    },
  });
  const { errors, isSubmitting } = form.formState;

  const submit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({
        campaign,
        body: {
          ...values,
          trialDays: parseCountField(values.trialDays, 1) ?? 0,
          trialCredits: parseCountField(values.trialCredits, 0) ?? 0,
        },
      });
      toast.show({ tone: 'basari', title: 'Kampanya kaydedildi' });
      onClose();
    } catch (problem) {
      const known = problem instanceof ApiProblem ? problem : undefined;
      if (known?.code === 'trial_campaign_overlap') {
        form.setError('startsOn', { message: errorMessage(known.code) });
        form.setError('endsOn', { message: errorMessage(known.code) });
        return;
      }
      const fields = (Object.keys(serverMessages) as (keyof Form)[]).filter(
        (field) => known?.errors[field],
      );
      for (const field of fields) form.setError(field, { message: serverMessages[field] });
      if (fields.length > 0) return;
      form.setError('root', {
        type: known?.status === 412 ? 'conflict' : 'server',
        message: errorMessage(known?.code),
      });
    }
  });

  return (
    <Modal
      open
      onClose={onClose}
      title={campaign ? 'Kampanyayı düzenle' : 'Kampanya ekle'}
      description="Yalnız bu tarihlerde kaydolan markalara uygulanır"
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            type="submit"
            form="kampanya"
            loading={isSubmitting}
            loadingLabel="Kaydediliyor…"
          >
            Kampanyayı kaydet
          </Button>
        </>
      }
    >
      <form
        id="kampanya"
        className={styles.campaignForm}
        onSubmit={(event) => void submit(event)}
        noValidate
      >
        {errors.root?.type === 'conflict' ? (
          <ConflictBanner onRefresh={onRefresh} onClose={onClose} />
        ) : errors.root?.message ? (
          <Banner tone="hata" title="Kampanya kaydedilemedi.">
            {errors.root.message}
          </Banner>
        ) : null}
        <TextField
          label="Kampanya adı"
          hint="Yalnız bu panelde görünür."
          error={errors.name?.message}
          {...form.register('name')}
        />
        <div className={styles.pair}>
          <TextField
            label="Başlangıç"
            type="date"
            min={today}
            error={errors.startsOn?.message}
            {...form.register('startsOn')}
          />
          <TextField
            label="Son kayıt günü"
            type="date"
            min={today}
            hint="Bu gün dahil."
            error={errors.endsOn?.message}
            {...form.register('endsOn')}
          />
          <TextField
            label="Deneme süresi (gün)"
            inputMode="numeric"
            hint={`Standart: ${formatCount(list.standardTrialDays)} gün`}
            error={errors.trialDays?.message}
            {...form.register('trialDays')}
          />
          <TextField
            label="Deneme hediyesi (SMS)"
            inputMode="numeric"
            hint={
              list.standardTrialCredits
                ? `Standart: ${formatCount(list.standardTrialCredits)} SMS`
                : undefined
            }
            error={errors.trialCredits?.message}
            {...form.register('trialCredits')}
          />
        </div>
        <TextField
          label="Sitede görünen metin"
          hint="Tanıtım sitesinde kampanya süresince görünür."
          error={errors.siteText?.message}
          {...form.register('siteText')}
        />
      </form>
    </Modal>
  );
}
