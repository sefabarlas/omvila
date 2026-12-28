import { Download } from 'lucide-react';
import { cx } from '@/lib/cx';
import ui from '../ui.module.css';
import styles from './guide.module.css';

/** Yazının başındaki Excel şablonu kutusu (RehberDefter.png); dosyalar public/rehber/ altında. */
export function GuideDownload({ title, file }: { title: string; file: string }) {
  return (
    <div className={styles.download}>
      <div>
        <p className={styles.downloadTitle}>{title}</p>
        <p className={styles.downloadNote}>Excel dosyası (.xlsx) · Üyelik gerekmez</p>
      </div>
      <a href={file} download className={cx(ui.button, ui.large, ui.primary)}>
        <Download size={18} aria-hidden />
        Şablonu indir
      </a>
    </div>
  );
}
