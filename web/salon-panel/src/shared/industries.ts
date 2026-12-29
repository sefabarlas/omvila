import type { components } from '@omvila/api-client-ts';

export type IndustryCode = components['schemas']['IndustryCode'];

// Seçilebilen işletme türleri; kayıt ve işletme bilgileri ekranı.
export const industries = [
  { value: 'hair_salon', label: 'Kuaför' },
  { value: 'barber', label: 'Berber' },
  { value: 'beauty', label: 'Güzellik salonu' },
  { value: 'nail', label: 'Tırnak' },
  { value: 'spa', label: 'Spa ve masaj' },
  { value: 'dietitian', label: 'Diyetisyen' },
  { value: 'tattoo', label: 'Dövme ve piercing' },
  { value: 'pet_grooming', label: 'Pet kuaförü' },
  { value: 'personal_training', label: 'Kişisel antrenör' },
  { value: 'tutoring', label: 'Özel ders' },
  { value: 'photography', label: 'Fotoğraf stüdyosu' },
  { value: 'consulting', label: 'Danışmanlık ve koçluk' },
  { value: 'other', label: 'Diğer' },
] as const satisfies readonly { value: IndustryCode; label: string }[];
