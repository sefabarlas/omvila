'use client';

import { useEffect, useState } from 'react';
import styles from './document.module.css';

/** "Bu sayfada": masaüstünde yapışkan bölüm listesi; okunan bölüm işaretlenir (Kvkk.png, RehberMesaj.png). Mobilde gizli. */
export function Contents({ sections }: { sections: { id: string; title: string }[] }) {
  const [current, setCurrent] = useState(sections[0]?.id);

  useEffect(() => {
    const targets = sections
      .map(({ id }) => document.getElementById(id))
      .filter((el): el is HTMLElement => el !== null);
    const observer = new IntersectionObserver(
      (entries) => {
        const visible = entries.filter((e) => e.isIntersecting).map((e) => e.target.id);
        const first = sections.find(({ id }) => visible.includes(id));
        if (first) setCurrent(first.id);
      },
      { rootMargin: '0px 0px -70% 0px' },
    );
    targets.forEach((el) => {
      observer.observe(el);
    });
    return () => {
      observer.disconnect();
    };
  }, [sections]);

  return (
    <nav className={styles.contents} aria-labelledby="bu-sayfada">
      <p id="bu-sayfada" className={styles.contentsTitle}>
        Bu sayfada
      </p>
      {sections.map(({ id, title }) => (
        <a key={id} href={`#${id}`} aria-current={current === id ? 'location' : undefined}>
          {title}
        </a>
      ))}
    </nav>
  );
}
