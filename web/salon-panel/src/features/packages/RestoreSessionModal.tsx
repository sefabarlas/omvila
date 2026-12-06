import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { Badge, Banner, Button, Modal, useToast } from '@omvila/ui-web/panel';
import { useState } from 'react';
import { defaultTimeZone } from '@/app/config';
import { instantLabel } from '@/features/customers/labels';
import { ConflictBanner } from '@/shared/ConflictBanner';
import { useRestorePackageSession } from './api';
import type { CustomerPackage } from './api';
import styles from './Packages.module.css';

/** Geri verilebilecek kullanımlar: randevusu Gelmedi olan ve geri dönmemiş seanslar (S-09, T-164). */
export function restorableUsages(customerPackage: CustomerPackage) {
  return customerPackage.status === 'Active'
    ? (customerPackage.usages ?? []).filter((usage) => usage.isNoShow && !usage.revertedUtc)
    : [];
}

/**
 * Seans geri ver (salon-paneli/PaketSeansGeriVer): Gelmedi randevuda yanan seans pakete döner; işlem seans defterine
 * kullanıcının adı ve saatiyle yazılır. Birden çok Gelmedi kullanımında seçim radyo listesiyle. package.sell.
 */
export function RestoreSessionModal({
  customerPackage,
  today,
  onClose,
}: {
  customerPackage: CustomerPackage;
  today: string;
  onClose: () => void;
}) {
  const toast = useToast();
  const restore = useRestorePackageSession();
  const usages = restorableUsages(customerPackage);
  const [usageId, setUsageId] = useState(usages[0]?.usageId ?? '');
  const [problem, setProblem] = useState<string | null>(null);
  const [conflict, setConflict] = useState(false);
  const after = `${String(customerPackage.remainingSessions + 1)}/${String(customerPackage.totalSessions)} seans`;

  const submit = () => {
    setProblem(null);
    restore.mutate(
      { customerPackage, usageId },
      {
        onSuccess: () => {
          toast.show({
            tone: 'basari',
            title: 'Seans geri verildi',
            message: `${customerPackage.packageName} · kalan ${after}`,
          });
          onClose();
        },
        onError: (error) => {
          if (error instanceof ApiProblem && error.status === 412) {
            setConflict(true);
            return;
          }

          setProblem(errorMessage(error instanceof ApiProblem ? error.code : undefined));
        },
      },
    );
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="Seans geri ver"
      description={`Gelmedi olarak işaretlenen randevuda yanan seans ${customerPackage.packageName} paketine geri döner. İşlem seans defterine adınızla ve saatiyle yazılır.`}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            disabled={usageId === ''}
            loading={restore.isPending}
            loadingLabel="Geri veriliyor…"
            onClick={submit}
          >
            Seansı geri ver
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {conflict ? <ConflictBanner onReload={onClose} /> : null}
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <fieldset className={styles.choices}>
          <legend className={styles.sectionTitle}>Gelmedi randevular</legend>
          {usages.map((usage) => (
            <label
              key={usage.usageId}
              className={[styles.choice, usage.usageId === usageId ? styles.choiceSelected : '']
                .filter(Boolean)
                .join(' ')}
            >
              <input
                type="radio"
                name="geri-verilecek-seans"
                value={usage.usageId}
                checked={usage.usageId === usageId}
                onChange={() => {
                  setUsageId(usage.usageId);
                }}
              />
              <span className={styles.choiceText}>
                <strong>{instantLabel(usage.appointmentStartUtc, today, defaultTimeZone)}</strong>
                <span className={styles.muted}>
                  {[usage.serviceName, usage.staffName].filter(Boolean).join(' · ')}
                </span>
              </span>
              <Badge tone="hata">Gelmedi</Badge>
            </label>
          ))}
        </fieldset>
        <dl className={[styles.summary, styles.summaryBox].join(' ')}>
          <div className={styles.summaryLine}>
            <dt>Geri verilince kalan</dt>
            <dd>{after}</dd>
          </div>
        </dl>
      </div>
    </Modal>
  );
}
