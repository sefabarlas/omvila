import { ArrowRight } from 'lucide-react';
import Link from 'next/link';
import type { ReactNode } from 'react';
import { cx } from '@/lib/cx';
import { guideList } from '@/lib/guides';
import type { Guide } from '@/lib/guides';
import { versionText } from '@/lib/legal';
import { article, guideBreadcrumb } from '@/lib/structured-data';
import { Contents } from '../Contents';
import doc from '../document.module.css';
import { Faq } from '../Faq';
import type { FaqItem } from '../Faq';
import { JsonLd } from '../JsonLd';
import sections from '../sections.module.css';
import { TrialCta } from '../TrialCta';
import ui from '../ui.module.css';
import { GuideCards } from './GuideCards';
import styles from './guide.module.css';

export interface GuideSection {
  id: string;
  title: string;
  body: ReactNode;
}

/** Yazının sonundaki ürün kutusu. */
export interface GuideProduct {
  title: string;
  text: string;
  link: { href: string; label: string };
  shot?: ReactNode;
}

/**
 * Rehber yazısı (RehberMesaj.png, RehberDefter.png ve mobil kopyaları): solda "Bu sayfada", sağda kısa cevapla
 * başlayan okuma sütunu; ardından ürün kutusu, sık sorulanlar, diğer yazılar ve deneme çağrısı.
 */
export function GuideArticle({
  guide,
  intro,
  content,
  product,
  sources,
  questions,
}: {
  guide: Guide;
  /** Kısa cevabın altındaki kutu (indirme). */
  intro?: ReactNode;
  content: GuideSection[];
  product: GuideProduct;
  /** Mevzuat anlatan yazıda resmî kaynaklar ve varsa hukuki not. */
  sources?: { links: { href: string; label: string }[]; note?: string };
  questions: FaqItem[];
}) {
  return (
    <>
      <JsonLd data={article(guide)} />
      <JsonLd data={guideBreadcrumb(guide)} />
      <div className={cx(ui.container, doc.page, styles.page)}>
        <Contents sections={content.map(({ id, title }) => ({ id, title }))} />
        <article className={doc.article}>
          <nav aria-label="Sayfa yolu" className={styles.breadcrumb}>
            <Link href="/rehber/">Rehber</Link>
            <span aria-hidden>/</span>
            <span aria-current="page">{guide.name}</span>
          </nav>
          <h1 className={styles.title}>{guide.title}</h1>
          <p className={cx(ui.lead, styles.lead)}>{guide.lead}</p>
          <p className={doc.version}>
            OMVILA · Güncelleme: <time dateTime={guide.updated}>{versionText(guide.updated)}</time>
          </p>
          <div className={styles.answer}>
            <p className={styles.answerLabel}>Kısa cevap</p>
            <p>{guide.answer}</p>
          </div>
          {intro}
          {content.map((section) => (
            <section
              key={section.id}
              id={section.id}
              className={doc.section}
              aria-labelledby={`${section.id}-baslik`}
            >
              <h2 id={`${section.id}-baslik`}>{section.title}</h2>
              {section.body}
            </section>
          ))}
          <aside className={styles.product} aria-labelledby="urun-baslik">
            <h2 id="urun-baslik">{product.title}</h2>
            <p>{product.text}</p>
            {product.shot}
            <Link
              href={product.link.href}
              className={cx(ui.button, ui.large, ui.secondary, styles.productLink)}
            >
              {product.link.label}
              <ArrowRight size={18} aria-hidden />
            </Link>
          </aside>
          {sources ? (
            <footer className={styles.sources}>
              <h2>Kaynaklar</h2>
              {sources.links.map((source) => (
                <p key={source.href}>
                  <a href={source.href} rel="noopener">
                    {source.label}
                  </a>
                </p>
              ))}
              {sources.note ? <p>{sources.note}</p> : null}
            </footer>
          ) : null}
        </article>
      </div>
      <Faq items={questions} className={styles.faq} />
      <section className={cx(ui.container, sections.section)}>
        <h2 className={sections.title}>Diğer yazılar</h2>
        <GuideCards guides={guideList.filter((other) => other.slug !== guide.slug)} level={3} />
      </section>
      <TrialCta />
    </>
  );
}
