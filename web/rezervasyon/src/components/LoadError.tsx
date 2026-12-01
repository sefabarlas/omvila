import { BookingButton } from '@omvila/ui-web/booking';
import { RefreshCw, WifiOff } from 'lucide-react';
import { useEffect, useRef } from 'react';
import { useOnline } from '@/lib/online';
import { StateBanner } from './StateBanner';

interface LoadErrorProps {
  /** Çevrimiçiyken yazılan başlık ("Bilgiler yüklenemedi."). */
  title: string;
  onRetry: () => void;
}

/**
 * Okuma hatası. Çevrimdışıyken "Bağlantı yok" deseni (Durumlar.png: bilgi tonu, yenile ikonu; açıklama müşteri
 * uygulamasının aynı deseninden) ve bağlantı gelince kendiliğinden yeniden dener; değilse genel yükleme hatası.
 */
export function LoadError({ title, onRetry }: LoadErrorProps) {
  const online = useOnline();
  const wentOffline = useRef(!online);

  useEffect(() => {
    if (!online) {
      wentOffline.current = true;
      return;
    }
    if (wentOffline.current) {
      wentOffline.current = false;
      onRetry();
    }
  }, [online, onRetry]);

  const retry = (
    <BookingButton variant="secondary" size="sm" onClick={onRetry}>
      Tekrar dene
    </BookingButton>
  );
  if (!online) {
    return (
      <StateBanner
        tone="bilgi"
        icon={<RefreshCw size={20} />}
        title="İnternet bağlantısı yok."
        description="İnternet bağlantınızı kontrol edip tekrar deneyin."
      >
        {retry}
      </StateBanner>
    );
  }
  return (
    <StateBanner
      tone="hata"
      icon={<WifiOff size={20} />}
      title={title}
      description="Bağlantınızı kontrol edip tekrar deneyin."
    >
      {retry}
    </StateBanner>
  );
}
