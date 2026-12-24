import { ShieldCheck } from 'lucide-react';
import type { ReactNode } from 'react';
import styles from './Brands.module.css';

/** "Bu görüntüleme denetim kaydına yazıldı." ve ekranın gizlilik açıklaması. */
export function AuditNote({ children }: { children: ReactNode }) {
  return (
    <aside className={styles.auditNote}>
      <ShieldCheck size={16} aria-hidden="true" />
      <p>
        <strong>Bu görüntüleme denetim kaydına yazıldı.</strong>
        {children}
      </p>
    </aside>
  );
}
