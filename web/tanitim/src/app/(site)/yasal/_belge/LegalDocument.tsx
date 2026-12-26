import Link from 'next/link';
import { Fragment } from 'react';
import { Contents } from '@/components/Contents';
import styles from '@/components/document.module.css';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { versionText } from '@/lib/legal';
import type { LegalBlock, LegalContent, LegalPart } from '@/lib/legal';

type Fill = (text: string) => LegalPart[];

function Text({ value, fill }: { value: string; fill: Fill }) {
  return fill(value).map((part, i) => {
    if ('email' in part) {
      return (
        <a key={i} href={`mailto:${part.email}`}>
          {part.email}
        </a>
      );
    }
    if ('link' in part) {
      return (
        <Link key={i} href={part.href}>
          {part.link}
        </Link>
      );
    }
    return <Fragment key={i}>{part.text}</Fragment>;
  });
}

function Block({ block, fill }: { block: LegalBlock; fill: Fill }) {
  if ('p' in block) {
    return (
      <p>
        <Text value={block.p} fill={fill} />
      </p>
    );
  }
  if ('ul' in block) {
    return (
      <ul>
        {block.ul.map((item) => (
          <li key={item}>
            <Text value={item} fill={fill} />
          </li>
        ))}
      </ul>
    );
  }
  if ('ol' in block) {
    return (
      <ol>
        {block.ol.map((item) => (
          <li key={item}>
            <Text value={item} fill={fill} />
          </li>
        ))}
      </ol>
    );
  }
  const columns = block.table.head.slice(1);
  return (
    <>
      <table className={styles.table}>
        <thead>
          <tr>
            {block.table.head.map((h) => (
              <th key={h} scope="col">
                {h}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {block.table.rows.map((row) => (
            <tr key={row.join('|')}>
              {row.map((cell, i) =>
                i === 0 ? (
                  <th key={i} scope="row">
                    {cell}
                  </th>
                ) : (
                  <td key={i}>{cell}</td>
                ),
              )}
            </tr>
          ))}
        </tbody>
      </table>
      {/* Mobilde aynı tablo kart listesi olarak (KvkkMobil.png); görünmeyen biçim ekran okuyucudan da gizlidir. */}
      <div className={styles.cards}>
        {block.table.rows.map(([who, ...cells]) => (
          <div key={`${who ?? ''}${cells.join('|')}`} className={styles.card}>
            <strong>{who}</strong>
            <dl>
              {columns.map((h, i) => (
                <div key={h}>
                  <dt>{h}</dt>
                  <dd>{cells[i]}</dd>
                </div>
              ))}
            </dl>
          </div>
        ))}
      </div>
    </>
  );
}

/**
 * Yasal metin sayfası (Kvkk.png, KullanimKosullari.png, HesapSilme.png ve mobil kopyaları): solda yapışkan "Bu sayfada" listesi, sağda
 * okuma sütunu; başlık, sürüm tarihi, giriş ve bölümler.
 */
export function LegalDocument({ content, fill }: { content: LegalContent; fill: Fill }) {
  return (
    <div className={cx(ui.container, styles.page)}>
      <Contents sections={content.sections.map(({ id, title }) => ({ id, title }))} />
      <article className={styles.article}>
        <p className={ui.eyebrow}>Yasal</p>
        <h1 className={styles.title}>{content.title}</h1>
        <p className={styles.version}>Sürüm: {versionText(content.version)}</p>
        <p className={cx(ui.lead, styles.lead)}>{content.lead}</p>
        {content.sections.map((section) => (
          <section
            key={section.id}
            id={section.id}
            className={styles.section}
            aria-labelledby={`${section.id}-baslik`}
          >
            <h2 id={`${section.id}-baslik`}>{section.title}</h2>
            {section.blocks.map((block, i) => (
              <Block key={i} block={block} fill={fill} />
            ))}
          </section>
        ))}
      </article>
    </div>
  );
}
