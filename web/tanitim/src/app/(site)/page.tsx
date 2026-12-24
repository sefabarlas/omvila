import {
  ArrowRight,
  Banknote,
  Bell,
  CalendarCheck,
  KeyRound,
  Landmark,
  Smartphone,
  Users,
} from 'lucide-react';
import Link from 'next/link';
import type { ReactNode } from 'react';
import { DataOwnership } from '@/components/DataOwnership';
import { JsonLd } from '@/components/JsonLd';
import { PricingSummary } from '@/components/PricingSummary';
import { Screenshot } from '@/components/Screenshot';
import type { ScreenshotKind } from '@/components/Screenshot';
import styles from '@/components/sections.module.css';
import { TrialCta } from '@/components/TrialCta';
import ui from '@/components/ui.module.css';
import { CampaignNote, TrialText } from '@/components/TrialOffer';
import { cx } from '@/lib/cx';
import { enter } from '@/lib/enter';
import { pageMetadata } from '@/lib/metadata';
import { trialText } from '@/lib/pricing';
import { reminderText, signUpUrl, site } from '@/lib/site';
import { organization, softwareApplication, website } from '@/lib/structured-data';

export const metadata = pageMetadata({
  title: 'Randevuyla çalışan işletmeler için randevu programı · OMVILA',
  description: `Online randevu, ekip takvimi, hatırlatma ve kapora takibi tek yerde. Müşteriniz uygulama indirmeden randevu alır. ${trialText()}, kart gerekmez.`,
  path: '/',
});

const trust: { icon: ReactNode; text: string }[] = [
  { icon: <Landmark size={22} aria-hidden />, text: 'Kapora sizin hesabınıza geçer' },
  { icon: <Users size={22} aria-hidden />, text: 'Müşterileriniz size aittir' },
  { icon: <Smartphone size={22} aria-hidden />, text: 'Uygulama zorunlu değil' },
  { icon: <KeyRound size={22} aria-hidden />, text: 'Şifre yok, telefonla giriş' },
];

interface Problem {
  icon: ReactNode;
  problem: string;
  title: string;
  text: string;
  shot: ScreenshotKind;
  alt: string;
}

// Main.png "Üç dert, üç çözüm". Süreler site.json'dan.
const problems: Problem[] = [
  {
    icon: <Bell size={24} aria-hidden />,
    problem: 'Müşteri randevuyu unutur.',
    title: 'Hatırlatma kendiliğinden gider',
    text: `Randevudan ${reminderText()} önce müşteriye SMS gider. Uygulamayı kullanan müşteriye bildirim olarak, ücretsiz.`,
    shot: 'reminder',
    alt: 'Müşteri uygulamasında yarınki onaylı randevu',
  },
  {
    icon: <Banknote size={24} aria-hidden />,
    problem: 'Gelmeyen müşteri saatinizi yakar.',
    title: 'Daha önce gelmeyenden kapora istenir',
    text: 'Müşteri kaporayı açıklama koduyla sizin IBAN’ınıza havale eder ve “Havaleyi yaptım” der.',
    shot: 'transfer',
    alt: 'Rezervasyon sayfasında havale bilgileri',
  },
  {
    icon: <CalendarCheck size={24} aria-hidden />,
    problem: 'İptal edilen saat boş kalır.',
    title: 'Boşalan saat bekleyene teklif edilir',
    text: `Saat bekleme listesindeki müşteriye teklif edilir ve ${String(site.waitlistOfferHoldMinutes)} dakika onun için tutulur.`,
    shot: 'waitlist',
    alt: 'Bekleme listesindeki müşteriye gelen saat teklifi',
  },
];

const depositSteps = [
  {
    title: 'Müşteri tutarı ve IBAN’ınızı görür',
    text: 'Kaporayı kimden isteyeceğinizi siz seçersiniz: hiç kimseden, yalnız daha önce gelmeyenlerden ya da herkesten.',
  },
  {
    title: 'Açıklama koduyla havale eder',
    text: 'Her randevunun kendi kodu vardır; havaleyi hesabınızda bu koda bakarak eşleştirirsiniz.',
  },
  {
    title: 'Siz “Kapora geldi” dersiniz',
    text: 'Randevu onaylanır, müşteriye SMS gider. İsterseniz kaporasız da onaylarsınız.',
  },
  {
    title: 'Süresinde gelmezse randevu iptal olur',
    text: 'Saat kendiliğinden boşalır ve bekleme listesine teklif edilir.',
  },
];

