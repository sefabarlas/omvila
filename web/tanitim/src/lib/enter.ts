import type { CSSProperties } from 'react';

/**
 * Açılış girişinde sıra (global.css [data-enter]). `slide`: yalnız kayar, saydamlaşmaz; başlık ve giriş
 * metni ilk boyamada görünür kalır ve LCP adayı olur (Lighthouse bütçesi).
 */
export function enter(
  step: number,
  slide = false,
): { 'data-enter': true | 'slide'; style: CSSProperties } {
  return { 'data-enter': slide ? 'slide' : true, style: { '--enter-step': step } as CSSProperties };
}
