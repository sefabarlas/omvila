import { ApiProblem } from '@omvila/api-client-ts';

/**
 * Sunucunun alan hata kodu → alanın altındaki mesaj (docs/sozlesme/api-kurallari.md § Hata: 400 validation_failed,
 * errors = alan yolu → kod listesi). Formlar alana özgü daha açık bir metin verebilir (ör. ad için "Bu adda bir hizmet
 * zaten var."); bu tablo genel karşılıktır. Metin kuralları errors/tr.ts ile aynı.
 */
export const fieldErrorMessages = {
  required: 'Bu alanı doldurun.',
  too_short: 'Çok kısa; biraz daha uzun yazın.',
  too_long: 'Çok uzun; kısaltın.',
  invalid_format: 'Biçimi kontrol edin.',
  out_of_range: 'İzin verilen aralıkta bir değer girin.',
  too_large: 'Çok büyük; daha küçük bir değer girin.',
  invalid_range: 'Başlangıç ve bitişi kontrol edin.',
  mismatch: 'Değerler birbiriyle uyuşmuyor.',
  already_exists: 'Bu ad zaten kullanılıyor.',
} as const;

/** Alan hata kodunun mesajı; bilinmeyen kod "Biçimi kontrol edin." olur. */
export function fieldErrorMessage(code: string | undefined): string {
  return code !== undefined && code in fieldErrorMessages
    ? fieldErrorMessages[code as keyof typeof fieldErrorMessages]
    : fieldErrorMessages.invalid_format;
}

/** 400 validation_failed ise alan hataları (alan yolu → kodlar); başka hata veya hata değilse boş. */
export function validationErrors(problem: unknown): Record<string, string[]> {
  return problem instanceof ApiProblem && problem.code === 'validation_failed'
    ? problem.errors
    : {};
}

export interface ServerFieldErrors<F extends string> {
  /** Form alanı → gösterilecek mesaj (alanın ilk kodu). */
  fields: Partial<Record<F, string>>;
  /** Forma eşlenemeyen alan yolu sayısı; sıfırdan büyükse genel bildirim de gösterilir. */
  unmapped: number;
}

/**
 * Sunucunun alan hatalarını forma eşler. `toField` alan yolunu (ör. "price.amountMinor") form alanına çevirir;
 * çeviremediği yol `unmapped` sayılır. `message` alana ve koda özgü metin verebilir; vermezse genel karşılık.
 */
export function serverFieldErrors<F extends string>(
  problem: unknown,
  toField: (path: string) => F | undefined,
  message?: (field: F, code: string) => string | undefined,
): ServerFieldErrors<F> {
  const fields: Partial<Record<F, string>> = {};
  let unmapped = 0;
  for (const [path, codes] of Object.entries(validationErrors(problem))) {
    const field = toField(path);
    if (field === undefined) {
      unmapped += 1;
      continue;
    }

    const code = codes[0] ?? '';
    fields[field] ??= message?.(field, code) ?? fieldErrorMessage(code);
  }

  return { fields, unmapped };
}
