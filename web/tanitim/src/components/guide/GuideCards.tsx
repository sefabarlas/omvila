import { ArrowRight } from 'lucide-react';
import Link from 'next/link';
import { cx } from '@/lib/cx';
import type { Guide } from '@/lib/guides';
import { guidePath } from '@/lib/guides';
import sections from '../sections.module.css';
import styles from './guide.module.css';

/** Rehber listesi ve yazı sonundaki "Diğer yazılar" kartları (Rehber.png). */
export function GuideCards({ guides, level }: { guides: Guide[]; level: 2 | 3 }) {
  const Heading = `h${String(level)}` as 'h2' | 'h3';
  return (
    <ul className={sections.problems}>
      {guides.map((guide) => (
        <li key={guide.slug} data-reveal>
          <Link href={guidePath(guide)} className={cx(sections.problem, styles.card)}>
            <span className={sections.icon}>
              <guide.icon size={24} aria-hidden />
            </span>
            <Heading className={sections.cardTitle}>{guide.name}</Heading>
            <p className={sections.cardText}>{guide.summary}</p>
            <span className={styles.read}>
              Yazıyı oku
              <ArrowRight size={18} aria-hidden />
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}
