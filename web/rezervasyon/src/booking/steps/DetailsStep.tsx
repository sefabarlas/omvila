import { BookingButton } from '@omvila/ui-web/booking';
import { resolveChannels, viaChannels } from '@omvila/ui-web/channels';
import type { MessageChannels } from '@omvila/ui-web/channels';
import { parseMobilePhone } from '@omvila/ui-web/format';
import { ClockAlert } from 'lucide-react';
import { useState } from 'react';
import type { ReactNode, SyntheticEvent } from 'react';
import { StateBanner } from '@/components/StateBanner';
import { privacyNoticePath } from '@/lib/legal';
import { requestOtp } from '../booking-api';
import type { BookingToken, MessageChannel, OtpChallenge } from '../booking-api';
import { CheckboxField } from '../fields/CheckboxField';
import fieldStyles from '../fields/fields.module.css';
import { TextField } from '../fields/TextField';
import { fieldErrors, messageFor, metaNumber, problemCode, waitLabel } from '../problem';
import styles from './steps.module.css';

export interface DetailsForm {
  fullName: string;
  phone: string;
  note: string;
  privacy: boolean;
  marketing: boolean;
  /** Randevu mesajlarının kanalı (H-07 K3, "SMS ile al"); yalnız WhatsApp ve SMS ikisi de açıkken seçilir. */
  messageChannel: MessageChannel;
}

export const emptyDetails: DetailsForm = {
  fullName: '',
  phone: '',
  note: '',
  privacy: false,
  marketing: false,
  messageChannel: 'WhatsApp',
};

/** Müşteri kanal seçebilir mi: WhatsApp ve SMS ikisi de açık (salon anahtarı dahil, MessageChannels). */
export function canChooseChannel(channels: MessageChannels | undefined): boolean {
  return channels?.whatsAppEnabled === true && channels.smsEnabled;
}

type Errors = Partial<Record<'fullName' | 'phone' | 'privacy', string>>;

interface DetailsStepProps {
  brandName: string;
  /** Salonun bağlantı adı; aydınlatma metni bağlantısı (/{slug}/aydinlatma). */
  brandSlug: string;
  channels: MessageChannels | undefined;
  branchId: string;
  form: DetailsForm;
  onFormChange: (form: DetailsForm) => void;
  /** Bu oturumda aynı telefonla alınmış jeton varsa kod yeniden istenmez. */
  existingToken: (BookingToken & { phone: string }) | null;
  onCodeSent: (challenge: OtpChallenge, phone: string) => void;
  onVerified: (token: BookingToken, phone: string) => void;
  /** Özet kartı (Telefon.png üstü). */
  summary: ReactNode;
  /** Bekleme listesine katılım: salon notu ve kampanya izni sorulmaz (katılma gövdesinde yok). */
  waitlist?: boolean;
}

function validate(form: DetailsForm): Errors {
  const errors: Errors = {};
  if (form.fullName.trim().length < 2) errors.fullName = 'Adınızı ve soyadınızı yazın.';
  if (!parseMobilePhone(form.phone)) {
    errors.phone = 'Cep telefonu numaranızı 0532 123 45 67 biçiminde yazın.';
  }
  if (!form.privacy)
    errors.privacy = 'Devam etmek için aydınlatma metnini okuduğunuzu işaretleyin.';
  return errors;
}

/**
 * Bilgileriniz (Telefon.png): ad, telefon, not, aydınlatma metnini okudum ve anladım (zorunlu; onay değil, Kurul ilke
 * kararı 2026/347: bilgiler randevu sözleşmesi için işlenir) ve kampanya izni (açık rıza; isteğe bağlı,
 * varsayılan kapalı). Kod isteğinde güvenilir cihaz çerezi gider; aynı telefonsa kod adımı atlanır (kriter 9).
 * Kanal kutusu kodun ve bildirimlerin nereden geleceğini yazar; WhatsApp ve SMS ikisi de açıksa "SMS ile al" / "WhatsApp ile al"
 * seçimi sunar (H-07 K3). Seçim kod isteğine ve randevu oluştururken tercih kaydına gider.
 */
