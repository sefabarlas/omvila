import { fixedClock } from '@omvila/ui-web/time';
import { render, screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { DetailsStep, emptyDetails } from '@/booking/steps/DetailsStep';
import { RequestStep } from '@/booking/steps/RequestStep';
import { CodeStep } from '@/booking/steps/CodeStep';
import { DepositTransfer } from '@/deposit/DepositTransfer';
import { WaitlistForm } from '@/waitlist/WaitlistForm';
import type { PublicAppointment } from '@/appointment/appointment-api';
import { appointmentFixture, challengeFixture, depositFixture, nowUtc } from './booking-fixtures';

type Channels = PublicAppointment['messageChannels'];
const whatsApp: Channels = { whatsAppEnabled: true, smsEnabled: false };
const both: Channels = { whatsAppEnabled: true, smsEnabled: true };
const sms: Channels = { whatsAppEnabled: false, smsEnabled: true };
const clock = fixedClock(nowUtc);
const text = () => document.body.textContent.replace(/\s+/g, ' ');

// Kural: acik-sorular.md T-176 (8): kanal adı yalnız açıklama satırında ve açık kanala göre yazılır.
describe('mesaj kanalına göre metinler', () => {
  it.each([
    [whatsApp, "WhatsApp'tan gelir."],
    [both, "WhatsApp'tan gelir."],
    [sms, 'SMS ile gelir.'],
    [undefined, 'SMS ile gelir.'],
  ])('bilgiler adımı %o', (channels, expected) => {
    render(
      <DetailsStep
        brandName="Kuaför Defne"
        brandSlug="kuafor-defne"
        channels={channels}
        branchId="sube"
        form={emptyDetails}
        onFormChange={vi.fn()}
        existingToken={null}
        onCodeSent={vi.fn()}
        onVerified={vi.fn()}
        summary={null}
      />,
    );
    expect(text()).toContain(`Doğrulama kodu ve randevu bildirimleri ${expected}`);
    expect(text().includes('Bildirimleri Kuaför Defne adına OMVILA gönderir.')).toBe(
      channels?.whatsAppEnabled === true,
    );
    // Kural: H-07 K3 — seçim yalnız WhatsApp ve SMS ikisi de açıkken.
    expect(screen.queryByRole('button', { name: 'SMS ile al' }) !== null).toBe(channels === both);
    expect(screen.getByRole('button', { name: 'Doğrulama kodu gönder' })).toBeTruthy();
  });

  it.each([
    [{ channel: 'WhatsApp', smsFallback: false } as const, "numarasına WhatsApp'tan 6 haneli"],
    [{ channel: 'Sms', smsFallback: false } as const, 'numarasına SMS ile 6 haneli'],
  ])('kod adımı %o', (sent, expected) => {
    render(
      <CodeStep
        branchId="sube"
        phone="+905321234567"
        challenge={{ ...challengeFixture, ...sent }}
        onVerified={vi.fn()}
        onNewChallenge={vi.fn()}
        onChangeNumber={vi.fn()}
      />,
    );
    expect(text()).toContain(`0532 *** ** 67 ${expected} bir kod gönderdik.`);
  });

  it.each([
    [whatsApp, "telefonunuza WhatsApp'tan haber vereceğiz."],
    [sms, 'telefonunuza SMS ile haber vereceğiz.'],
  ])('talep ekranı %o', (messageChannels, expected) => {
    render(
      <RequestStep
        appointment={appointmentFixture({ messageChannels })}
        phoneMasked=""
        showPrices
        clock={clock}
      />,
    );
    expect(text()).toContain(`Onaylandığında ${expected}`);
    expect(text()).toContain('İşletme onaylayınca haber vereceğiz');
  });

  it.each([
    [whatsApp, 'size WhatsApp mesajı gelir.', "Bu bilgiler WhatsApp'tan da gönderildi."],
    [sms, 'size SMS gelir.', 'Bu bilgiler SMS ile de gönderildi.'],
  ])('havale ekranı %o', (messageChannels, arrives, also) => {
    render(
      <DepositTransfer
        appointment={depositFixture('Awaiting', appointmentFixture({ messageChannels }))}
        clock={clock}
        headingLevel={2}
        onReported={vi.fn()}
        onStale={vi.fn()}
      />,
    );
    expect(text()).toContain(`İşletme havaleyi görünce onaylar, ${arrives}`);
    expect(text()).toContain(also);
  });

  it('bekleme listesi formu', () => {
    render(
      <WaitlistForm date="2026-11-26" staffName={null} channels={whatsApp} onJoin={vi.fn()} />,
    );
    expect(text()).toContain("Perşembe için yer açılırsa size WhatsApp'tan haber veririz.");
  });
});
