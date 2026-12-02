// Hareket yardımcıları (tarayıcıda). Süreler tasarım tokenlarından okunur (--sure-*); token yoksa mobil ölçekteki
// değer kullanılır (global.css § Hareket).

export function reducedMotion(): boolean {
  if (typeof window.matchMedia !== 'function') return true;
  return window.matchMedia('(prefers-reduced-motion: reduce)').matches;
}

/** Web Animations API varsa oynatır (eski tarayıcı ve test ortamında sessizce geçer). */
export function play(
  element: Element,
  keyframes: Keyframe[],
  options: KeyframeAnimationOptions,
): void {
  if (typeof element.animate === 'function') element.animate(keyframes, options);
}

export function tokenMs(name: string, fallback: number): number {
  const value = getComputedStyle(document.documentElement).getPropertyValue(name).trim();
  const parsed = Number.parseFloat(value);
  return Number.isFinite(parsed) ? parsed : fallback;
}
