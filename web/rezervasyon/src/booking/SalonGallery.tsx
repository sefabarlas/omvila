import type { PublicBrand } from '@/lib/brand';
import styles from './SalonGallery.module.css';

interface SalonGalleryProps {
  photos: NonNullable<PublicBrand['gallery']>;
}

/**
 * Salon kartının altındaki fotoğraf şeridi (rezervasyon-sayfasi/Sube, Main; T-165 (6)): yatay kaydırılır, 4:3
 * kutucuklar. Keşif değil, yalnız bu salonun fotoğrafları (kural 2). Galeri boşsa hiç çizilmez.
 */
export function SalonGallery({ photos }: SalonGalleryProps) {
  if (photos.length === 0) return null;
  const total = String(photos.length);
  return (
    <section className={styles.gallery} aria-label="İşletmenin fotoğrafları">
      <ul className={styles.strip}>
        {photos.map((photo, index) => (
          <li key={photo.id} className={styles.item}>
            {/* Sunucu fotoğrafı zaten ≤ 1024 px yeniden kodlar; boyut verildiği için yerleşim kaymaz. */}
            <img
              src={photo.url}
              alt={`İşletme fotoğrafı ${String(index + 1)} / ${total}`}
              width={168}
              height={126}
              loading={index < 2 ? 'eager' : 'lazy'}
              decoding="async"
              className={styles.image}
            />
          </li>
        ))}
      </ul>
    </section>
  );
}
