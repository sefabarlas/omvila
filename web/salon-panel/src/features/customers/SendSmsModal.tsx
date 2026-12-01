import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatCount, formatTime } from '@omvila/ui-web/format';
import { Banner, Button, Modal, Skeleton, useToast } from '@omvila/ui-web/panel';
import { branchToday } from '@omvila/ui-web/time';
import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { useClock } from '@/app/clock';
import { defaultTimeZone } from '@/app/config';
import type { CustomerSummary } from './api';
import styles from './Customers.module.css';
import { instantLabel } from './labels';
import { customerSmsOptionsQuery, useSendCustomerSms } from './sms-api';
import type { CustomerSmsTemplate, CustomerSmsTemplateOption } from './sms-api';

const templateLabels: Record<CustomerSmsTemplate, string> = {
  AppointmentReminder: 'Randevu hatırlatma',
  AppointmentLink: 'Randevu bağlantısı',
  DepositReminder: 'Kapora hatırlatma',
};

/** Pasif şablonun nedeni (sözleşme CustomerSmsUnavailableReason); bilinmeyen değer genel metne düşer. */
export function unavailableText(option: CustomerSmsTemplateOption): string {
  switch (option.unavailableReason) {
    case 'NoEligibleAppointment':
      if (option.template === 'DepositReminder') {
        return 'Kapora bekleyen randevu yok';
      }

      return option.template === 'AppointmentReminder'
        ? 'Yaklaşan onaylı randevu yok'
        : 'Yaklaşan randevu yok';
    case 'DepositReminderAlreadySent':
      return 'Bu randevu için kapora hatırlatması gönderildi';
    case 'CustomerSmsUnavailable':
      return 'Numara yok veya randevu SMS’leri kapalı';
    case 'NotPermitted':
      return 'Bu işlem için yetkiniz yok';
    case 'SubscriptionReadOnly':
      return 'Aboneliğiniz salt okunur';
    default:
      return 'Şu an gönderilemez';
  }
}

/**
 * Müşteri kartı "SMS gönder" (T-140; ürün sahibi kararı: şablondan seçmeli, serbest metin yok). Tasarımda bu pencere
 * yok; tasarım sistemi Modal + Radio deseniyle yapıldı (tasarıma sonradan eklenecek). Şablon radyoları (pasifte neden),
 * seçili şablonun önizlemesi, harcanacak ve kalan kontör, "SMS'i gönder". Uygun randevuyu sunucu seçer.
 */
export function SendSmsModal({
  customer,
  onClose,
}: {
  customer: CustomerSummary;
  onClose: () => void;
}) {
  const api = useApi();
  const toast = useToast();
  const clock = useClock();
  const options = useQuery(customerSmsOptionsQuery(api, customer.id));
  const send = useSendCustomerSms(customer.id);
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [chosen, setChosen] = useState<CustomerSmsTemplate | null>(null);
  const data = options.data;
  const templates = data?.templates ?? [];
  const selected =
    templates.find((t) => t.template === chosen && t.available) ??
    templates.find((t) => t.available);
  const needed = selected?.credits ?? 1;
  const short = data !== undefined && selected !== undefined && data.creditBalance < needed;

  const submit = () => {
    if (!selected) {
      return;
    }

    send.mutate(
      {
        key,
        template: selected.template,
        ...(selected.appointmentId ? { appointmentId: selected.appointmentId } : {}),
      },
      {
        onSuccess: (result) => {
          const zone = selected.timeZone ?? defaultTimeZone;
          toast.show({
            tone: 'basari',
            title: result.deferredUntilUtc
              ? `SMS sessiz saat nedeniyle ${formatTime(result.deferredUntilUtc, zone)}’de gönderilecek`
              : 'SMS gönderildi',
          });
          onClose();
        },
      },
    );
  };

  return (
    <Modal
      open
      title="SMS gönder"
      description={`${customer.fullName} için bir şablon seçin.`}
      onClose={onClose}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            disabled={!selected || short}
            loading={send.isPending}
            loadingLabel="Gönderiliyor…"
            onClick={submit}
          >
            SMS’i gönder
          </Button>
        </>
      }
    >
      <div className={styles.dialogBody}>
        {options.isPending ? (
          <Skeleton variant="block" height="180px" />
        ) : options.isError ? (
          <Banner tone="hata" title="Şablonlar yüklenemedi">
            {errorMessage(options.error instanceof ApiProblem ? options.error.code : undefined)}
          </Banner>
        ) : (
          <>
            <fieldset className={styles.smsTemplates}>
              <legend className={styles.smsLegend}>Şablon</legend>
              {templates.map((option) => {
                const zone = option.timeZone ?? defaultTimeZone;
                const hint = option.available
                  ? [
                      option.appointmentStartUtc
                        ? `${instantLabel(option.appointmentStartUtc, branchToday(clock, zone), zone)} randevusu`
                        : null,
                      option.deferredUntilUtc
                        ? `sessiz saat: ${formatTime(option.deferredUntilUtc, zone)}’de gider`
                        : null,
                    ]
                      .filter(Boolean)
                      .join(' · ')
                  : unavailableText(option);
                return (
                  <label
                    key={option.template}
                    className={[
                      styles.smsTemplate,
                      option.available ? '' : styles.smsTemplateDisabled,
                    ]
                      .filter(Boolean)
                      .join(' ')}
                  >
                    <input
                      type="radio"
                      name="sms-sablon"
                      value={option.template}
                      disabled={!option.available}
                      checked={selected?.template === option.template}
                      onChange={() => {
                        setChosen(option.template);
                      }}
                    />
                    <span>
                      {templateLabels[option.template]}
                      <small>{hint}</small>
                    </span>
                  </label>
                );
              })}
            </fieldset>
            {selected?.previewText ? (
              <div className={styles.smsPreview} aria-live="polite">
                <span className={styles.smsPreviewLabel}>Önizleme</span>
                <p>{selected.previewText}</p>
              </div>
            ) : (
              <p className={styles.muted}>Bu müşteriye şu an gönderilebilecek şablon yok.</p>
            )}
            <dl className={styles.rows}>
              {selected ? (
                <div className={styles.row}>
                  <dt>Harcanacak kontör</dt>
                  <dd>{formatCount(needed)}</dd>
                </div>
              ) : null}
              <div className={styles.row}>
                <dt>Kalan kontör</dt>
                <dd className={short ? styles.warnValue : undefined}>
                  {formatCount(options.data.creditBalance)}
                </dd>
              </div>
            </dl>
            {short ? (
              <Banner tone="uyari" title="Kontör az">
                SMS göndermek için kontör alın: Ayarlar → Bildirimler ve SMS.
              </Banner>
            ) : null}
          </>
        )}
        {send.isError ? (
          <Banner tone="hata" title="SMS gönderilemedi">
            {errorMessage(send.error instanceof ApiProblem ? send.error.code : undefined)}
          </Banner>
        ) : null}
      </div>
    </Modal>
  );
}