export default function HomePage() {
  return (
    <>
      <JsonLd data={organization()} />
      <JsonLd data={website()} />
      <JsonLd data={softwareApplication()} />
      <section className={cx(ui.container, styles.hero)}>
        <div className={styles.heroText}>
          <p className={ui.eyebrow} {...enter(0)}>
            Randevuyla çalışan işletmeler için
          </p>
          <h1 className={styles.heroTitle} {...enter(1, true)}>
            Saatiniz boş kalmasın
          </h1>
          <p className={cx(ui.lead, styles.heroLead)} {...enter(2, true)}>
            Müşterileriniz bağlantınızdan uygulama indirmeden randevu alır. Hatırlatma kendiliğinden
            gider, gelmeyen müşteriden kapora istenir, boşalan saat bekleyen müşteriye teklif
            edilir.
          </p>
          <div className={styles.heroActions} {...enter(3)}>
            <a href={signUpUrl()} className={cx(ui.button, ui.large, ui.primary)}>
              Ücretsiz dene
              <ArrowRight size={18} aria-hidden />
            </a>
            <Link href="/#nasil-calisir" className={cx(ui.button, ui.large, ui.secondary)}>
              Nasıl çalışır?
            </Link>
          </div>
          <p className={styles.note} {...enter(4)}>
            <TrialText /> · Kart gerekmez · Telefonla giriş
          </p>
          <CampaignNote />
        </div>
        <div className={styles.heroVisual}>
          <div {...enter(2)}>
            <Screenshot kind="panel" alt="Salon panelinde günlük takvim" priority />
          </div>
          <div className={styles.heroPhone} {...enter(5)}>
            <Screenshot kind="phone" alt="Müşterinin rezervasyon sayfasında saat seçtiği ekran" />
          </div>
        </div>
      </section>

      <section className={ui.container} aria-label="Öne çıkanlar">
        <ul className={styles.trust} data-reveal>
          {trust.map((item) => (
            <li key={item.text}>
              {item.icon}
              {item.text}
            </li>
          ))}
        </ul>
      </section>

      <section id="ozellikler" className={cx(ui.container, styles.section)}>
        <p className={ui.eyebrow} data-reveal>
          Üç dert, üç çözüm
        </p>
        <h2 className={cx(styles.title, styles.titleWide)} data-reveal>
          Gelmeyen müşteri artık saatinizi yakmaz
        </h2>
        <div className={styles.segments} aria-hidden>
          <span className={styles.segmentOn} />
          <span />
          <span className={styles.segmentOn} />
          <span className={styles.segmentAccent} />
          <span />
          <span className={styles.segmentOn} />
          <span />
        </div>
        <ul className={styles.problems}>
          {problems.map((item) => (
            <li key={item.title} className={styles.problem} data-reveal>
              <p className={styles.problemLabel}>
                <span className={styles.badge}>Dert</span>
                {item.problem}
              </p>
              <span className={styles.icon}>{item.icon}</span>
              <h3 className={styles.cardTitle}>{item.title}</h3>
              <p className={styles.cardText}>{item.text}</p>
              <Screenshot kind={item.shot} alt={item.alt} className={styles.problemShot} />
            </li>
          ))}
        </ul>
      </section>

      <section id="nasil-calisir" className={cx(ui.container, styles.section, styles.split)}>
        <div>
          <p className={ui.eyebrow} data-reveal>
            Kapora
          </p>
          <h2 className={styles.title} data-reveal>
            Kapora doğrudan sizin hesabınıza geçer
          </h2>
          <p className={cx(ui.lead, styles.sectionLead)} data-reveal>
            OMVILA ödemeye aracılık etmez, komisyon almaz. Kapora tamamen size kalır.
          </p>
          <ol className={styles.steps}>
            {depositSteps.map((step) => (
              <li key={step.title} className={styles.step} data-reveal>
                <div>
                  <h3 className={styles.stepTitle}>{step.title}</h3>
                  <p className={styles.cardText}>{step.text}</p>
                </div>
              </li>
            ))}
          </ol>
          <Link
            href="/kapora/"
            className={cx(ui.button, ui.large, ui.secondary, styles.more)}
            data-reveal
          >
            Kaporanın nasıl çalıştığını görün
            <ArrowRight size={18} aria-hidden />
          </Link>
        </div>
        <div className={styles.splitVisual} data-reveal>
          <Screenshot
            kind="deposit"
            alt="Salon panelinde havale bekleyen randevu ve Kapora geldi butonu"
          />
        </div>
      </section>

      <DataOwnership />
      <PricingSummary />
      <TrialCta />
    </>
  );
}
