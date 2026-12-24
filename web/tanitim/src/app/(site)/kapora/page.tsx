import { ArrowRight, Ban, Banknote, Check, UserX } from 'lucide-react';
import Link from 'next/link';
import type { ReactNode } from 'react';
import { Faq } from '@/components/Faq';
import type { FaqItem } from '@/components/Faq';
import { Screenshot } from '@/components/Screenshot';
import styles from '@/components/sections.module.css';
import { TrialCta } from '@/components/TrialCta';
import ui from '@/components/ui.module.css';
import { TrialText } from '@/components/TrialOffer';
import { cx } from '@/lib/cx';
import { enter } from '@/lib/enter';
import { pageMetadata } from '@/lib/metadata';
import { signUpUrl, transferWindowText } from '@/lib/site';

export const metadata = pageMetadata({
  title: 'Randevu kaporası: komisyonsuz, doğrudan IBAN’ınıza · OMVILA',
  description:
    'Müşteri kaporayı açıklama koduyla doğrudan IBAN’ınıza havale eder. Kimden isteneceğini siz seçersiniz; OMVILA ödemeye aracılık etmez, komisyon almaz.',
  path: '/kapora/',
});

// Kapora.png "Kimden istenir": Ayarlar'daki kapora kuralının üç seçeneği (DepositPolicy).
const policies: { icon: ReactNode; label: string; title: string; text: string }[] = [
  {
    icon: <UserX size={24} aria-hidden />,
    label: 'Başlangıç ayarı',
    title: 'Yalnız daha önce gelmeyenlerden',
    text: 'Randevusuna gelmemiş müşteri yeni randevu alırken kapora ister. Düzenli müşteriniz bir fark görmez.',
  },
  {
    icon: <Banknote size={24} aria-hidden />,
    label: 'Yoğun günler ve uzun işlemler için',
    title: 'Her zaman',
    text: 'Online randevu alan her müşteriden, kaporası tanımlı hizmetlerde istenir.',
  },
  {
    icon: <Ban size={24} aria-hidden />,
    label: 'Kapora istemiyorsanız',
    title: 'Hiç kimseden',
    text: 'Randevu kaporasız alınır. Gerektiğinde tek bir randevu için panelden kapora isteyebilirsiniz.',
  },
];

const transferDetails = [
  'Alıcı adı ve IBAN’ınız',
  'Kapora tutarı',
  'O randevuya özel açıklama kodu',
  'Havale için kalan süre',
];

const actions = [
  {
    title: 'Kapora geldi',
    text: 'Havaleyi hesabınızda açıklama koduyla bulur, işaretlersiniz. Randevu onaylanır, müşteriye mesaj gider.',
  },
  {
    title: 'Hatırlat',
    text: 'Havale gecikirse müşteriye hesap bilgilerini yeniden gönderirsiniz.',
  },
  { title: 'Kaporasız onayla', text: 'Tanıdığınız müşteriyi beklemeden onaylarsınız.' },
  {
    title: 'Salon iade etti',
    text: 'İadeyi kendi hesabınızdan yapar, randevuda işaretlersiniz.',
  },
];

const questions: FaqItem[] = [
  {
    question: 'Kartla kapora neden yok?',
    answer:
      'OMVILA ödemeye aracılık etmez. Para müşteriden doğrudan sizin hesabınıza geçer; bu yüzden komisyon da yoktur, kart bilgisi de istenmez.',
  },
  {
    question: 'İadeyi kim yapar?',
    answer:
      'Siz yaparsınız. Kapora sizin hesabınızda olduğu için iadeyi de kendi hesabınızdan gönderir, randevuda “Salon iade etti” diye işaretlersiniz.',
  },
  {
    question: 'Paketten düşülen randevuda kapora istenir mi?',
    answer: 'Hayır. Müşteri seansın ücretini paketi alırken ödediği için kapora istenmez.',
  },
  {
    question: 'IBAN tanımlamazsam ne olur?',
    answer: 'Kapora istenmez, randevular kaporasız alınır. IBAN’ınızı ekleyince kapora açılır.',
  },
];

