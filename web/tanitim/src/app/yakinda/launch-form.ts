// "Haber al" formunun istemci denetimi (Yakinda.png; T-153 (7)). Sunucu aynı kuralları yeniden denetler.
export type LaunchField = 'email' | 'consent';

export const launchMessages = {
  emailRequired: 'E-posta adresinizi yazın.',
  emailInvalid: 'E-posta adresini kontrol edin.',
  consentRequired: 'Devam etmek için onay kutusunu işaretleyin.',
  failed: 'Kaydınız alınamadı. Biraz sonra yeniden deneyin.',
  rateLimited: 'Çok fazla deneme yapıldı. Bir süre sonra yeniden deneyin.',
} as const;

const emailPattern = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;
export const emailMaxLength = 160;

export function validateLaunch(
  email: string,
  consent: boolean,
): Partial<Record<LaunchField, string>> {
  const errors: Partial<Record<LaunchField, string>> = {};
  const value = email.trim();
  if (value.length === 0) errors.email = launchMessages.emailRequired;
  else if (value.length > emailMaxLength || !emailPattern.test(value))
    errors.email = launchMessages.emailInvalid;
  if (!consent) errors.consent = launchMessages.consentRequired;
  return errors;
}
