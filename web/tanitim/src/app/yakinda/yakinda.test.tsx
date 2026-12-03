import { fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { ApiProblem } from '@omvila/api-client-ts';
import Page from './page';

const create = vi.hoisted(() => vi.fn<(email: string, consent: boolean) => Promise<void>>());
vi.mock('@/lib/api', () => ({ createLaunchNotification: create }));

// Kural: Yakinda.png, YakindaTamam.png; sözleşme publicCreateLaunchNotification; T-153 (3), (7).
describe('Yakında yayında', () => {
  beforeEach(() => {
    create.mockReset();
  });

  function form() {
    render(<Page />);
    return {
      email: screen.getByLabelText('E-posta adresiniz'),
      consent: screen.getByRole('checkbox', {
        name: "OMVILA'nın açılış duyurusunu e-postayla almak istiyorum.",
      }),
      submit: screen.getByRole('button', { name: 'Haber al' }),
    };
  }

  it('menüsüz üst bar, durum, başlık, üç madde ve sade alt bilgi; KVKK bağlantısı', () => {
    form();
    expect(screen.queryByRole('navigation')).toBeNull();
    expect(screen.getByText('Yakında yayında')).toBeTruthy();
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Saatiniz boş kalmasın');
    expect(screen.getAllByRole('listitem')).toHaveLength(3);
    expect(
      screen.getByRole('link', { name: 'KVKK aydınlatma metninde' }).getAttribute('href'),
    ).toMatch(/^\/yasal\/kvkk\/?$/);
    const footer = screen.getByRole('contentinfo');
    expect(footer.textContent).toContain('Her randevu tek yerde.');
    expect(within(footer).getByRole('group', { name: 'Tema' })).toBeTruthy();
  });

  it('boş adres ve işaretsiz onay istemcide durur, istek gitmez', () => {
    const { submit } = form();
    fireEvent.click(submit);
    expect(screen.getByText('E-posta adresinizi yazın.')).toBeTruthy();
    expect(screen.getByText('Devam etmek için onay kutusunu işaretleyin.')).toBeTruthy();
    expect(create).not.toHaveBeenCalled();
  });

  it('geçersiz adres: "E-posta adresini kontrol edin."', () => {
    const { email, consent, submit } = form();
    fireEvent.change(email, { target: { value: 'defne@ornek' } });
    fireEvent.click(consent);
    fireEvent.click(submit);
    expect(screen.getByText('E-posta adresini kontrol edin.')).toBeTruthy();
    expect(email.getAttribute('aria-invalid')).toBe('true');
    expect(create).not.toHaveBeenCalled();
  });

  it('geçerli kayıt: kırpılmış adresle gönderilir, "Kaydınız alındı" gösterilir', async () => {
    create.mockResolvedValue(undefined);
    const { email, consent, submit } = form();
    fireEvent.change(email, { target: { value: '  defne@ornek.com ' } });
    fireEvent.click(consent);
    fireEvent.click(submit);
    await screen.findByText('Kaydınız alındı');
    expect(create).toHaveBeenCalledWith('defne@ornek.com', true);
    expect(screen.getByRole('status').textContent).toContain(
      'OMVILA açıldığında size e-posta göndereceğiz.',
    );
  });

  it('429: genel hata metni, form yerinde kalır', async () => {
    create.mockRejectedValue(new ApiProblem(429, { code: 'rate_limited' }));
    const { email, consent, submit } = form();
    fireEvent.change(email, { target: { value: 'defne@ornek.com' } });
    fireEvent.click(consent);
    fireEvent.click(submit);
    await waitFor(() => {
      expect(screen.getByRole('alert').textContent).toBe(
        'Çok fazla deneme yapıldı. Bir süre sonra yeniden deneyin.',
      );
    });
    expect(screen.getByRole('button', { name: 'Haber al' })).toBeTruthy();
  });

  it('ağ hatası: "Kaydınız alınamadı."', async () => {
    create.mockRejectedValue(new TypeError('Failed to fetch'));
    const { email, consent, submit } = form();
    fireEvent.change(email, { target: { value: 'defne@ornek.com' } });
    fireEvent.click(consent);
    fireEvent.click(submit);
    await waitFor(() => {
      expect(screen.getByRole('alert').textContent).toBe(
        'Kaydınız alınamadı. Biraz sonra yeniden deneyin.',
      );
    });
  });
});
