'use client';

import { usePathname } from 'next/navigation';
import { useEffect, useRef } from 'react';
import { play, reducedMotion, tokenMs } from '@/lib/motion';

// Hareket (Main.png / Fiyatlar.png tuvalindeki "Hareket · Yön A" notu):
// - [data-reveal] öğeleri ekrana girince bir kez belirir; aynı kaptakiler sırayla (global.css).
//   Betik çalışmazsa veya hareket azaltılmışsa hiçbir şey gizlenmez.
// - Sayfa değişince (Ana sayfa ↔ Fiyatlar) içerik kısa bir opaklık geçişiyle gelir; üst menü yerinde kalır.
// Süreler tasarım tokenlarından (--sure-*); yeni bağımlılık yok.

export function Motion() {
  const pathname = usePathname();
  const first = useRef(true);

  useEffect(() => {
    const root = document.documentElement;
    const main = document.querySelector('main');
    if (!first.current && main) {
      play(main, [{ opacity: 0 }, { opacity: 1 }], {
        duration: tokenMs('--sure-orta', 240),
        easing: 'ease-out',
      });
    }
    first.current = false;

    if (reducedMotion() || !('IntersectionObserver' in window)) return;
    const items = Array.from(
      document.querySelectorAll<HTMLElement>('[data-reveal]:not([data-shown])'),
    );
    const steps = new Map<Element | null, number>();
    for (const item of items) {
      // Ekranda olan gizlenmez: yüklenirken yanıp sönmesin.
      if (item.getBoundingClientRect().top < window.innerHeight) {
        item.dataset.shown = '';
        continue;
      }
      const step = steps.get(item.parentElement) ?? 0;
      steps.set(item.parentElement, step + 1);
      item.style.setProperty('--reveal-step', String(Math.min(step, 4)));
    }
    root.dataset.reveal = 'on';
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (!entry.isIntersecting) continue;
          (entry.target as HTMLElement).dataset.shown = '';
          observer.unobserve(entry.target);
        }
      },
      { rootMargin: '0px 0px -8% 0px', threshold: 0.12 },
    );
    for (const item of items) if (!('shown' in item.dataset)) observer.observe(item);
    return () => {
      observer.disconnect();
    };
  }, [pathname]);

  return null;
}
