import { Badge } from '@omvila/ui-web/panel';
import { SettingRow, SettingRows, SettingsCard } from './SettingsLayout';

/**
 * "WhatsApp" kartı (salon-paneli/AyarlarBildirim; T-176 (8) (a)). SMS kapalıyken salon WhatsApp'ı kapatamaz (ürün sahibi
 * kararı, 14.12.2026). SMS açılınca gelecek salon anahtarı sözleşmede henüz yok; o zamana kadar rozet durur.
 */
export function WhatsAppCard({ smsEnabled }: { smsEnabled: boolean }) {
  return (
    <SettingsCard title="WhatsApp">
      <SettingRows>
        <SettingRow
          id="whatsapp-kanal"
          narrow
          title="Müşteri mesajları WhatsApp ile gider"
          description={`Randevu ve kapora mesajları OMVILA'nın WhatsApp hesabından, Meta onaylı metinle gider; işletme adınız metindedir. ${
            smsEnabled
              ? "WhatsApp'a ulaşmayan mesaj SMS ile gider."
              : 'SMS açılana kadar kapatılamaz.'
          }`}
        >
          <Badge tone="marka">Açık</Badge>
        </SettingRow>
        <SettingRow
          id="whatsapp-kontor"
          narrow
          title="Kontör"
          description="Her WhatsApp mesajı 1 kontör düşer. Teslim edilmeyen mesajın kontörü iade edilir."
        >
          <Badge>1 mesaj · 1 kontör</Badge>
        </SettingRow>
        <SettingRow
          id="yalniz-sms"
          narrow
          title="Değerlendirme daveti, sıra yaklaştı"
          description={
            smsEnabled
              ? 'Bu mesajlar yalnız SMS ile gider.'
              : 'Bu mesajlar yalnız SMS ile gider; SMS açılana kadar gönderilmez.'
          }
        >
          <Badge>{smsEnabled ? 'Yalnız SMS' : 'Gönderilmiyor'}</Badge>
        </SettingRow>
      </SettingRows>
    </SettingsCard>
  );
}
