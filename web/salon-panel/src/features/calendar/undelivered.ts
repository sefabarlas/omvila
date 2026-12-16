import type { components } from '@omvila/api-client-ts';

type AppointmentDetail = components['schemas']['AppointmentDetail'];

// Salonun mesaja verdiği ad (bildirimler.md § Müşteri olayları); bilinmeyen olayda "Son mesaj".
const messageNames: Record<string, string> = {
  'appointment.confirmed': 'Onay mesajı',
  'appointment.requested': 'Talep mesajı',
  'appointment.approved': 'Onay mesajı',
  'appointment.declined': 'İptal mesajı',
  'appointment.approval_expired': 'İptal mesajı',
  'appointment.rescheduled': 'Saat değişikliği mesajı',
  'appointment.cancelled_by_salon': 'İptal mesajı',
  'appointment.reminder': 'Hatırlatma',
  'deposit.received': 'Kapora onayı',
  'deposit.not_received': 'İptal mesajı',
};

/**
 * "Müşteriye ulaşılamadı" şeridinin metni (salon-paneli/RandevuPanelKapora; T-176 (8) (f)). Bitmiş ziyarette (Geldi,
 * Tamamlandı, Gelmedi) aramanın anlamı kalmadığından gösterilmez.
 */
export function undeliveredNotice(
  detail: Pick<AppointmentDetail, 'status' | 'undeliveredMessage'>,
): string | null {
  const message = detail.undeliveredMessage;
  if (!message || ['CheckedIn', 'Completed', 'NoShow'].includes(detail.status)) {
    return null;
  }

  if (message.autoCancelDisabled) {
    return 'Kapora isteği teslim edilmedi. Müşteriyi arayın; siz işlem yapana kadar randevu iptal olmaz.';
  }

  return `${messageNames[message.eventCode] ?? 'Son mesaj'} teslim edilmedi. Müşteriyi arayın.`;
}
