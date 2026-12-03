import { formatPhone } from '@omvila/ui-web/format';
import Link from 'next/link';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { provider } from '@/lib/legal';
import { pageMetadata } from '@/lib/metadata';
import styles from './page.module.css';

export const metadata = pageMetadata({
  title: 'İletişim · OMVILA',
  description:
    'OMVILA’ya nasıl ulaşırsınız; randevu soruları için işletmeye, diğer her şey için bize.',
  path: '/yasal/iletisim/',
});

/**
 * İletişim (Iletisim.png, IletisimMobil.png). Hizmet sağlayıcının kimliği depoda yazılmaz, derlemede ortamdan gelir
 * (lib/legal.ts); telefon ve vergi bilgisi tanımlı değilse satırı çıkmaz.
 */
export default function ContactPage() {
  const who = provider();
  return (
    <div className={cx(ui.container, styles.page)}>
      <article className={styles.article}>
        <p className={ui.eyebrow}>Yasal</p>
        <h1 className={styles.title}>İletişim</h1>
        <p className={cx(ui.lead, styles.lead)}>
          OMVILA ile ilgili sorularınız, önerileriniz ve başvurularınız için bize yazın.
          Randevunuzla ilgili sorular için randevu aldığınız işletmeye başvurun.
        </p>

        <div className={styles.cards}>
          <section className={styles.card} aria-labelledby="bize-yazin">
            <h2 id="bize-yazin">Bize yazın</h2>
            <p>Hesap, abonelik, fatura ve uygulamayla ilgili her konu için.</p>
            <a className={styles.mail} href={`mailto:${who.email}`}>
              {who.email}
            </a>
            <p className={styles.muted}>E-postaları iş günlerinde yanıtlarız.</p>
          </section>
          <section className={styles.card} aria-labelledby="randevunuz">
            <h2 id="randevunuz">Randevunuzla ilgili</h2>
            <p>
              Randevu, kapora, iade ve hizmetle ilgili sorular için randevu aldığınız işletmeye
              başvurun. İşletmenin iletişim bilgileri rezervasyon sayfasında yazar.
            </p>
            <p className={styles.muted}>OMVILA ödeme almaz; kapora işletmenin hesabına gider.</p>
          </section>
          <section className={styles.card} aria-labelledby="kisisel-veriler">
            <h2 id="kisisel-veriler">Kişisel verileriniz</h2>
            <p>
              KVKK kapsamındaki başvurularınızın yolu{' '}
              <Link href="/yasal/kvkk/">KVKK aydınlatma metninde</Link> anlatılır. İşletmenin
              tuttuğu kayıtlar için işletmeye başvurun.
            </p>
          </section>
        </div>

        <section className={styles.section} aria-labelledby="hizmet-saglayici">
          <h2 id="hizmet-saglayici">Hizmet sağlayıcı bilgileri</h2>
          <p className={styles.muted}>
            6563 sayılı Elektronik Ticaretin Düzenlenmesi Hakkında Kanun uyarınca.
          </p>
          <dl className={styles.facts}>
            <div>
              <dt>Ad soyad</dt>
              <dd>{who.name}</dd>
            </div>
            <div>
              <dt>Adres</dt>
              <dd>{who.address}</dd>
            </div>
            <div>
              <dt>E-posta</dt>
              <dd>
                <a href={`mailto:${who.email}`}>{who.email}</a>
              </dd>
            </div>
            {who.phone ? (
              <div>
                <dt>Telefon</dt>
                <dd>
                  <a href={`tel:${who.phone}`}>{formatPhone(who.phone)}</a>
                </dd>
              </div>
            ) : null}
            {who.taxId ? (
              <div>
                <dt>Vergi bilgisi</dt>
                <dd>{who.taxId}</dd>
              </div>
            ) : null}
          </dl>
          <p>
            Hizmetin kuralları <Link href="/yasal/kullanim-kosullari/">kullanım koşullarında</Link>{' '}
            yazar.
          </p>
        </section>
      </article>
    </div>
  );
}
