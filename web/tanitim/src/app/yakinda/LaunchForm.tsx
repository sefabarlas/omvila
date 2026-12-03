'use client';

import { Check } from 'lucide-react';
import Link from 'next/link';
import { useId, useRef, useState } from 'react';
import type { SyntheticEvent } from 'react';
import { ApiProblem } from '@omvila/api-client-ts';
import ui from '@/components/ui.module.css';
import { createLaunchNotification } from '@/lib/api';
import { cx } from '@/lib/cx';
import { launchMessages, validateLaunch } from './launch-form';
import type { LaunchField } from './launch-form';
import styles from './page.module.css';

type Status = 'idle' | 'sending' | 'sent';

function serverErrors(error: unknown): {
  fields: Partial<Record<LaunchField, string>>;
  general?: string;
} {
  if (error instanceof ApiProblem) {
    if (error.code === 'rate_limited') return { fields: {}, general: launchMessages.rateLimited };
    if (error.code === 'validation_failed') {
      const fields: Partial<Record<LaunchField, string>> = {};
      if (error.errors.email?.length) {
        fields.email =
          error.errors.email[0] === 'required'
            ? launchMessages.emailRequired
            : launchMessages.emailInvalid;
      }
      if (error.errors.consent?.length) fields.consent = launchMessages.consentRequired;
      if (fields.email ?? fields.consent) return { fields };
    }
  }
  return { fields: {}, general: launchMessages.failed };
}

/** "Haber al" formu ve "Kaydınız alındı" durumu (Yakinda.png, YakindaTamam.png). */
export function LaunchForm() {
  const id = useId();
  const [email, setEmail] = useState('');
  const [consent, setConsent] = useState(false);
  const [errors, setErrors] = useState<Partial<Record<LaunchField, string>>>({});
  const [general, setGeneral] = useState<string | undefined>();
  const [status, setStatus] = useState<Status>('idle');
  const emailRef = useRef<HTMLInputElement>(null);
  const consentRef = useRef<HTMLInputElement>(null);

  const showErrors = (next: Partial<Record<LaunchField, string>>) => {
    setErrors(next);
    if (next.email) emailRef.current?.focus();
    else if (next.consent) consentRef.current?.focus();
  };

  const onSubmit = async (event: SyntheticEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (status === 'sending') return;
    setGeneral(undefined);
    const local = validateLaunch(email, consent);
    if (local.email ?? local.consent) {
      showErrors(local);
      return;
    }

    setErrors({});
    setStatus('sending');
    try {
      await createLaunchNotification(email.trim(), consent);
      setStatus('sent');
    } catch (error) {
      const result = serverErrors(error);
      setStatus('idle');
      showErrors(result.fields);
      setGeneral(result.general);
    }
  };

  if (status === 'sent') {
    return (
      <div className={styles.done} role="status">
        <span className={styles.doneIcon}>
          <Check size={22} aria-hidden />
        </span>
        <div>
          <strong className={styles.doneTitle}>Kaydınız alındı</strong>
          <p className={styles.doneText}>OMVILA açıldığında size e-posta göndereceğiz.</p>
        </div>
      </div>
    );
  }

  const emailError = `${id}-email-hata`;
  const consentError = `${id}-onay-hata`;
  return (
    <form
      className={styles.form}
      aria-label="Açılış duyurusu"
      noValidate
      onSubmit={(e) => void onSubmit(e)}
    >
      <label className={styles.formLabel} htmlFor={`${id}-email`}>
        E-posta adresiniz
      </label>
      <div className={styles.row}>
        <input
          ref={emailRef}
          id={`${id}-email`}
          className={styles.input}
          type="email"
          name="email"
          autoComplete="email"
          inputMode="email"
          placeholder="ornek@isletmeniz.com"
          value={email}
          aria-invalid={errors.email ? true : undefined}
          aria-describedby={errors.email ? emailError : undefined}
          onChange={(e) => {
            setEmail(e.target.value);
          }}
        />
        <button
          type="submit"
          className={cx(ui.button, ui.large, ui.primary, styles.submit)}
          aria-disabled={status === 'sending' ? true : undefined}
        >
          Haber al
        </button>
      </div>
      {errors.email ? (
        <p id={emailError} className={styles.error}>
          {errors.email}
        </p>
      ) : null}
      <label className={styles.consent}>
        <input
          ref={consentRef}
          type="checkbox"
          className={styles.checkbox}
          checked={consent}
          aria-invalid={errors.consent ? true : undefined}
          aria-describedby={errors.consent ? consentError : undefined}
          onChange={(e) => {
            setConsent(e.target.checked);
          }}
        />
        <span>
          Açılış duyurusu için e-posta almayı kabul ediyorum.{' '}
          <Link href="/yasal/kvkk/">KVKK aydınlatma metni</Link>
        </span>
      </label>
      {errors.consent ? (
        <p id={consentError} className={styles.error}>
          {errors.consent}
        </p>
      ) : null}
      <p className={styles.general} role="alert">
        {general}
      </p>
    </form>
  );
}
