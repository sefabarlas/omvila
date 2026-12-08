import { Button } from '@omvila/ui-web/panel';
import { Link2, QrCode, Share2 } from 'lucide-react';
import {
  displayUrl,
  useCopyBookingLink,
  useDownloadQrCard,
  useDownloadStoryImage,
} from '@/shared/booking-link';
import styles from './Overview.module.css';

/**
 * salon-paneli/GenelBakisBos: ilk hafta bağlantı paylaşma kutusu. Kopyalamak kurulumun "bağlantıyı paylaşın" adımını
 * tamamlar (yalnız ayar yetkisi olan bildirir). "QR kartı indir" bağlantının QR masa kartını PNG indirir
 * (bildirim-dagitim/QrKart), "Hikâye görseli indir" Instagram hikâyesi görselini (bildirim-dagitim/Hikaye).
 */
export function ShareLinkCard({
  bookingUrl,
  setupComplete,
}: {
  bookingUrl: string;
  setupComplete: boolean;
}) {
  const copy = useCopyBookingLink();
  const qr = useDownloadQrCard();
  const story = useDownloadStoryImage();

  return (
    <section className={styles.share} aria-labelledby="paylas-baslik">
      <div>
        <p className={styles.shareLabel}>
          {setupComplete ? 'Kurulum tamam' : 'Rezervasyon bağlantınız'}
        </p>
        <h2 id="paylas-baslik" className={styles.shareTitle}>
          İlk online randevunuz için bağlantınızı paylaşın
        </h2>
        <p className={styles.shareText}>
          Müşterileriniz bu bağlantıdan uygulama indirmeden randevu alır. Randevular geldikçe bu
          ekran dolacak.
        </p>
      </div>
      <div className={styles.shareActions}>
        <div className={styles.link}>
          <Link2 size={18} aria-hidden="true" />
          <span className={styles.linkText}>{displayUrl(bookingUrl)}</span>
          <Button variant="primary" size="sm" onClick={() => void copy(bookingUrl)}>
            Kopyala
          </Button>
        </div>
        <div className={styles.shareKit}>
          <Button
            icon={<QrCode size={16} aria-hidden="true" />}
            loading={qr.pending}
            loadingLabel="Hazırlanıyor…"
            onClick={() => void qr.download(bookingUrl)}
          >
            QR kartı indir
          </Button>
          <Button
            icon={<Share2 size={16} aria-hidden="true" />}
            loading={story.pending}
            loadingLabel="Hazırlanıyor…"
            onClick={() => void story.download(bookingUrl)}
          >
            Hikâye görseli indir
          </Button>
        </div>
      </div>
    </section>
  );
}
