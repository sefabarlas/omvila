import { ChevronDown } from 'lucide-react';
import type { ReactNode } from 'react';
import { cx } from '@/lib/cx';
import { faqPage } from '@/lib/structured-data';
import styles from './Faq.module.css';
import { JsonLd } from './JsonLd';
import sections from './sections.module.css';
import ui from './ui.module.css';

export interface FaqItem {
  question: string;
  answer: string;
  /** Cevabın sonuna eklenen, tarayıcıda güncellenen cümle; FAQPage verisine girmez (T-188). */
  note?: ReactNode;
}

/** "Sık sorulanlar" bölümü ve FAQPage verisi; ilk soru açık gelir. */
export function Faq({ items, className }: { items: FaqItem[]; className?: string | undefined }) {
  return (
    <section id="sss" className={cx(ui.container, className ?? sections.section)}>
      <JsonLd data={faqPage(items)} />
      <p className={ui.eyebrow}>Sık sorulanlar</p>
      <h2 className={cx(sections.title, styles.title)}>Merak edilenler</h2>
      {items.map((item, index) => (
        <details key={item.question} className={styles.item} open={index === 0}>
          <summary>
            <h3 className={styles.question}>{item.question}</h3>
            <ChevronDown size={20} aria-hidden />
          </summary>
          <p className={styles.answer}>
            {item.answer}
            {item.note ? <> {item.note}</> : null}
          </p>
        </details>
      ))}
    </section>
  );
}
