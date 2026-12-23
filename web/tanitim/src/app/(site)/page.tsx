import {
  ArrowRight,
  Banknote,
  Bell,
  CalendarCheck,
  Download,
  KeyRound,
  Landmark,
  ShieldCheck,
  Smartphone,
  Users,
} from 'lucide-react';
import Link from 'next/link';
import type { CSSProperties, ReactNode } from 'react';
import { JsonLd } from '@/components/JsonLd';
import { Screenshot } from '@/components/Screenshot';
import type { ScreenshotKind } from '@/components/Screenshot';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { pageMetadata } from '@/lib/metadata';
import {
  annualGiftMonths,
  branchText,
  priceText,
  pricing,
  staffText,
  trialText,
} from '@/lib/pricing';
import { reminderText, signUpUrl, site } from '@/lib/site';
import { organization, softwareApplication, website } from '@/lib/structured-data';
import styles from './page.module.css';

export const metadata = pageMetadata({
  title: 'Randevuyla çalışan işletmeler için randevu programı · OMVILA',
  description: `Online randevu, ekip takvimi, hatırlatma ve kapora takibi tek yerde. Müşteriniz uygulama indirmeden randevu alır. ${trialText()}, kart gerekmez.`,
  path: '/',
});

/**
 * Açılış girişinde sıra (global.css [data-enter]). `slide`: yalnız kayar, saydamlaşmaz; başlık ve giriş
 * metni ilk boyamada görünür kalır ve LCP adayı olur (Lighthouse bütçesi).
 */
function enter(
  step: number,
  slide = false,
): { 'data-enter': true | 'slide'; style: CSSProperties } {
  return { 'data-enter': slide ? 'slide' : true, style: { '--enter-step': step } as CSSProperties };
}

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

const dataPoints: { icon: ReactNode; text: string }[] = [
  {
    icon: <Download size={22} aria-hidden />,
    text: 'Listenizi CSV dosyasıyla getirir, istediğiniz an dışa aktarırsınız.',
  },
  {
    icon: <Users size={22} aria-hidden />,
    text: 'Aynı kişiyi iki kez girdiyseniz birleştirirsiniz.',
  },
  {
    icon: <ShieldCheck size={22} aria-hidden />,
    text: 'Sağlık bilgisi tutulmaz; doğum tarihi yerine yalnız doğum yılı istenir.',
  },
  { icon: <KeyRound size={22} aria-hidden />, text: 'Personel, müşteri telefonunu maskeli görür.' },
];

function lowestMonthlyPrice(): string | null {
  const prices = pricing.plans
    .map((plan) => plan.monthlyPriceMinor)
    .filter((price): price is number => price !== null);
  return prices.length === 0 ? null : priceText(Math.min(...prices));
}

export default function HomePage() {
  const trial = trialText();
  const lowest = lowestMonthlyPrice();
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
            {trial} · Kart gerekmez · Telefonla giriş
          </p>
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
        </div>
        <div className={styles.splitVisual} data-reveal>
          <Screenshot
            kind="deposit"
            alt="Salon panelinde havale bekleyen randevu ve Kapora geldi butonu"
          />
        </div>
      </section>

      <section className={cx(ui.container, styles.section, styles.split, styles.splitReverse)}>
        <div className={styles.splitVisual} data-reveal>
          <Screenshot kind="import" alt="Salon panelinde CSV ile müşteri aktarma ekranı" />
        </div>
        <div>
          <p className={ui.eyebrow} data-reveal>
            Veriniz sizde
          </p>
          <h2 className={styles.title} data-reveal>
            Müşterileriniz size aittir
          </h2>
          <p className={cx(ui.lead, styles.sectionLead)} data-reveal>
            OMVILA bir pazar yeri değildir. Müşterilerinize başka işletme önerilmez, başka bir
            işletme onları göremez.
          </p>
          <ul className={styles.points}>
            {dataPoints.map((point) => (
              <li key={point.text} data-reveal>
                {point.icon}
                <span>{point.text}</span>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className={cx(ui.container, styles.section)}>
        <div className={styles.pricing} data-reveal>
          <div>
            <p className={ui.eyebrow}>Fiyatlar</p>
            <h2 className={styles.pricingTitle}>
              {lowest === null ? 'Planlar ve fiyatlar' : `Aylık ${lowest}’den başlayan planlar`}
            </h2>
            <p className={styles.pricingNote}>
              {pricing.vatNote ? `${pricing.vatNote} · ` : ''}Yıllık ödemede {annualGiftMonths()} ay
              hediye
            </p>
            <Link href="/fiyatlar/" className={cx(ui.button, ui.large, ui.secondary)}>
              Fiyatları gör
              <ArrowRight size={18} aria-hidden />
            </Link>
          </div>
          <ul className={styles.planTiles}>
            {pricing.plans.map((plan) => {
              const price = priceText(plan.monthlyPriceMinor);
              return (
                <li key={plan.code}>
                  <strong className={styles.planName}>{plan.name}</strong>
                  <span className={styles.planLimits}>
                    {staffText(plan)} · {branchText(plan)}
                  </span>
                  <span className={styles.planPrice}>
                    {price ?? 'Fiyat yakında açıklanacak'}
                    {price !== null && <small>/ay</small>}
                  </span>
                </li>
              );
            })}
          </ul>
        </div>
      </section>

      <section className={cx(ui.container, styles.section)}>
        <div className={styles.cta} data-reveal>
          <div>
            <h2 className={styles.ctaTitle}>{trial} deneyin</h2>
            <p className={styles.ctaText}>
              Kart gerekmez. Denemede {pricing.trialCredits} SMS kontörü hediye. Deneme bitince
              planınızı seçersiniz; seçmezseniz verileriniz silinmez.
            </p>
          </div>
          <div className={styles.ctaActions}>
            <a href={signUpUrl()} className={cx(ui.button, ui.large, ui.inverse)}>
              Ücretsiz dene
            </a>
            <Link href="/fiyatlar/" className={cx(ui.button, ui.large, ui.inverseGhost)}>
              Fiyatları gör
            </Link>
          </div>
        </div>
      </section>
    </>
  );
}
