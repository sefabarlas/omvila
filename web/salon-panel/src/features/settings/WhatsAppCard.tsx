import { Badge } from '@omvila/ui-web/panel';
import type { ReactNode } from 'react';
import { SettingRow, SettingRows, SettingsCard } from './SettingsLayout';

/**
 * "WhatsApp" kartı (salon-paneli/AyarlarBildirim; T-176 (8) (a)). SMS kapalıyken salon WhatsApp'ı kapatamaz (ürün sahibi
 * kararı, 14.12.2026): rozet durur. SMS açıkken "Müşteri mesajlarını WhatsApp ile gönder" anahtarı (KARAR-GUNLUGU K3,
 * NotificationSettings.whatsAppEnabled) gelir; kapalıysa bütün müşteri mesajları SMS ile gider.
 */
export function WhatsAppCard({ smsEnabled, toggle }: { smsEnabled: boolean; toggle: ReactNode }) {
  return (
    <SettingsCard title="WhatsApp">
      <SettingRows>
        <SettingRow
          id="whatsapp-kanal"
          narrow
          title="Müşteri mesajlarını WhatsApp ile gönder"
          description={`Randevu ve kapora mesajları OMVILA'nın WhatsApp hesabından, Meta onaylı metinle gider; işletme adınız metindedir. ${
            smsEnabled
              ? "WhatsApp'a ulaşmayan mesaj ve SMS'i seçen müşterinin mesajları SMS ile gider. Kapatırsanız bütün mesajlar SMS ile gider."
              : 'SMS açılana kadar kapatılamaz.'
          }`}
        >
          {smsEnabled ? toggle : <Badge tone="marka">Açık</Badge>}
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
          title="Sıra yaklaştı"
          description={
            smsEnabled
              ? 'Bu mesaj yalnız SMS ile gider.'
              : 'Bu mesaj yalnız SMS ile gider; SMS açılana kadar gönderilmez.'
          }
        >
          <Badge>{smsEnabled ? 'Yalnız SMS' : 'Gönderilmiyor'}</Badge>
        </SettingRow>
      </SettingRows>
    </SettingsCard>
  );
}
