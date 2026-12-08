import { Button, TextField, useToast } from '@omvila/ui-web/panel';
import { CalendarPlus, Copy } from 'lucide-react';
import { useMemo, useState } from 'react';
import {
  buildSiteButtonHtml,
  defaultSiteButtonLabel,
  normalizeSiteButtonLabel,
  readSiteButtonColors,
  siteButtonLabelMax,
  siteButtonVariants,
} from '@/shared/site-button';
import type { SiteButtonColors, SiteButtonVariant } from '@/shared/site-button';
import { readLightTokens } from '@/shared/share-image';
import styles from './Settings.module.css';
import { SettingRow, SettingRows, SettingsCard } from './SettingsLayout';

/**
 * Ayarlar → Rezervasyon sayfası › "Sitenize randevu butonu" (salon-paneli/AyarlarRezervasyon, yol haritası C5).
 * Renk ve yazı yalnız kodu hazırlar, kaydedilmez; formun dışında durur ("Değişiklikleri kaydet" bunları kapsamaz).
 * Önizleme kodla aynı renkleri kullanır: açık tema tokenları, panel koyu temada olsa da.
 */
export function SiteButtonCard({ url }: { url: string }) {
  const toast = useToast();
  const [variant, setVariant] = useState<SiteButtonVariant>('petrol');
  const [label, setLabel] = useState(defaultSiteButtonLabel);
  // Açık tema değerleri temaya göre değişmez; bir kez okunur.
  const palette = useMemo(
    () =>
      Object.fromEntries(
        siteButtonVariants.map((option) => [option.value, readSiteButtonColors(option.value)]),
      ) as Record<SiteButtonVariant, SiteButtonColors>,
    [],
  );
  const colors = palette[variant];
  // Önizleme zemini de açık temada: buton salonun sitesinde açık zeminde görünür.
  const previewSurface = useMemo(
    () => readLightTokens({ surface: 'zemin-yukseltilmis' }).surface,
    [],
  );
  const html = buildSiteButtonHtml({ url, label, colors });

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(html);
      toast.show({ title: 'Kod kopyalandı' });
    } catch {
      toast.show({
        tone: 'hata',
        title: 'Kod kopyalanamadı',
        message: 'Kodu seçip elle kopyalayın.',
      });
    }
  };

  return (
    <SettingsCard
      title="Sitenize randevu butonu"
      description="Kodu web sitenize yapıştırın. Buton bu bağlantıyı yeni sekmede açar; çerez ve izleme kodu içermez."
    >
      <SettingRows>
        <SettingRow
          id="site-renk"
          narrow
          title="Renk"
          description="Sitenizin renklerine en yakın olanı seçin."
        >
          <fieldset className={styles.swatches} aria-describedby="site-renk-aciklama">
            <legend className={styles.visuallyHidden}>Buton rengi</legend>
            {siteButtonVariants.map((option) => (
              <label key={option.value} className={styles.siteSwatch}>
                <input
                  type="radio"
                  name="site-buton-renk"
                  className={styles.swatchInput}
                  value={option.value}
                  checked={variant === option.value}
                  aria-label={option.label}
                  onChange={() => {
                    setVariant(option.value);
                  }}
                />
                <span
                  className={styles.siteSwatchFill}
                  style={{ background: palette[option.value].background }}
                />
              </label>
            ))}
          </fieldset>
        </SettingRow>
        <SettingRow id="site-yazi" title="Buton yazısı" description="En çok 30 karakter.">
          <TextField
            label="Buton yazısı"
            hideLabel
            maxLength={siteButtonLabelMax}
            aria-describedby="site-yazi-aciklama"
            value={label}
            onChange={(event) => {
              setLabel(event.target.value);
            }}
          />
        </SettingRow>
      </SettingRows>
      <div className={styles.siteGrid}>
        <div>
          <p className={styles.siteLabel}>Önizleme</p>
          <div className={styles.sitePreview} style={{ background: previewSurface }}>
            <a
              href={url}
              target="_blank"
              rel="noopener"
              className={styles.siteButton}
              style={{ background: colors.background, color: colors.color }}
            >
              <CalendarPlus size={18} aria-hidden="true" />
              {normalizeSiteButtonLabel(label)}
            </a>
          </div>
        </div>
        <div className={styles.siteCode}>
          <div className={styles.siteCodeHead}>
            <p className={styles.siteLabel} id="site-kod-baslik">
              Kod
            </p>
            <Button
              size="sm"
              icon={<Copy size={16} aria-hidden="true" />}
              onClick={() => void copy()}
            >
              Kodu kopyala
            </Button>
          </div>
          <pre className={styles.siteCodeBox} aria-labelledby="site-kod-baslik">
            {html}
          </pre>
        </div>
      </div>
      <p className={styles.siteNote}>
        Renk ve yazı kodu hazırlamak içindir, kaydedilmez. Bağlantı adını değiştirirseniz kodu
        yeniden kopyalayın.
      </p>
    </SettingsCard>
  );
}
