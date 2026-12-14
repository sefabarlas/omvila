import { describe, expect, it } from 'vitest';
import { alsoViaChannels, channelNames, codeSentText, resolveChannels, viaChannels } from './index';

// Kural: acik-sorular.md T-176 (8) (c), (d): metin açık kanala göre değişir.
const whatsApp = { whatsAppEnabled: true, smsEnabled: false };
const both = { whatsAppEnabled: true, smsEnabled: true };
const sms = { whatsAppEnabled: false, smsEnabled: true };

describe('kanal metinleri', () => {
  it.each([
    [whatsApp, "WhatsApp'tan", "WhatsApp'tan da", 'WhatsApp'],
    [
      both,
      "WhatsApp'tan, ulaşmazsa SMS ile",
      "WhatsApp'tan, ulaşmazsa SMS ile de",
      'WhatsApp veya SMS',
    ],
    [sms, 'SMS ile', 'SMS ile de', 'SMS'],
  ])('%o', (channels, via, also, names) => {
    expect(viaChannels(channels)).toBe(via);
    expect(alsoViaChannels(channels)).toBe(also);
    expect(channelNames(channels)).toBe(names);
  });

  it('kanal bilgisi yoksa SMS varsayılır', () => {
    expect(resolveChannels(undefined)).toEqual(sms);
  });

  it('kod metni kodun gittiği kanalı yazar', () => {
    const phoneMasked = '0532 *** ** 05';
    expect(codeSentText({ phoneMasked, channel: 'WhatsApp', smsFallback: false })).toBe(
      "0532 *** ** 05 numarasına WhatsApp'tan 6 haneli kod gönderdik.",
    );
    expect(codeSentText({ phoneMasked, channel: 'WhatsApp', smsFallback: true })).toBe(
      "0532 *** ** 05 numarasına WhatsApp'tan, ulaşmazsa SMS ile 6 haneli kod gönderdik.",
    );
    expect(codeSentText({ phoneMasked, channel: 'Sms' })).toBe(
      '0532 *** ** 05 numarasına SMS ile 6 haneli kod gönderdik.',
    );
    expect(codeSentText({ phoneMasked })).toBe('0532 *** ** 05 numarasına 6 haneli kod gönderdik.');
  });
});
