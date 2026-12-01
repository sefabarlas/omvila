import { act, cleanup, render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { LoadError } from './LoadError';

// Durumlar.png § Bağlantı yok: çevrimdışıyken bilgi tonu, yenile ikonu, "İnternet bağlantısı yok."; bağlantı
// gelince kendiliğinden yeniden dener. Çevrimiçiyken genel yükleme hatası.
function setOnline(value: boolean) {
  vi.spyOn(window.navigator, 'onLine', 'get').mockReturnValue(value);
}

afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
});

describe('LoadError', () => {
  it('çevrimiçiyken genel yükleme hatası (hata tonu) ve "Tekrar dene"', async () => {
    setOnline(true);
    const onRetry = vi.fn();
    render(<LoadError title="Bilgiler yüklenemedi." onRetry={onRetry} />);

    const alert = screen.getByRole('alert');
    expect(alert.className).toContain('hata');
    expect(alert.textContent).toContain('Bilgiler yüklenemedi.');
    await userEvent.click(screen.getByRole('button', { name: 'Tekrar dene' }));
    expect(onRetry).toHaveBeenCalledTimes(1);
  });

  it('çevrimdışıyken "Bağlantı yok" deseni (bilgi tonu)', () => {
    setOnline(false);
    render(<LoadError title="Bilgiler yüklenemedi." onRetry={vi.fn()} />);

    const status = screen.getByRole('status');
    expect(status.className).toContain('bilgi');
    expect(status.textContent).toContain('İnternet bağlantısı yok.');
    expect(status.textContent).toContain('İnternet bağlantınızı kontrol edip tekrar deneyin.');
    expect(screen.queryByText('Bilgiler yüklenemedi.')).toBeNull();
  });

  it('bağlantı gelince kendiliğinden yeniden dener', () => {
    setOnline(false);
    const onRetry = vi.fn();
    render(<LoadError title="Bilgiler yüklenemedi." onRetry={onRetry} />);
    expect(onRetry).not.toHaveBeenCalled();

    setOnline(true);
    act(() => {
      window.dispatchEvent(new Event('online'));
    });
    expect(onRetry).toHaveBeenCalledTimes(1);
  });

  it('bağlantı giderse desen "Bağlantı yok"a döner', () => {
    setOnline(true);
    render(<LoadError title="Bilgiler yüklenemedi." onRetry={vi.fn()} />);

    setOnline(false);
    act(() => {
      window.dispatchEvent(new Event('offline'));
    });
    expect(screen.getByRole('status').textContent).toContain('İnternet bağlantısı yok.');
  });
});