export default function DepositPage() {
  return (
    <>
      <section className={cx(ui.container, styles.hero, styles.heroEven)}>
        <div className={styles.heroText}>
          <p className={ui.eyebrow} {...enter(0)}>
            Kapora
          </p>
          <h1 className={styles.heroTitle} {...enter(1, true)}>
            Kapora sizin hesabınıza, komisyonsuz
          </h1>
          <p className={cx(ui.lead, styles.heroLead)} {...enter(2, true)}>
            Müşteri havaleyi doğrudan IBAN’ınıza yapar. OMVILA parayı görmez, tutmaz, komisyon
            almaz.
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
        <div {...enter(2)}>
          <Screenshot
            kind="account"
            alt="Salon panelinde kaporanın gönderileceği hesap ve havale süresi ayarı"
            priority
          />
        </div>
      </section>

      <section className={cx(ui.container, styles.section)}>
        <p className={ui.eyebrow} data-reveal>
          Kimden istenir
        </p>
        <h2 className={cx(styles.title, styles.titleWide)} data-reveal>
          Kaporayı kimden isteyeceğinizi siz seçersiniz
        </h2>
        <p className={cx(ui.lead, styles.sectionLead, styles.leadNarrow)} data-reveal>
          Genel kuralı bir kez belirlersiniz. İsterseniz hizmet hizmet değiştirir, kaporayı tutar ya
          da yüzde olarak yazarsınız.
        </p>
        <ul className={styles.problems}>
          {policies.map((item) => (
            <li key={item.title} className={styles.problem} data-reveal>
              <p className={styles.problemLabel}>{item.label}</p>
              <span className={styles.icon}>{item.icon}</span>
              <h3 className={styles.cardTitle}>{item.title}</h3>
              <p className={styles.cardText}>{item.text}</p>
            </li>
          ))}
        </ul>
      </section>

      <section className={cx(ui.container, styles.section, styles.split, styles.splitReverse)}>
        <div>
          <p className={ui.eyebrow} data-reveal>
            Müşteri ne görür
          </p>
          <h2 className={styles.title} data-reveal>
            Nereye, ne kadar, ne zamana kadar
          </h2>
          <p className={cx(ui.lead, styles.sectionLead)} data-reveal>
            Müşteri randevuyu aldığı sayfada havale için gereken her şeyi görür ve tek dokunuşla
            kopyalar.
          </p>
          <ul className={styles.points}>
            {transferDetails.map((text) => (
              <li key={text} data-reveal>
                <Check size={22} aria-hidden />
                <span>{text}</span>
              </li>
            ))}
          </ul>
          <p className={styles.aside} data-reveal>
            Havaleyi yapınca “Havaleyi yaptım” der, size bildirim düşer.
          </p>
        </div>
        <div className={styles.phoneVisual} data-reveal>
          <Screenshot kind="transfer" alt="Rezervasyon sayfasında havale bilgileri" />
        </div>
      </section>

      <section className={cx(ui.container, styles.section, styles.split)}>
        <div>
          <p className={ui.eyebrow} data-reveal>
            Siz ne yaparsınız
          </p>
          <h2 className={styles.title} data-reveal>
            Son söz sizde
          </h2>
          <ol className={styles.steps}>
            {actions.map((action) => (
              <li key={action.title} className={styles.step} data-reveal>
                <div>
                  <h3 className={styles.stepTitle}>{action.title}</h3>
                  <p className={styles.cardText}>{action.text}</p>
                </div>
              </li>
            ))}
          </ol>
        </div>
        <div data-reveal>
          <Screenshot
            kind="deposit"
            alt="Salon panelinde havale bekleyen randevu ve Kapora geldi butonu"
          />
        </div>
      </section>

      <section className={cx(ui.container, styles.section, styles.split)}>
        <div className={styles.phoneVisual} data-reveal>
          <Screenshot kind="waitlist" alt="Bekleme listesindeki müşteriye gelen saat teklifi" />
        </div>
        <div>
          <p className={ui.eyebrow} data-reveal>
            Kapora gelmezse
          </p>
          <h2 className={styles.title} data-reveal>
            Saat boşalır, bekleyene teklif edilir
          </h2>
          <p className={cx(ui.lead, styles.sectionLead)} data-reveal>
            Havale süresini {transferWindowText()} olarak seçersiniz. Süre dolunca randevu
            kendiliğinden iptal olur, saat bekleme listesindeki müşteriye teklif edilir.
          </p>
          <p className={styles.aside} data-reveal>
            Kapora mesajı müşteriye ulaşmadıysa randevu iptal olmaz; size haber verilir, kararı siz
            verirsiniz.
          </p>
        </div>
      </section>

      <Faq items={questions} />
      <TrialCta />
    </>
  );
}
