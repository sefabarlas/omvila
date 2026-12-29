import { GuideCards } from '@/components/guide/GuideCards';
import styles from '@/components/guide/guide.module.css';
import sections from '@/components/sections.module.css';
import { TrialCta } from '@/components/TrialCta';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { enter } from '@/lib/enter';
import { guideList } from '@/lib/guides';
import { pageMetadata } from '@/lib/metadata';

export const metadata = pageMetadata({
  title: 'Randevuyla çalışan işletmeler için rehber · OMVILA',
  description:
    'Salon açma şartları, kopyalayabileceğiniz randevu mesajları, ücretsiz Excel şablonları, kapora ve paket iadesi kuralları. Kısa, işe yarar yazılar.',
  path: '/rehber/',
});

/** Rehber listesi (Rehber.png). */
export default function GuidesPage() {
  return (
    <>
      <section className={cx(ui.container, styles.hub)}>
        <p className={ui.eyebrow} {...enter(0)}>
          Rehber
        </p>
        <h1 className={cx(sections.heroTitle, styles.hubTitle)} {...enter(1, true)}>
          Randevuyla çalışanlar için rehber
        </h1>
        <p className={cx(ui.lead, sections.sectionLead, sections.leadNarrow)} {...enter(2, true)}>
          Salon açmaktan müşteri mesajına, kapora kuralından hazır şablonlara. Okuyun, kopyalayın,
          kendi işletmenize uyarlayın.
        </p>
        <GuideCards guides={guideList} level={2} />
      </section>
      <TrialCta />
    </>
  );
}
