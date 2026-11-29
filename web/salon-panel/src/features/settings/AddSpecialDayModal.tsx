import { zodResolver } from '@hookform/resolvers/zod';
import { Button, Modal, Select, TextField, useToast } from '@omvila/ui-web/panel';
import { useForm, useWatch } from 'react-hook-form';
import { z } from 'zod';
import { useCreateOverride, useUpdateOverride } from './branch-api';
import type { WorkingHoursOverrideCreate } from './branch-api';
import type { OverrideGroup } from './hours';
import { describeSaveError } from './save-error';
import styles from './Settings.module.css';

const kinds = [
  { value: 'Closure', label: 'Kapalı' },
  { value: 'ShortDay', label: 'Özel saat' },
] as const;

const schema = z
  .object({
    kind: z.enum(['Closure', 'ShortDay']),
    fromDate: z.string().min(1, 'Tarih seçin.'),
    toDate: z.string(),
    start: z.string(),
    end: z.string(),
    note: z.string().trim().max(200, 'Not en fazla 200 karakter olabilir.'),
  })
  .superRefine((values, ctx) => {
    if (values.toDate !== '' && values.toDate < values.fromDate) {
      ctx.addIssue({
        code: 'custom',
        path: ['toDate'],
        message: 'Bitiş tarihi başlangıçtan önce olamaz.',
      });
    }

    if (values.kind === 'ShortDay') {
      if (values.start === '' || values.end === '') {
        ctx.addIssue({
          code: 'custom',
          path: ['end'],
          message: 'Başlangıç ve bitiş saatini girin.',
        });
      } else if (values.end <= values.start) {
        ctx.addIssue({
          code: 'custom',
          path: ['end'],
          message: 'Bitiş saati başlangıçtan sonra olmalı.',
        });
      }
    }
  });

type FormValues = z.infer<typeof schema>;

const emptyValues: FormValues = {
  kind: 'Closure',
  fromDate: '',
  toDate: '',
  start: '',
  end: '',
  note: '',
};

/** Düzenlenen satırın formdaki karşılığı: kapalı gün "Kapalı", açık gün "Özel saat". */
function valuesOf(group: OverrideGroup): FormValues {
  const { override } = group;
  const interval = override.intervals?.[0];
  return {
    kind: override.isClosed ? 'Closure' : 'ShortDay',
    fromDate: group.fromDate,
    toDate: group.dayCount > 1 ? group.toDate : '',
    start: override.isClosed ? '' : (interval?.start ?? ''),
    end: override.isClosed ? '' : (interval?.end ?? ''),
    note: override.note ?? '',
  };
}

/**
 * Gönderilecek tür. Formda iki seçenek var; düzenlenen satırın türü yeni durumla uyumluysa korunur
 * (Resmi tatil açık veya kapalı olabilir, Ek açılış yalnız açık).
 */
function kindOf(values: FormValues, editing?: OverrideGroup): WorkingHoursOverrideCreate['kind'] {
  const original = editing?.override.kind;
  if (original === 'Holiday') {
    return 'Holiday';
  }

  if (original === 'ExtraOpening' && values.kind === 'ShortDay') {
    return 'ExtraOpening';
  }

  return values.kind;
}

export interface AddSpecialDayModalProps {
  branchId: string;
  branchName: string;
  today: string;
  /** Verilirse "Özel günü düzenle": form satırın değerleriyle açılır. */
  editing?: OverrideGroup;
  onClose: () => void;
}

/**
 * Özel gün ekle veya düzenle: kapalı gün (tek veya çok günlü, "Ramazan Bayramı · 3 gün") ya da o gün için özel saat (kısa gün).
 * "Yalnızca bu gün için aç" takvimde (Dilim 2, TakvimKapali). Açıkken bağlanır; her açılışta form boştur.
 */
export function AddSpecialDayModal({
  branchId,
  branchName,
  today,
  editing,
  onClose,
}: AddSpecialDayModalProps) {
  const toast = useToast();
  const create = useCreateOverride(branchId);
  const update = useUpdateOverride(branchId);
  const pending = create.isPending || update.isPending;
  const form = useForm<FormValues>({
    resolver: zodResolver(schema),
    defaultValues: editing ? valuesOf(editing) : emptyValues,
  });
  // Çok günlü açık satır düzenlenirken bitiş tarihi de gösterilir; yoksa aralık tek güne inerdi.
  const showToDate = (kind: FormValues['kind']) =>
    kind === 'Closure' || (editing !== undefined && editing.dayCount > 1);
  const kind = useWatch({ control: form.control, name: 'kind' });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    const closed = values.kind === 'Closure';
    const body: WorkingHoursOverrideCreate = {
      fromDate: values.fromDate,
      ...(showToDate(values.kind) && values.toDate !== '' && values.toDate !== values.fromDate
        ? { toDate: values.toDate }
        : {}),
      kind: kindOf(values, editing),
      isClosed: closed,
      intervals: closed ? [] : [{ start: values.start, end: values.end }],
      note: values.note === '' ? null : values.note,
    };
    try {
      if (editing) {
        await update.mutateAsync({ previousIds: editing.ids, body });
        toast.show({ tone: 'basari', title: 'Özel gün güncellendi' });
      } else {
        await create.mutateAsync(body);
        toast.show({ tone: 'basari', title: 'Özel gün eklendi' });
      }

      onClose();
    } catch (error) {
      toast.show({ tone: 'hata', title: describeSaveError(error).message });
    }
  });

  return (
    <Modal
      open
      onClose={onClose}
      title={editing ? 'Özel günü düzenle' : 'Özel gün ekle'}
      description={`${branchName} şubesi`}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            type="submit"
            form="ozel-gun"
            loading={pending}
            loadingLabel={editing ? 'Kaydediliyor…' : 'Ekleniyor…'}
          >
            {editing ? 'Özel günü kaydet' : 'Özel günü ekle'}
          </Button>
        </>
      }
    >
      <form id="ozel-gun" className={styles.grid} noValidate onSubmit={(e) => void onSubmit(e)}>
        <Select className={styles.full} label="Tür" options={kinds} {...form.register('kind')} />
        <TextField
          label={showToDate(kind) ? 'Başlangıç tarihi' : 'Tarih'}
          type="date"
          min={today}
          error={errors.fromDate?.message}
          {...form.register('fromDate')}
        />
        {showToDate(kind) ? (
          <TextField
            label="Bitiş tarihi"
            type="date"
            min={today}
            hint="Tek günse boş bırakın."
            error={errors.toDate?.message}
            {...form.register('toDate')}
          />
        ) : null}
        {kind === 'Closure' ? null : (
          <div className={styles.interval}>
            <TextField
              className={styles.timeField}
              label="Açılış"
              type="time"
              {...form.register('start')}
            />
            <TextField
              className={styles.timeField}
              label="Kapanış"
              type="time"
              error={errors.end?.message}
              {...form.register('end')}
            />
          </div>
        )}
        <TextField
          className={styles.full}
          label="Not"
          placeholder="Ramazan Bayramı"
          maxLength={200}
          hint="Listede ve takvimde görünür."
          error={errors.note?.message}
          {...form.register('note')}
        />
      </form>
    </Modal>
  );
}
