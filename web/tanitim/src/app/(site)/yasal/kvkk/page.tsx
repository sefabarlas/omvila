import { Fragment } from 'react';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { dataController, fillText, kvkk, versionText } from '@/lib/kvkk';
import type { KvkkBlock } from '@/lib/kvkk';
import { pageMetadata } from '@/lib/metadata';
import { Contents } from './Contents';
import styles from './page.module.css';

export const metadata = pageMetadata({
  title: `${kvkk.title} · OMVILA`,
  description:
    'OMVILA hangi kişisel verilerinizi, neden ve nasıl işler; haklarınız ve başvuru yolu.',
  path: '/yasal/kvkk/',
});

function Text({ value }: { value: string }) {
  const who = dataController();
  return fillText(value, who).map((part, i) =>
    'email' in part ? (
      <a key={i} href={`mailto:${part.email}`}>
        {part.email}
      </a>
    ) : (
      <Fragment key={i}>{part.text}</Fragment>
    ),
  );
}

function Block({ block }: { block: KvkkBlock }) {
  if ('p' in block) {
    return (
      <p>
        <Text value={block.p} />
      </p>
    );
  }
  if ('ul' in block) {
    return (
      <ul>
        {block.ul.map((item) => (
          <li key={item}>
            <Text value={item} />
          </li>
        ))}
      </ul>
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

/** KVKK aydınlatma metni (Kvkk.png, KvkkMobil.png). İçerik content/kvkk.json, veri sorumlusu ortamdan. */
export default function KvkkPage() {
  return (
    <div className={cx(ui.container, styles.page)}>
      <Contents sections={kvkk.sections.map(({ id, title }) => ({ id, title }))} />
      <article className={styles.article}>
        <p className={ui.eyebrow}>Yasal</p>
        <h1 className={styles.title}>{kvkk.title}</h1>
        <p className={styles.version}>Sürüm: {versionText()}</p>
        <p className={cx(ui.lead, styles.lead)}>{kvkk.lead}</p>
        {kvkk.sections.map((section) => (
          <section
            key={section.id}
            id={section.id}
            className={styles.section}
            aria-labelledby={`${section.id}-baslik`}
          >
            <h2 id={`${section.id}-baslik`}>{section.title}</h2>
            {section.blocks.map((block, i) => (
              <Block key={i} block={block} />
            ))}
          </section>
        ))}
      </article>
    </div>
  );
}
