import type { MessageChannels } from '@omvila/ui-web/channels';
import { Button } from '@omvila/ui-web/panel';
import { formatCount } from '@omvila/ui-web/format';
import type { SmsOverview, SmsSender } from './notification-api';
import styles from './NotificationSettings.module.css';

/** Başvuru sürüyorsa durumu, yoksa SMS kapalıyken "SMS açılınca kullanılır". */
function senderDetail(sender: SmsSender, smsEnabled: boolean): string {
  if (!smsEnabled && (sender.status === 'Approved' || sender.status === 'None')) {
    return 'SMS açılınca kullanılır';
  }

  switch (sender.status) {
    case 'Approved':
      return 'operatör onaylı';
    case 'Pending':
      return `${sender.name ?? ''} için operatör onayı bekleniyor`;
    case 'Rejected':
      return `${sender.name ?? ''} onaylanmadı`;
    case 'None':
      return 'Salon adınızla göndermek için başvurun';
  }
}

/** "862 WhatsApp mesajı"; SMS de açıksa "862 SMS · 120 WhatsApp". */
function sentCount(
  { sentThisMonth }: SmsOverview,
  { whatsAppEnabled, smsEnabled }: MessageChannels,
) {
  const whatsApp = sentThisMonth.whatsAppCount ?? 0;
  if (!whatsAppEnabled) {
    return { count: sentThisMonth.smsCount, label: 'SMS' };
  }

  return smsEnabled
    ? { count: sentThisMonth.smsCount, label: `SMS · ${formatCount(whatsApp)} WhatsApp` }
    : { count: whatsApp, label: 'WhatsApp mesajı' };
}

export interface SmsSummaryProps {
  overview: SmsOverview;
  channels: MessageChannels;
  /** Gönderen adı başvurusu penceresini açar; başvuru beklerken yeni başvuru yapılamaz (409). */
  onRequestSender: () => void;
}

/** AyarlarBildirim üst kartları: kontör, bu ay gönderilen, gönderen adı. Sayılar sunucudan; tahmin yoksa alt satır yok. */
export function SmsSummary({ overview, channels, onRequestSender }: SmsSummaryProps) {
  const { sender, sentThisMonth } = overview;
  const sent = sentCount(overview, channels);
  return (
    <div className={styles.summary}>
      <section
        className={[styles.summaryCard, styles.summaryKum].join(' ')}
        aria-label="Mesaj kontörü"
      >
        <span className={styles.summaryLabel}>Mesaj kontörü</span>
        <span className={styles.summaryValue}>{formatCount(overview.creditBalance)}</span>
        {overview.estimatedDaysLeft !== null ? (
          <span className={styles.summarySub}>
            bu tempoyla ~{formatCount(overview.estimatedDaysLeft)} gün yeter
          </span>
        ) : null}
      </section>
      <section className={styles.summaryCard} aria-label="Bu ay gönderilen">
        <span className={styles.summaryLabel}>Bu ay gönderilen</span>
        <span className={styles.summaryValue}>{formatCount(sent.count)}</span>
        <span className={styles.summarySub}>
          {sent.label} · {formatCount(sentThisMonth.notificationCount)} bildirim
        </span>
      </section>
      <section className={styles.summaryCard} aria-label="Gönderen adı">
        <span className={styles.summaryLabel}>Gönderen adı</span>
        <span className={styles.summaryValue}>{sender.effectiveName}</span>
        <span className={styles.summarySub}>{senderDetail(sender, channels.smsEnabled)}</span>
        {sender.status === 'Rejected' && sender.rejectionReason ? (
          <span className={styles.summarySub}>{sender.rejectionReason}</span>
        ) : null}
        {sender.status === 'Pending' ? null : (
          <Button
            size="sm"
            variant="ghost"
            className={styles.summaryAction}
            onClick={onRequestSender}
          >
            {sender.status === 'Approved' ? 'Adı değiştir' : 'Başvur'}
          </Button>
        )}
      </section>
    </div>
  );
}
