import { DataTable, EmptyState } from '@omvila/ui-web/panel';
import type { ReactNode } from 'react';
import cardStyles from '@/shared/Card.module.css';

/** Başlık satırı ve kenardan kenara tablo (PMarkaDetayEtkinlik, PMarkaDetayKullanim). */
export function TableCard({
  id,
  title,
  note,
  children,
}: {
  id: string;
  title: string;
  note: string;
  children: ReactNode;
}) {
  return (
    <section className={`${cardStyles.card ?? ''} ${cardStyles.flush ?? ''}`} aria-labelledby={id}>
      <div className={cardStyles.cardHead}>
        <h2 id={id} className={cardStyles.cardTitle}>
          {title}
        </h2>
        <span className={cardStyles.muted}>{note}</span>
      </div>
      {children}
    </section>
  );
}

/** Kartın boş hâli: tablo yerine davet metni. */
export function EmptyCard({
  caption,
  icon,
  title,
  description,
}: {
  caption: string;
  icon: ReactNode;
  title: string;
  description: string;
}) {
  return (
    <DataTable
      caption={caption}
      rows={[]}
      rowKey={String}
      columns={[]}
      empty={<EmptyState icon={icon} title={title} description={description} />}
    />
  );
}
