import { X } from 'lucide-react';
import { useId } from 'react';
import type { ReactNode } from 'react';
import { createPortal } from 'react-dom';
import { classNames } from './Button';
import styles from './Dialog.module.css';
import { IconButton } from './IconButton';
import { useDialog } from './useDialog';

export interface DialogProps {
  open: boolean;
  onClose: () => void;
  /** Görevi söyler: "Yeni randevu". */
  title: string;
  /** Bağlam: tarih, şube. */
  description?: string;
  children?: ReactNode;
  /** Sağda en fazla iki buton: "Vazgeç" + asıl eylem. */
  footer?: ReactNode;
  closeLabel?: string;
}

export interface ModalProps extends DialogProps {
  /** Genişlik: md 480, ml 560 (TekrarIptal), lg 640, xl 720 px (HizmetEkle, YeniRandevu). */
  size?: 'md' | 'ml' | 'lg' | 'xl';
}

export interface DrawerProps extends DialogProps {
  /**
   * `context`: başlık küçük bağlam satırıdır ("Randevu · #A-20481"); asıl başlık gövdededir
   * (salon-paneli/RandevuPanel, RandevuOnayli). Varsayılan bölüm başlığı.
   */
  titleStyle?: 'section' | 'context';
  /** Genişlik: md 560, lg 600 px (salon-paneli/PersonelEkle). */
  size?: 'md' | 'lg';
}

function DialogFrame({
  kind,
  open,
  onClose,
  title,
  description,
  children,
  footer,
  closeLabel = 'Kapat',
  className,
  titleStyle = 'section',
}: DialogProps & {
  kind: 'modal' | 'drawer';
  className?: string | false | undefined;
  titleStyle?: DrawerProps['titleStyle'];
}) {
  const ref = useDialog(open, onClose);
  const titleId = useId();
  const descriptionId = useId();
  if (!open) {
    return null;
  }

  return createPortal(
    <div
      className={classNames(
        styles.overlay,
        kind === 'drawer' ? styles.drawerOverlay : styles.modalOverlay,
      )}
    >
      <div
        ref={ref}
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        aria-describedby={description ? descriptionId : undefined}
        tabIndex={-1}
        className={classNames(kind === 'modal' ? styles.modal : styles.drawer, className)}
      >
        <div className={styles.head}>
          <div>
            <h2
              id={titleId}
              className={titleStyle === 'context' ? styles.contextTitle : styles.title}
            >
              {title}
            </h2>
            {description ? (
              <p id={descriptionId} className={styles.description}>
                {description}
              </p>
            ) : null}
          </div>
          <IconButton label={closeLabel} icon={<X size={18} />} size="sm" onClick={onClose} />
        </div>
        <div className={styles.body}>{children}</div>
        {footer ? <div className={styles.foot}>{footer}</div> : null}
      </div>
    </div>,
    document.body,
  );
}

/** Odaklı kısa görev. Uzun formlar modal değil sayfa veya yan panel olur. */
export function Modal({ size = 'md', ...props }: ModalProps) {
  return (
    <DialogFrame kind="modal" className={size === 'md' ? undefined : styles[size]} {...props} />
  );
}

/** Yan panel: uzun formlar ve ayrıntılar (personel saatleri, hizmet tanımı) sağdan açılır. */
export function Drawer({ size = 'md', ...props }: DrawerProps) {
  return (
    <DialogFrame kind="drawer" className={size === 'lg' ? styles.drawerLg : undefined} {...props} />
  );
}
