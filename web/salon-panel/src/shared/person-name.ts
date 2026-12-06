import { personNameMaxLength } from '@omvila/ui-web/format';
import type { PersonNameError } from '@omvila/ui-web/format';

// Sunucuyla aynı kurallar (T-130); boş ve tek harfte ürün sahibinin metni.
export const personNameMessages: Record<PersonNameError, string> = {
  required: 'Adınızı ve soyadınızı yazın.',
  too_short: 'Adınızı ve soyadınızı yazın.',
  too_long: `Adınız soyadınız en fazla ${String(personNameMaxLength)} karakter olabilir.`,
  invalid_format:
    'Adınızı ve soyadınızı yalnız harfle yazın; kesme işareti ve tire kullanabilirsiniz.',
};
