import { Download, KeyRound, ShieldCheck, Users } from 'lucide-react';
import type { ReactNode } from 'react';
import { cx } from '@/lib/cx';
import { Screenshot } from './Screenshot';
import styles from './sections.module.css';
import ui from './ui.module.css';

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

/** "Veriniz sizde" bölümü (ana sayfa, işletme türü sayfaları). */
export function DataOwnership() {
  return (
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
          OMVILA bir pazar yeri değildir. Müşterilerinize başka işletme önerilmez, başka bir işletme
          onları göremez.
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
  );
}
