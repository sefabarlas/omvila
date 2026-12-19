import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useState } from 'react';
import { describe, expect, it, vi } from 'vitest';
import { json } from '@/test/api-mock';
import { challengeFixture } from '@/test/booking-fixtures';
import { mockBooking } from '@/test/booking-mock';
import { DetailsStep, emptyDetails } from './DetailsStep';
import type { DetailsForm } from './DetailsStep';

// Kural: KARAR-GUNLUGU K3, acik-sorular.md T-176 (8)(c) — Telefon.png kanal kutusu: "SMS ile al" kodu ve randevu
// mesajlarını SMS'e çevirir; seçim kod isteğinde gider (PublicOtpRequest.channel).
const both = { whatsAppEnabled: true, smsEnabled: true };

function Harness({ onCodeSent }: { onCodeSent: () => void }) {
  const [form, setForm] = useState<DetailsForm>(emptyDetails);
  return (
    <DetailsStep
      brandName="Kuaför Defne"
      brandSlug="kuafor-defne"
      channels={both}
      branchId="sube"
      form={form}
      onFormChange={setForm}
      existingToken={null}
      onCodeSent={onCodeSent}
      onVerified={vi.fn()}
      summary={null}
    />
  );
}

describe('Bilgileriniz kanal seçimi', () => {
  it('"SMS ile al" metni değiştirir, geri alınabilir ve kod isteğinde gider', async () => {
    const calls = mockBooking({
      routes: [
        (request) =>
          request.url.endsWith('/otp/request')
            ? json(200, { status: 'CodeSent', challenge: { ...challengeFixture, channel: 'Sms' } })
            : undefined,
      ],
    });
    const onCodeSent = vi.fn();
    const user = userEvent.setup();
    render(<Harness onCodeSent={onCodeSent} />);
    const text = () => document.body.textContent.replace(/\s+/g, ' ');

    expect(text()).toContain("Doğrulama kodu ve randevu bildirimleri WhatsApp'tan gelir.");
    await user.click(screen.getByRole('button', { name: 'SMS ile al' }));
    expect(text()).toContain('Doğrulama kodu ve randevu bildirimleri SMS ile gelir.');
    await user.click(screen.getByRole('button', { name: 'WhatsApp ile al' }));
    expect(text()).toContain("bildirimleri WhatsApp'tan gelir.");
    await user.click(screen.getByRole('button', { name: 'SMS ile al' }));

    await user.type(screen.getByLabelText('Ad soyad'), 'Ayşe Yılmaz');
    await user.type(screen.getByLabelText('Telefon numaranız'), '532 123 45 67');
    await user.click(screen.getByRole('checkbox', { name: /Aydınlatma metnini/ }));
    await user.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));

    await vi.waitFor(() => {
      expect(onCodeSent).toHaveBeenCalled();
    });
    const otp = calls.filter((call) => call.path.endsWith('/otp/request')).at(-1);
    expect(otp?.body).toEqual({ phone: '+905321234567', branchId: 'sube', channel: 'Sms' });
  });

  it('WhatsApp seçiliyken kod isteğinde kanal gönderilmez', async () => {
    const calls = mockBooking();
    const user = userEvent.setup();
    render(<Harness onCodeSent={vi.fn()} />);

    await user.type(screen.getByLabelText('Ad soyad'), 'Ayşe Yılmaz');
    await user.type(screen.getByLabelText('Telefon numaranız'), '532 123 45 67');
    await user.click(screen.getByRole('checkbox', { name: /Aydınlatma metnini/ }));
    await user.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));

    await vi.waitFor(() => {
      expect(calls.some((call) => call.path.endsWith('/otp/request'))).toBe(true);
    });
    const otp = calls.filter((call) => call.path.endsWith('/otp/request')).at(-1);
    expect(otp?.body).toEqual({ phone: '+905321234567', branchId: 'sube' });
  });
});
