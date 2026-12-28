import { ArrowRight } from 'lucide-react';
import Link from 'next/link';
import type { BusinessType } from '@/lib/business-types';
import { cx } from '@/lib/cx';
import { enter } from '@/lib/enter';
import { signUpUrl } from '@/lib/site';
import { DataOwnership } from './DataOwnership';
import { Faq } from './Faq';
import { PricingSummary } from './PricingSummary';
import { Screenshot } from './Screenshot';
import { TrialText } from './TrialOffer';
import styles from './sections.module.css';
import { TrialCta } from './TrialCta';
import ui from './ui.module.css';

function QueueSection() {
  return (
    <section className={cx(ui.container, styles.section)}>
      <p className={ui.eyebrow} data-reveal>
        Kapıda sıra
      </p>
      <h2 className={cx(styles.title, styles.titleWide)} data-reveal>
        Sırada kim var, ne kadar bekler, bir bakışta
      </h2>
      <p className={cx(ui.lead, styles.sectionLead, styles.leadNarrow)} data-reveal>
        Numaralar her gün 1’den başlar. Müşteri belli bir kişiyi isteyebilir ya da “Fark etmez” der.
      </p>
      <div className={styles.wideShot} data-reveal>
        <Screenshot
          kind="queue"
          alt="Salon panelinde kapıda sıra: üç müşteri, bekleme süreleri ve Randevuya çevir butonu"
        />
      </div>
    </section>
  );
}

function DepositSection() {
  return (
    <section className={cx(ui.container, styles.section, styles.split)}>
      <div>
        <p className={ui.eyebrow} data-reveal>
          Kapora
        </p>
        <h2 className={styles.title} data-reveal>
          Kapora doğrudan sizin hesabınıza geçer
        </h2>
        <p className={cx(ui.lead, styles.sectionLead)} data-reveal>
          Kimden isteyeceğinizi siz seçersiniz: hiç kimseden, yalnız daha önce gelmeyenlerden ya da
          herkesten. OMVILA ödemeye aracılık etmez, komisyon almaz.
        </p>
        <Link
          href="/kapora/"
          className={cx(ui.button, ui.large, ui.secondary, styles.more)}
          data-reveal
        >
          Kaporanın nasıl çalıştığını görün
          <ArrowRight size={18} aria-hidden />
        </Link>
      </div>
      <div data-reveal>
        <Screenshot
          kind="deposit"
          alt="Salon panelinde havale bekleyen randevu ve Kapora geldi butonu"
        />
      </div>
    </section>
  );
}

/** İşletme türü sayfası (Kuafor.png, Berber.png, GuzellikMerkezi.png, SpaMasaj.png, Diyetisyen.png; Dilim 14'ün altı sayfası). */
export function BusinessTypePage({ type }: { type: BusinessType }) {
  return (
    <>
      <section className={cx(ui.container, styles.hero, styles.heroEven)}>
        <div className={styles.heroText}>
          <p className={ui.eyebrow} {...enter(0)}>
            {type.name}
          </p>
          <h1 className={styles.heroTitle} {...enter(1, true)}>
            {type.title}
          </h1>
          <p className={cx(ui.lead, styles.heroLead)} {...enter(2, true)}>
            {type.lead}
          </p>
          <div className={styles.heroActions} {...enter(3)}>
            <a href={signUpUrl()} className={cx(ui.button, ui.large, ui.primary)}>
              Ücretsiz dene
              <ArrowRight size={18} aria-hidden />
            </a>
            <Link href="/fiyatlar/" className={cx(ui.button, ui.large, ui.secondary)}>
              Fiyatları gör
            </Link>
          </div>
          <p className={styles.note} {...enter(4)}>
            <TrialText /> · Kart gerekmez · Telefonla giriş
          </p>
        </div>
        <div className={styles.services} {...enter(2)}>
          <h2 className={styles.cardTitle}>Hazır listeden örnek hizmetler</h2>
          <ul className={styles.serviceList}>
            {type.services.map((service) => (
              <li key={service.name}>
                {service.name}
                <span>{service.minutes} dk</span>
              </li>
            ))}
          </ul>
          <p className={styles.servicesNote}>
            Listeden seçer, süreyi değiştirir, fiyatı siz yazarsınız.
          </p>
        </div>
      </section>

      <section className={cx(ui.container, styles.section)}>
        <p className={ui.eyebrow} data-reveal>
          Sizin gününüz
        </p>
        <h2 className={cx(styles.title, styles.titleWide)} data-reveal>
          {type.dayTitle}
        </h2>
        <ul className={styles.problems}>
          {type.day.map((item) => (
            <li key={item.title} className={styles.problem} data-reveal>
              <p className={styles.problemLabel}>{item.problem}</p>
              <span className={styles.icon}>
                <item.icon size={24} aria-hidden />
              </span>
              <h3 className={styles.cardTitle}>{item.title}</h3>
              <p className={styles.cardText}>{item.text}</p>
            </li>
          ))}
        </ul>
      </section>

      {type.showsQueue ? <QueueSection /> : <DepositSection />}
      <DataOwnership />
      <PricingSummary />
      <Faq items={type.questions} />
      <TrialCta />
    </>
  );
}
