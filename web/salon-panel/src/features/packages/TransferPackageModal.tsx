import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatDate } from '@omvila/ui-web/format';
import { Banner, Button, Modal, useToast } from '@omvila/ui-web/panel';
import { useState } from 'react';
import { CustomerPicker } from '@/features/appointments/CustomerPicker';
import type { CustomerChoice } from '@/features/appointments/CustomerPicker';
import { ConflictBanner } from '@/shared/ConflictBanner';
import { dative, genitive } from '@/shared/turkish';
import { useTransferCustomerPackage } from './api';
import type { CustomerPackage } from './api';
import styles from './Packages.module.css';

/** Devredilebilir mi: devredilebilir tanımdan satılmış, etkin ve kalan seansı olan paket (T-164). */
export function canTransfer(customerPackage: CustomerPackage): boolean {
  return (
    customerPackage.isTransferable &&
    customerPackage.status === 'Active' &&
    customerPackage.remainingSessions > 0
  );
}

/** "Fön · 2 seans, Kesim · 1 seans": kalan seansı olan kalemler. */
function remainingLabel(customerPackage: CustomerPackage): string {
  return customerPackage.items
    .filter((item) => item.remainingSessions > 0)
    .map((item) => `${item.serviceName} · ${String(item.remainingSessions)} seans`)
    .join(', ');
}

/**
 * Paketi devret (salon-paneli/PaketDevret): kalan seanslar aynı işletmedeki başka bir müşterinin kartına geçer, son gün
 * değişmez; bu kartta paket "Devredildi" kalır. Müşteri ad veya telefonla aranır (yalnız kayıtlı müşteri). package.sell.
 */
export function TransferPackageModal({
  customerPackage,
  today,
  onClose,
}: {
  customerPackage: CustomerPackage;
  today: string;
  onClose: () => void;
}) {
  const toast = useToast();
  const transfer = useTransferCustomerPackage();
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [choice, setChoice] = useState<CustomerChoice>({ kind: 'search' });
  const [error, setError] = useState<string | undefined>();
  const [problem, setProblem] = useState<string | null>(null);
  const [conflict, setConflict] = useState(false);
  const target = choice.kind === 'existing' ? choice.customer : null;
  const sameCustomer = 'Paketi bu kartın dışında bir müşteriye devredin.';

  const submit = () => {
    setProblem(null);
    if (!target) {
      setError('Devralacak müşteriyi seçin.');
      return;
    }

    if (target.id === customerPackage.customer.brandCustomerId) {
      setError(sameCustomer);
      return;
    }

    setError(undefined);
    transfer.mutate(
      { customerPackage, key, toBrandCustomerId: target.id },
      {
        onSuccess: () => {
          toast.show({
            tone: 'basari',
            title: `Paket ${dative(target.fullName)} devredildi`,
            message: `${customerPackage.packageName} · ${String(customerPackage.remainingSessions)} seans`,
          });
          onClose();
        },
        onError: (problemError) => {
          if (problemError instanceof ApiProblem && problemError.status === 412) {
            setConflict(true);
            return;
          }

          if (problemError instanceof ApiProblem && problemError.errors.toBrandCustomerId) {
            setError(sameCustomer);
            return;
          }

          setProblem(
            errorMessage(problemError instanceof ApiProblem ? problemError.code : undefined),
          );
        },
      },
    );
  };

  return (
    <Modal
      open
      size="lg"
      onClose={onClose}
      title="Paketi devret"
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            loading={transfer.isPending}
            loadingLabel="Devrediliyor…"
            onClick={submit}
          >
            Paketi devret
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {conflict ? <ConflictBanner onReload={onClose} /> : null}
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <dl className={[styles.summary, styles.summaryBox].join(' ')}>
          <div className={styles.summaryLine}>
            <dt>Paket</dt>
            <dd>{customerPackage.packageName}</dd>
          </div>
          <div className={styles.summaryLine}>
            <dt>Devredilecek</dt>
            <dd>{remainingLabel(customerPackage)}</dd>
          </div>
          <div className={styles.summaryLine}>
            <dt>Son gün</dt>
            <dd>{formatDate(customerPackage.expiresOn, 'dayMonth')}</dd>
          </div>
        </dl>
        <CustomerPicker
          label="Devralacak müşteri"
          value={choice}
          onChange={(value) => {
            setError(undefined);
            setChoice(value);
          }}
          today={today}
          allowNew={false}
          error={error}
        />
        <p className={styles.hint}>
          {`Kalan seanslar ${target ? `${genitive(target.fullName)} kartına` : 'seçtiğiniz müşterinin kartına'} geçer, son gün değişmez. Bu kartta paket "Devredildi" olarak kalır; işlem geri alınamaz.`}
        </p>
      </div>
    </Modal>
  );
}
