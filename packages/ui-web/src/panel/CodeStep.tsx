import { ChevronLeft } from 'lucide-react';
import { useState } from 'react';
import type { SyntheticEvent } from 'react';
import { codeSentText } from '../channels';
import styles from './Auth.module.css';
import { describeAuthProblem, formatCountdown } from './authProblem';
import { Banner } from './Banner';
import { Button } from './Button';
import { Checkbox } from './Checkbox';
import { CodeInput } from './CodeInput';
import { useCountdown } from './useCountdown';

/** Doğrulama kodu isteğinin yanıtı (OtpChallengeResponse; salon ve platform girişi). */
export interface OtpChallenge {
  otpId: string;
  phoneMasked: string;
  resendAfterSeconds: number;
  /** Kodun gittiği kanal; eski sunucuda yoktur. */
  channel?: 'WhatsApp' | 'Sms';
  /** WhatsApp ulaşmazsa SMS denenir mi. */
  smsFallback?: boolean;
}

export interface CodeStepProps {
  challenge: OtpChallenge;
  /** Giriş "Giriş yap", kayıt "İşletmeyi oluştur". */
  submitLabel: string;
  /** "Bu bilgisayarda 30 gün hatırla" (yalnız giriş). */
  showRemember: boolean;
  eyebrow?: string;
  onBack: () => void;
  /** `challenge`: etkin kod isteği; kod yeniden gönderildiyse sonuncusu (doğrulama onun `otpId`'siyle yapılır). */
  onVerify: (code: string, remember: boolean, challenge: OtpChallenge) => Promise<void>;
  onResend: () => Promise<OtpChallenge>;
}

/** salon-paneli/GirisKod (platform paneli girişi de): altı haneli kod; hatalı kodda kalan deneme, sınırda bekleme, yeniden gönderme sayacı. */
export function CodeStep({
  challenge,
  submitLabel,
  showRemember,
  eyebrow,
  onBack,
  onVerify,
  onResend,
}: CodeStepProps) {
  const [code, setCode] = useState('');
  const [remember, setRemember] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string>();
  // Yeniden gönderimde sunucu yeni bir kod isteği açar; eski otpId ile doğrulama yeni kodu reddeder.
  const [active, setActive] = useState(challenge);
  const [resendIn, setResendIn] = useCountdown(challenge.resendAfterSeconds);
  const [lockedFor, setLockedFor] = useCountdown(0);

  const submit = async (event: SyntheticEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (code.length !== 6) {
      setError('Kodun 6 hanesini girin.');
      return;
    }

    setBusy(true);
    setError(undefined);
    try {
      await onVerify(code, remember, active);
    } catch (problem) {
      const described = describeAuthProblem(problem);
      if (described.retryAfterSeconds !== undefined) {
        setLockedFor(described.retryAfterSeconds);
      } else {
        setError(described.message);
      }

      setCode('');
    } finally {
      setBusy(false);
    }
  };

  const resend = async () => {
    setError(undefined);
    try {
      const next = await onResend();
      setActive(next);
      setCode('');
      setResendIn(next.resendAfterSeconds);
    } catch (problem) {
      const described = describeAuthProblem(problem);
      if (described.retryAfterSeconds !== undefined) {
        setResendIn(described.retryAfterSeconds);
      } else {
        setError(described.message);
      }
    }
  };

  return (
    <form className={styles.fields} onSubmit={(event) => void submit(event)} noValidate>
      <Button
        variant="ghost"
        size="sm"
        className={styles.back}
        icon={<ChevronLeft size={16} />}
        onClick={onBack}
      >
        Geri
      </Button>
      <div className={styles.header}>
        {eyebrow ? <p className={styles.eyebrow}>{eyebrow}</p> : null}
        <h1 className={styles.title}>Kodu girin</h1>
        <p className={styles.description}>{codeSentText(active)}</p>
      </div>
      {lockedFor > 0 ? (
        <Banner tone="hata" title="Çok fazla deneme yaptınız.">
          Güvenliğiniz için biraz bekleyin. Yeniden deneme: {formatCountdown(lockedFor)}
        </Banner>
      ) : null}
      <CodeInput
        label="Doğrulama kodu"
        value={code}
        onChange={setCode}
        error={error}
        disabled={busy || lockedFor > 0}
        focusOnMount
      />
      {showRemember ? (
        <Checkbox
          label="Bu bilgisayarda 30 gün hatırla"
          checked={remember}
          onChange={(event) => {
            setRemember(event.target.checked);
          }}
        />
      ) : null}
      <Button
        type="submit"
        variant="primary"
        size="lg"
        className={styles.submit}
        loading={busy}
        loadingLabel="Doğrulanıyor…"
        disabled={lockedFor > 0}
      >
        {submitLabel}
      </Button>
      <p className={styles.footer} aria-live="polite">
        {resendIn > 0 ? (
          `Kod gelmedi mi? ${formatCountdown(resendIn)} sonra tekrar gönderebilirsiniz.`
        ) : (
          <>
            Kod gelmedi mi?{' '}
            <button type="button" className={styles.textButton} onClick={() => void resend()}>
              Kodu tekrar gönder
            </button>
          </>
        )}
      </p>
    </form>
  );
}
