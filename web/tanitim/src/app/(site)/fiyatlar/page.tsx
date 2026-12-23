import { ChevronDown } from 'lucide-react';
import type { CSSProperties } from 'react';
import { formatCount } from '@omvila/ui-web/format';
import { JsonLd } from '@/components/JsonLd';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { pageMetadata } from '@/lib/metadata';
import {
  estimateSms,
  messagesPerAppointment,
  packageText,
  priceText,
  pricePendingText,
  pricing,
  trialEndAnswer,
  trialText,
  withVat,
} from '@/lib/pricing';
import { signUpUrl } from '@/lib/site';
import { faqPage } from '@/lib/structured-data';
import { BillingPlans } from './BillingPlans';
import { Comparison } from './Comparison';
import { SmsEstimator } from './SmsEstimator';
import styles from './page.module.css';

export const metadata = pageMetadata({
  title: 'Randevu programı fiyatları ve planları · OMVILA',
  description:
    'Planlar personel ve şube sayısına göre ayrılır; özellikler bütün planlarda aynıdır. SMS kontörüyle gönderdiğiniz kadar ödersiniz.',
  path: '/fiyatlar/',
});

/** "Örnek: ayda 300 randevu × 3 mesaj = 900 SMS → 1.000’lik paket 349 ₺ + KDV; randevu başına yaklaşık 1,16 ₺." */
function estimateExample(): string | null {
  const appointments = pricing.smsEstimator.appointmentsDefault;
  const { sms, choice } = estimateSms(appointments, 0, false);
  if (!choice) return null;
  return (
    `Örnek: ayda ${formatCount(appointments)} randevu × ${String(messagesPerAppointment())} mesaj = ` +
    `${formatCount(sms)} SMS → ${packageText(choice).replace(' yeterli', '')} ${priceText(choice.priceMinor) ?? ''} + KDV; ` +
    `randevu başına yaklaşık ${priceText(Math.round(choice.priceMinor / appointments)) ?? ''}.`
  );
}

function multiBranchPlan() {
  return pricing.plans.find((plan) => plan.extraBranchMonthlyMinor !== null);
}

// Fiyatlar.png SSS. Süre, kontör, şube ve KDV değerleri pricing.json'dan.
function faq(): { question: string; answer: string }[] {
  const multi = multiBranchPlan();
  const extra = priceText(multi?.extraBranchMonthlyMinor ?? null);
  const items = [
    { question: 'Deneme bitince ne olur?', answer: trialEndAnswer() },
    {
      question: 'Müşterilerim uygulama indirmek zorunda mı?',
      answer:
        'Hayır. Müşteri bağlantınızı açar, telefonuna gelen kodla randevu alır; üyelik ve şifre istenmez. İsteyen OMVILA uygulamasını kullanır; uygulamadaki müşteriye bildirim ücretsiz gider.',
    },
    {
      question: 'Hatırlatmalar hangi kanaldan gidiyor?',
      answer:
        'Hatırlatmalar SMS, uygulama bildirimi ve e-postayla gider. Rezervasyon bağlantınızı istediğiniz yerde kendiniz paylaşabilirsiniz.',
    },
    {
      question: 'Kapora nasıl alınır? Kartla ödeme var mı?',
      answer:
        'Müşteri kaporayı açıklama koduyla doğrudan sizin IBAN’ınıza havale eder; siz “Kapora geldi” dersiniz. OMVILA ödemeye aracılık etmez, kart bilgisi istemez, komisyon almaz.',
    },
    {
      question: 'SMS ücreti nasıl hesaplanır?',
      answer: `SMS’ler kontörle gider; Türkçe karakterli ${String(pricing.smsCharactersPerCredit)} karaktere kadar bir mesaj bir kontördür. Giriş ve doğrulama kodları kontörünüzden düşmez. Denemede ${formatCount(pricing.trialCredits)} kontör hediye edilir.`,
    },
    {
      question: 'Müşterilerimin verisi kime ait?',
      answer:
        'Size. Başka bir işletme müşterilerinizi göremez; OMVILA müşterilerinize başka işletme önermez. Listenizi istediğiniz an dışa aktarırsınız.',
    },
    {
      question: 'Mevcut müşteri listemi aktarabilir miyim?',
      answer: 'Evet. CSV dosyasıyla aktarırsınız; aynı kişi iki kez varsa birleştirirsiniz.',
    },
  ];
  if (multi && extra) {
    items.push({
      question: 'Birden çok şubem var, nasıl çalışır?',
      answer: `${multi.name}’ta ${formatCount(multi.branchesIncluded)} şube dahildir, her ek şube aylık ${extra} + KDV’dir. Müşteri kartı şubeler arasında ortaktır; şube yöneticisi yalnız kendi şubesini görür.`,
    });
  }
  items.push({
    question: 'Fatura kesiliyor mu? KDV nasıl?',
    answer: `Fiyatlar KDV hariçtir; faturada %${String(pricing.vatRatePercent)} KDV eklenir.`,
  });
  return items;
}

