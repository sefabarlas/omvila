'use client';

import { Check, Copy } from 'lucide-react';
import { useEffect, useState } from 'react';
import styles from './guide.module.css';

const labels = { idle: 'Kopyala', copied: 'Kopyalandı', failed: 'Metni seçip kopyalayın' };

/** Kopyalanabilen örnek metin (RehberMesaj.png). */
export function MessageExample({ title, text }: { title: string; text: string }) {
  const [state, setState] = useState<keyof typeof labels>('idle');

  useEffect(() => {
    if (state === 'idle') return;
    const timer = setTimeout(() => {
      setState('idle');
    }, 2500);
    return () => {
      clearTimeout(timer);
    };
  }, [state]);

  async function copy() {
    try {
      await navigator.clipboard.writeText(text);
      setState('copied');
    } catch {
      setState('failed');
    }
  }

  const Icon = state === 'copied' ? Check : Copy;
  return (
    <div className={styles.example}>
      <div className={styles.exampleHead}>
        <h3>{title}</h3>
        <button
          type="button"
          className={styles.copy}
          aria-label={state === 'idle' ? `${title} metnini kopyala` : labels[state]}
          onClick={() => void copy()}
        >
          <Icon size={18} aria-hidden />
          {labels[state]}
        </button>
      </div>
      <p>{text}</p>
      <span className={styles.status} role="status">
        {state === 'idle' ? '' : labels[state]}
      </span>
    </div>
  );
}