export function DetailsStep({
  brandName,
  brandSlug,
  channels,
  branchId,
  form,
  onFormChange,
  existingToken,
  onCodeSent,
  onVerified,
  summary,
  waitlist = false,
}: DetailsStepProps) {
  const openChannels = resolveChannels(channels);
  const choosable = canChooseChannel(openChannels);
  // Seçim varken kutu seçilen kanalı yazar (Telefon.png: "WhatsApp'tan gelir" / "SMS ile gelir"); SMS yedeği bağlantıda.
  const via = choosable
    ? form.messageChannel === 'Sms'
      ? 'SMS ile'
      : "WhatsApp'tan"
    : viaChannels(openChannels);
  const [errors, setErrors] = useState<Errors>({});
  const [failure, setFailure] = useState<unknown>(null);
  const [sending, setSending] = useState(false);

  const set = <K extends keyof DetailsForm>(key: K, value: DetailsForm[K]) => {
    onFormChange({ ...form, [key]: value });
    if (key in errors) setErrors({ ...errors, [key]: undefined });
  };

  const submit = async (event: SyntheticEvent) => {
    event.preventDefault();
    const found = validate(form);
    setErrors(found);
    setFailure(null);
    const phone = parseMobilePhone(form.phone);
    if (Object.values(found).some(Boolean) || !phone) return;
    if (existingToken?.phone === phone) {
      onVerified(existingToken, phone);
      return;
    }
    setSending(true);
    try {
      const result = await requestOtp(branchId, phone, choosable ? form.messageChannel : undefined);
      if (result.status === 'AlreadyVerified' && result.booking) {
        onVerified(result.booking, phone);
      } else if (result.challenge) {
        onCodeSent(result.challenge, phone);
      } else {
        setFailure(new Error('otp'));
      }
    } catch (error) {
      if (problemCode(error) === 'validation_failed' && fieldErrors(error).phone) {
        setErrors({
          phone: 'Bu numaraya kod gönderilemiyor. Cep telefonu numaranızı kontrol edin.',
        });
      } else {
        setFailure(error);
      }
    } finally {
      setSending(false);
    }
  };

  const limited = ['otp_attempts_exceeded', 'otp_resend_too_soon', 'rate_limited'].includes(
    problemCode(failure) ?? '',
  );
  const retry = metaNumber(failure, 'retryAfterSeconds');

  return (
    <form
      className={styles.stack}
      noValidate
      onSubmit={(event) => {
        void submit(event);
      }}
    >
      {summary}
      <TextField
        label="Ad soyad"
        name="name"
        autoComplete="name"
        placeholder="Ayşe Yılmaz"
        maxLength={120}
        value={form.fullName}
        error={errors.fullName}
        onChange={(event) => {
          set('fullName', event.target.value);
        }}
      />
      <TextField
        label="Telefon numaranız"
        name="tel"
        type="tel"
        inputMode="tel"
        autoComplete="tel-national"
        placeholder="532 123 45 67"
        prefix="+90"
        maxLength={20}
        value={form.phone}
        error={errors.phone}
        hint="Şifre veya üyelik gerekmez."
        onChange={(event) => {
          set('phone', event.target.value);
        }}
      />
      {/* WhatsApp mesajı OMVILA numarasından gelir; kimin adına gittiği önceden söylenir (T-176 (8)). */}
      <div className={styles.channelBox}>
        <p>
          Doğrulama kodu ve randevu bildirimleri {via} gelir.
          {openChannels.whatsAppEnabled
            ? ` Bildirimleri ${brandName} adına OMVILA gönderir.`
            : null}
        </p>
        {choosable ? (
          <button
            type="button"
            className={styles.channelSwitch}
            onClick={() => {
              set('messageChannel', form.messageChannel === 'Sms' ? 'WhatsApp' : 'Sms');
            }}
          >
            {form.messageChannel === 'Sms' ? 'WhatsApp ile al' : 'SMS ile al'}
          </button>
        ) : null}
      </div>
      {waitlist ? null : (
        <TextField
          label="İşletmeye notunuz (isteğe bağlı)"
          name="note"
          placeholder="Saçım omuz hizasında"
          maxLength={500}
          value={form.note}
          onChange={(event) => {
            set('note', event.target.value);
          }}
        />
      )}
      <CheckboxField
        checked={form.privacy}
        required
        error={errors.privacy}
        onCheckedChange={(checked) => {
          set('privacy', checked);
        }}
      >
        {/* Yeni sekme: yazılan bilgiler kaybolmasın. */}
        <a href={privacyNoticePath(brandSlug)} target="_blank" rel="noreferrer">
          Aydınlatma metnini
        </a>{' '}
        okudum ve anladım.
      </CheckboxField>
      {waitlist ? null : (
        <CheckboxField
          checked={form.marketing}
          onCheckedChange={(checked) => {
            set('marketing', checked);
          }}
        >
          {brandName} kampanyaları için SMS ve e-posta almak istiyorum.{' '}
          <span className={fieldStyles.optional}>(İsteğe bağlı)</span>
        </CheckboxField>
      )}
      {failure ? (
        limited ? (
          <StateBanner
            tone="hata"
            icon={<ClockAlert size={20} />}
            title="Çok fazla deneme yaptınız."
            description={`Güvenliğiniz için ${retry ? waitLabel(retry) : 'biraz'} sonra yeni kod isteyebilirsiniz.`}
          />
        ) : (
          <p className={styles.note} role="alert">
            {messageFor(failure)}
          </p>
        )
      ) : null}
      <BookingButton type="submit" block loading={sending} loadingLabel="Gönderiliyor…">
        Doğrulama kodu gönder
      </BookingButton>
    </form>
  );
}
