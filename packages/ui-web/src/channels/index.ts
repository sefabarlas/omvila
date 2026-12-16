// Mesajın hangi kanaldan gittiğini anan metinler (acik-sorular.md T-176 (8)). Kanal durumu sunucudan gelir (sözleşme
// MessageChannels); düğme ve başlıklar kanal anmaz, kanal yalnız açıklama satırındadır.
import type { components } from '@omvila/api-client-ts';

export type MessageChannels = components['schemas']['MessageChannels'];
type CodeChannel = Pick<
  components['schemas']['OtpChallengeResponse'],
  'phoneMasked' | 'channel' | 'smsFallback'
>;

/** Yanıtta kanal bilgisi yoksa (eski sunucu) yalnız SMS varsayılır. */
export function resolveChannels(channels: MessageChannels | undefined): MessageChannels {
  return channels ?? { whatsAppEnabled: false, smsEnabled: true };
}

/** "… WhatsApp'tan gider", "… WhatsApp'tan, ulaşmazsa SMS ile gider", "… SMS ile gider". */
export function viaChannels({ whatsAppEnabled, smsEnabled }: MessageChannels): string {
  if (!whatsAppEnabled) {
    return 'SMS ile';
  }

  return smsEnabled ? "WhatsApp'tan, ulaşmazsa SMS ile" : "WhatsApp'tan";
}

/** "Aynı bilgiler WhatsApp'tan da gider", "… SMS ile de gider". */
export function alsoViaChannels(channels: MessageChannels): string {
  return `${viaChannels(channels)} ${channels.smsEnabled || !channels.whatsAppEnabled ? 'de' : 'da'}`;
}

/** Kanal adı: "WhatsApp", "WhatsApp veya SMS", "SMS". */
export function channelNames({ whatsAppEnabled, smsEnabled }: MessageChannels): string {
  if (!whatsAppEnabled) {
    return 'SMS';
  }

  return smsEnabled ? 'WhatsApp veya SMS' : 'WhatsApp';
}

/** Kodun gittiği yol: "WhatsApp'tan", "WhatsApp'tan, ulaşmazsa SMS ile", "SMS ile"; sunucu söylemediyse null. */
export function codeVia({ channel, smsFallback }: CodeChannel): string | null {
  return channel
    ? viaChannels({
        whatsAppEnabled: channel === 'WhatsApp',
        smsEnabled: channel === 'Sms' || smsFallback === true,
      })
    : null;
}

/** "0532 *** ** 05 numarasına WhatsApp'tan 6 haneli kod gönderdik." */
export function codeSentText(challenge: CodeChannel): string {
  const via = codeVia(challenge);
  return `${challenge.phoneMasked} numarasına ${via ? `${via} ` : ''}6 haneli kod gönderdik.`;
}
