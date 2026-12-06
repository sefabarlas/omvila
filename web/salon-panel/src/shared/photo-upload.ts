import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';

// Sözleşme manageUploadStaffPhoto (guvenlik-kvkk.md § Dosya yükleme); sunucu ayrıca denetler.
const photoMaxBytes = 2 * 1024 * 1024;
const photoTypes = new Set(['image/png', 'image/jpeg']);

export const photoAccept = '.png,.jpg,.jpeg,image/png,image/jpeg';

export const photoErrors = {
  invalid_format: 'Fotoğraf PNG veya JPG olmalı.',
  too_large: 'Fotoğraf en fazla 2 MB olabilir.',
  too_small: 'Fotoğraf en az 400 × 400 piksel olmalı.',
} satisfies Record<string, string>;

/** Gönderilmeden önce tür ve boyut; sorun yoksa undefined. */
export function localPhotoProblem(file: File): string | undefined {
  if (file.type !== '' && !photoTypes.has(file.type)) return photoErrors.invalid_format;
  return file.size > photoMaxBytes ? photoErrors.too_large : undefined;
}

/** Sunucu hatası (errors.photo kodları veya genel kod) → Türkçe metin. */
export function photoProblemMessage(error: unknown): string {
  if (!(error instanceof ApiProblem)) return errorMessage(undefined);
  const code = error.code === 'validation_failed' ? error.errors.photo?.[0] : undefined;
  return (
    (code ? (photoErrors as Record<string, string>)[code] : undefined) ?? errorMessage(error.code)
  );
}