export default function PricingPage() {
  const trial = trialText();
  const multi = multiBranchPlan();
  const extraVat =
    multi?.extraBranchMonthlyMinor == null
      ? null
      : priceText(withVat(multi.extraBranchMonthlyMinor));
  const perAppointment = messagesPerAppointment();
  const e = pricing.smsEstimator;
  const example = estimateExample();
  const questions = faq();
  return (
    <>
      <JsonLd data={faqPage(questions)} />
      <section className={cx(ui.container, styles.intro)}>
        <p className={ui.eyebrow} data-enter>
          Fiyatlar
        </p>
        <h1
          className={styles.title}
          data-enter="slide"
          style={{ '--enter-step': 1 } as CSSProperties}
        >
          İşletmenize göre plan
        </h1>
        <p
          className={cx(ui.lead, styles.introText)}
          data-enter="slide"
          style={{ '--enter-step': 2 } as CSSProperties}
        >
          Bütün planlarda online randevu, hatırlatma, kapora takibi, bekleme listesi ve kapıda sıra
          var. {trial}, kart gerekmez.
        </p>
      </section>

      <div className={ui.container}>
        <BillingPlans signUpHref={signUpUrl()} />
        <p className={styles.allPlans}>
          Bütün planlarda: online randevu, hatırlatma, kapora takibi, bekleme listesi, kapıda sıra,
          paketler, kasa, raporlar, OMVILA İşletme ve müşteri uygulaması.
        </p>
        <p className={styles.payment}>
          Aboneliğinizi havale/EFT ile ödersiniz; açıklamaya size özel kodu yazarsınız.
          {extraVat && ` Ek şube KDV dahil ${extraVat}/ay.`}
        </p>
      </div>

      <section className={cx(ui.container, styles.section)}>
        <p className={ui.eyebrow} data-reveal>
          Karşılaştırma
        </p>
        <h2 className={styles.sectionTitle} data-reveal>
          Her plan tam ürün
        </h2>
        <p className={cx(ui.lead, styles.sectionLead)} data-reveal>
          Planlar personel ve şube sayısına göre ayrılır; özellikler bütün planlarda aynıdır.
        </p>
        <details open className={styles.compareDetails}>
          <summary>
            Karşılaştırma tablosu
            <ChevronDown size={20} aria-hidden />
          </summary>
          <Comparison />
        </details>
      </section>

      <section className={cx(ui.container, styles.section)}>
        <div className={styles.box} data-reveal>
          <p className={ui.eyebrow}>SMS kontörü</p>
          <h2 className={styles.sectionTitle}>Gönderdiğiniz kadar ödeyin</h2>
          <p className={cx(ui.lead, styles.sectionLead)}>
            Uygulamayı kullanan müşterilerinize bildirim ücretsizdir. SMS’ler kontörle gider;
            hesaplayıcıyla aylık ihtiyacınızı görün.
          </p>
          <SmsEstimator />
          <p className={styles.assumption}>
            Varsayım: randevu başına onay ve {perAppointment - 1} hatırlatma, {perAppointment}{' '}
            mesaj. Kapora açıksa 100 randevudan {e.depositSharePercent} tanesinde{' '}
            {e.depositMessages} kapora mesajı daha. Uygulamayı kullanan müşteriye onay ve hatırlatma
            bildirim olarak ücretsiz gider; kapora mesajları her zaman SMS’tir. Türkçe karakterli{' '}
            {pricing.smsCharactersPerCredit} karaktere kadar bir mesaj bir kontördür; giriş ve
            doğrulama kodları kontörünüzden düşmez.
          </p>
          {example && <p className={styles.example}>{example}</p>}
        </div>
      </section>

      <section className={cx(ui.container, styles.packagesSection)}>
        <div className={styles.tableBox} data-reveal>
          <table className={styles.packages}>
            <caption>Kontör paketleri</caption>
            <thead>
              <tr>
                <th scope="col">Paket</th>
                <th scope="col">KDV hariç</th>
                <th scope="col">KDV dahil</th>
                <th scope="col">Mesaj başına</th>
              </tr>
            </thead>
            <tbody>
              {pricing.creditPackages.map((pack) => (
                <tr key={pack.code}>
                  <th scope="row">{formatCount(pack.credits)} kontör</th>
                  {pack.priceMinor === null ? (
                    <td colSpan={3}>{pricePendingText}</td>
                  ) : (
                    <>
                      <td>{priceText(pack.priceMinor)}</td>
                      <td className={styles.muted}>{priceText(withVat(pack.priceMinor))}</td>
                      <td className={styles.muted}>
                        {priceText(Math.round(pack.priceMinor / pack.credits))}
                      </td>
                    </>
                  )}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <section id="sss" className={cx(ui.container, styles.section)}>
        <p className={ui.eyebrow}>Sık sorulanlar</p>
        <h2 className={cx(styles.sectionTitle, styles.faqTitle)}>Merak edilenler</h2>
        {questions.map((item, index) => (
          <details key={item.question} className={styles.faqItem} open={index === 0}>
            <summary>
              <h3 className={styles.question}>{item.question}</h3>
              <ChevronDown size={20} aria-hidden />
            </summary>
            <p className={styles.answer}>{item.answer}</p>
          </details>
        ))}
      </section>

      <section className={cx(ui.container, styles.section)}>
        <div className={styles.cta} data-reveal>
          <div>
            <h2 className={styles.ctaTitle}>{trial} deneyin</h2>
            <p className={styles.ctaText}>
              Kart gerekmez. Denemede {formatCount(pricing.trialCredits)} SMS kontörü hediye.
            </p>
          </div>
          <a href={signUpUrl()} className={cx(ui.button, ui.large, ui.inverse)}>
            Ücretsiz dene
          </a>
        </div>
      </section>
    </>
  );
}
