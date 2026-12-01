import { zodResolver } from '@hookform/resolvers/zod';
import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { Banner, Button, Modal, Select, Switch, TextField, useToast } from '@omvila/ui-web/panel';
import { daysBetween, localDateTimeToUtc } from '@omvila/ui-web/time';
import { useQuery } from '@tanstack/react-query';
import { useNavigate } from '@tanstack/react-router';
import { useState } from 'react';
import { useForm, useWatch } from 'react-hook-form';
import { z } from 'zod';
import { useApi } from '@/app/api-context';
import { useSession } from '@/app/session';
import { calendarQuery } from '@/features/calendar/api';
import type { CalendarAppointment } from '@/features/calendar/api';
import { useCreateTimeOff } from './api';
import type { StaffSummary } from './api';
import styles from './Staff.module.css';
import {
  affectedCalendarSearch,
  affectedTitle,
  branchScopeSentence,
  countAffected,
} from './time-off';
import type { TimeOffWindow } from './time-off';

/** Takvim sorgusunun en uzun aralığı (manageGetCalendar: en fazla 31 gün). */
const maxCalendarDays = 31;
const isDate = (value: string) => /^\d{4}-\d{2}-\d{2}$/.test(value);
const isTime = (value: string) => /^\d{2}:\d{2}$/.test(value);

const types = [
  { value: 'Leave', label: 'Yıllık izin' },
  { value: 'Sick', label: 'Hastalık' },
  { value: 'Training', label: 'Eğitim' },
  { value: 'Break', label: 'Mola' },
  { value: 'Other', label: 'Diğer' },
] as const;

const schema = z
  .object({
    staffId: z.string().min(1),
    type: z.enum(['Leave', 'Sick', 'Training', 'Break', 'Other']),
    fromDate: z.string().min(1, 'Başlangıç tarihini seçin.'),
    toDate: z.string(),
    allDay: z.boolean(),
    start: z.string(),
    end: z.string(),
    note: z.string().trim().max(200),
  })
  .superRefine((v, ctx) => {
    if (v.allDay && v.toDate !== '' && v.toDate < v.fromDate) {
      ctx.addIssue({
        code: 'custom',
        path: ['toDate'],
        message: 'Bitiş başlangıçtan önce olamaz.',
      });
    }

    if (!v.allDay && (v.start === '' || v.end === '' || v.end <= v.start)) {
      ctx.addIssue({
        code: 'custom',
        path: ['end'],
        message: 'Bitiş saati başlangıçtan sonra olmalı.',
      });
    }
  });

type FormValues = z.infer<typeof schema>;

/**
 * İzin veya tatil ekle (salon-paneli/IzinEkle, kabul kriteri 12). Randevular iptal edilmez. Kaydetmeden önce seçili
 * şubenin takviminden kişinin etkilenen randevuları sayılır: varsa uyarı ve "İzni kaydet ve randevulara bak" (kayıttan
 * sonra kişinin o haftasına gider). Başka şubede etkilenen randevu çıkarsa uyarı kayıttan sonra "Randevulara bak"
 * bağlantısıyla gelir (T-44 (8)). İzin bütün şubelerde geçerlidir. Saatli izin şubenin saat diliminden UTC'ye çevrilir.
 */
