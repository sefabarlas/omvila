import type { components } from '@omvila/api-client-ts';

export type IndustryCode = components['schemas']['IndustryCode'];

// Seçilebilen işletme türleri; kayıt ve işletme bilgileri ekranı. Dilim 14'ün türleri sunucu kabul edince eklenir.
export const industries = [
  { value: 'hair_salon', label: 'Kuaför' },
  { value: 'barber', label: 'Berber' },
  { value: 'beauty', label: 'Güzellik salonu' },
  { value: 'nail', label: 'Tırnak' },
  { value: 'spa', label: 'Spa ve masaj' },
  { value: 'dietitian', label: 'Diyetisyen' },
  { value: 'other', label: 'Diğer' },
] as const satisfies readonly { value: IndustryCode; label: string }[];
