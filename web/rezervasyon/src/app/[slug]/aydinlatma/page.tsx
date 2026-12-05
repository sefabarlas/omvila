import type { Metadata } from 'next';
import { notFound, permanentRedirect } from 'next/navigation';
import { LinkButton } from '@/components/LinkButton';
import { notFoundTitle, privateRobots } from '@/lib/metadata';
import { loadPrivacyNotice, paragraphs, updatedOnText } from '@/lib/privacy-notice';
import styles from './page.module.css';

interface PrivacyNoticePageProps {
  params: Promise<{ slug: string }>;
}

export async function generateMetadata({ params }: PrivacyNoticePageProps): Promise<Metadata> {
  const result = await loadPrivacyNotice((await params).slug);
  if (result.kind === 'found') {
    return { title: `${result.notice.brandName} · Aydınlatma metni`, robots: privateRobots };
  }
  return { title: notFoundTitle, robots: privateRobots };
}

/**
 * Salonun aydınlatma metni (r.omvila.com.tr/{slug}/aydinlatma; rezervasyon-sayfasi/Aydinlatma.png). Bilgiler adımındaki
 * bağlantı bu sayfayı yeni sekmede açar; metin salonun seçimine göre standart metin veya salonun kendi metnidir.
 */
export default async function PrivacyNoticePage({ params }: PrivacyNoticePageProps) {
  const { slug } = await params;
  const result = await loadPrivacyNotice(slug);
  if (result.kind === 'moved') permanentRedirect(`/${result.slug}/aydinlatma`);
  if (result.kind === 'notFound') notFound();
  const { notice } = result;

  return (
    <main className={styles.page}>
      <header className={styles.header}>
        <span className={styles.brand}>{notice.brandName}</span>
        <h1 className={styles.title}>Aydınlatma metni</h1>
        <span className={styles.updated}>Son güncelleme: {updatedOnText(notice.updatedOn)}</span>
      </header>
      <div className={styles.text}>
        {paragraphs(notice.text).map((p, i) => (
          <p key={i}>{p}</p>
        ))}
      </div>
      <div className={styles.back}>
        <LinkButton href={`/${slug}`} variant="ghost" block>
          Rezervasyon sayfasına dön
        </LinkButton>
      </div>
    </main>
  );
}