export function TimeOffModal({
  staff,
  initialStaffId,
  branchId,
  timeZone,
  today,
  onClose,
}: {
  staff: readonly StaffSummary[];
  initialStaffId: string;
  branchId: string;
  timeZone: string;
  today: string;
  onClose: () => void;
}) {
  const toast = useToast();
  const api = useApi();
  const navigate = useNavigate();
  const { session } = useSession();
  const create = useCreateTimeOff();
  const [saved, setSaved] = useState<readonly Pick<CalendarAppointment, 'startUtc'>[]>();
  const form = useForm<FormValues>({
    resolver: zodResolver(schema),
    defaultValues: {
      staffId: initialStaffId,
      type: 'Leave',
      fromDate: '',
      toDate: '',
      allDay: true,
      start: '',
      end: '',
      note: '',
    },
  });
  const { errors } = form.formState;
  const [allDay, staffId, fromDate, toDate, start, end] = useWatch({
    control: form.control,
    name: ['allDay', 'staffId', 'fromDate', 'toDate', 'start', 'end'],
  });
  const lastDate = allDay && toDate !== '' ? toDate : fromDate;
  const timeWindow: TimeOffWindow | undefined =
    !allDay && isDate(fromDate) && isTime(start) && isTime(end) && start < end
      ? {
          startUtc: localDateTimeToUtc(fromDate, start, timeZone),
          endUtc: localDateTimeToUtc(fromDate, end, timeZone),
        }
      : undefined;
  const range =
    isDate(fromDate) &&
    isDate(lastDate) &&
    daysBetween(fromDate, lastDate) >= 0 &&
    daysBetween(fromDate, lastDate) < maxCalendarDays &&
    (allDay || timeWindow !== undefined);
  const calendar = useQuery({
    ...calendarQuery(api, { branchId, from: fromDate, to: lastDate, staffId }),
    enabled: range,
  });
  const expected =
    range && calendar.data ? countAffected(calendar.data.appointments, staffId, timeWindow) : 0;
  const goToAppointments = (appointments: readonly Pick<CalendarAppointment, 'startUtc'>[]) => {
    onClose();
    void navigate({
      to: '/takvim',
      search: affectedCalendarSearch(appointments, staffId, timeZone, fromDate),
    });
  };

  const onSubmit = form.handleSubmit(async (v) => {
    try {
      const result = await create.mutateAsync({
        staffId: v.staffId,
        body: v.allDay
          ? {
              type: v.type,
              isAllDay: true,
              fromDate: v.fromDate,
              toDate: v.toDate === '' ? v.fromDate : v.toDate,
              note: v.note === '' ? null : v.note,
            }
          : {
              type: v.type,
              isAllDay: false,
              startUtc: localDateTimeToUtc(v.fromDate, v.start, timeZone),
              endUtc: localDateTimeToUtc(v.fromDate, v.end, timeZone),
              note: v.note === '' ? null : v.note,
            },
      });
      const affected = result.affectedAppointments;
      if (affected.length > 0 && expected === 0) {
        setSaved(affected);
        return;
      }

      toast.show({ tone: 'basari', title: 'İzin eklendi' });
      if (affected.length > 0) {
        goToAppointments(affected);
        return;
      }

      onClose();
    } catch (problem) {
      toast.show({
        tone: 'hata',
        title: errorMessage(problem instanceof ApiProblem ? problem.code : undefined),
      });
    }
  });

  const person = staff.find((s) => s.id === staffId);
  const name = person?.fullName ?? '';
  const scope = branchScopeSentence(session.branches.length);

  return (
    <Modal
      open
      onClose={onClose}
      title="İzin veya tatil ekle"
      footer={
        saved !== undefined ? (
          <>
            <Button onClick={onClose}>Kapat</Button>
            <Button
              variant="primary"
              onClick={() => {
                goToAppointments(saved);
              }}
            >
              Randevulara bak
            </Button>
          </>
        ) : (
          <>
            <Button onClick={onClose}>Vazgeç</Button>
            <Button
              variant="primary"
              type="submit"
              form="izin-ekle"
              loading={create.isPending}
              loadingLabel="Kaydediliyor…"
            >
              {expected > 0 ? 'İzni kaydet ve randevulara bak' : 'İzni kaydet'}
            </Button>
          </>
        )
      }
    >
      <form id="izin-ekle" className={styles.form} noValidate onSubmit={(e) => void onSubmit(e)}>
        <Select
          label="Personel"
          options={staff.map((s) => ({ value: s.id, label: s.displayName ?? s.fullName }))}
          {...form.register('staffId')}
        />
        <Select label="Tür" options={types} {...form.register('type')} />
        <TextField
          label={allDay ? 'Başlangıç' : 'Tarih'}
          type="date"
          min={today}
          error={errors.fromDate?.message}
          {...form.register('fromDate')}
        />
        {allDay ? (
          <TextField
            label="Bitiş"
            type="date"
            min={today}
            hint="Tek günse boş bırakın."
            error={errors.toDate?.message}
            {...form.register('toDate')}
          />
        ) : (
          <div className={styles.form}>
            <TextField label="Başlangıç saati" type="time" {...form.register('start')} />
            <TextField
              label="Bitiş saati"
              type="time"
              error={errors.end?.message}
              {...form.register('end')}
            />
          </div>
        )}
        <div className={styles.full}>
          <Switch label="Tüm gün" {...form.register('allDay')} />
        </div>
        <TextField
          className={styles.full}
          label="Not (isteğe bağlı)"
          maxLength={200}
          {...form.register('note')}
        />
        {saved !== undefined || expected > 0 ? (
          <div className={styles.full}>
            <Banner tone="uyari" title={affectedTitle(name, saved?.length ?? expected)}>
              {saved !== undefined
                ? 'İzin kaydedildi. Her randevuyu takvimden başka personele taşıyın veya müşteriyle iptal edin.'
                : 'İzni kaydettikten sonra her birini başka personele taşıyın veya müşteriyle iptal edin.'}
              {scope ? (
                <>
                  <br />
                  {scope}
                </>
              ) : null}
            </Banner>
          </div>
        ) : null}
      </form>
    </Modal>
  );
}
