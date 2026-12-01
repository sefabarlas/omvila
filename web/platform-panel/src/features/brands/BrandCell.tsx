import { Avatar } from '@omvila/ui-web/panel';
import styles from './Brands.module.css';

/**
 * Tablonun ilk kolonu: marka avatarı, kalın marka adı ve isteğe bağlı ayrıntı ("Kuaför · İstanbul").
 * Platform listelerinde marka adı Genel bakış satırlarıyla aynı kalınlıkta (PMarkalar, PAbonelikler, Main).
 */
export function BrandCell({ name, detail }: { name: string; detail?: string }) {
  return (
    <div className={styles.brandCell}>
      <Avatar name={name} size="sm" />
      <div className={styles.brandText}>
        <span className={styles.brandName}>{name}</span>
        {detail ? <span className={styles.brandDetail}>{detail}</span> : null}
      </div>
    </div>
  );
}
