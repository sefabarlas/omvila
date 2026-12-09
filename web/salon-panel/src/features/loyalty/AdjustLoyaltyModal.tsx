import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { Banner, Button, Modal, TextField, useToast } from '@omvila/ui-web/panel';
import { Minus, Plus } from 'lucide-react';
import { useState } from 'react';
import { Segmented } from '@/shared/Segmented';
import { useAdjustLoyaltyCard } from './api';
import type { CustomerLoyaltyCard, LoyaltyAdjustment } from './api';
import styles from './CustomerLoyalty.module.css';

const reasonMax = 200;
const directions = [
  { value: 'Add', label: 'Damga ekle' },
  { value: 'Remove', label: 'Damga geri al' },
] as const;

/**
 * Damgayı düzelt (salon-paneli/SadakatDuzelt): kâğıt karttan geçen damgayı ekler veya yanlış damgayı geri alır.
 * Sayı 1…hedef (geri almada en çok mevcut damga), neden zorunlu; önizleme düzeltmeden sonraki sayıyı gösterir
 * (hedefe ulaşırsa hak doğar ve sayaç kalandan devam eder). Pencere başına bir Idempotency-Key.
 */
export function AdjustLoyaltyModal({
  brandCustomerId,
  card,
  stampTarget,
  onClose,
}: {
  brandCustomerId: string;
  card: CustomerLoyaltyCard;
  stampTarget: number;
  onClose: () => void;
}) {
  const toast = useToast();
  const adjust = useAdjustLoyaltyCard();
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [direction, setDirection] = useState<LoyaltyAdjustment['direction']>('Add');
  const [count, setCount] = useState(1);
  const [reason, setReason] = useState('');
  const [touched, setTouched] = useState(false);
  const max = direction === 'Add' ? stampTarget : card.stampCount;
  const total = direction === 'Add' ? card.stampCount + count : card.stampCount - count;
  const earned = Math.floor(total / stampTarget);
  const after = total % stampTarget;
  const problem = adjust.error instanceof ApiProblem ? adjust.error : undefined;
  const reasonError =
    touched && reason.trim() === ''
      ? 'Düzeltmenin nedenini yazın.'
      : problem?.errors.reason
        ? 'Neden en çok 200 karakter olabilir.'
        : undefined;

  const submit = () => {
    setTouched(true);
    if (reason.trim() === '' || count < 1 || count > max) {
      return;
    }

    adjust.mutate(
      { brandCustomerId, key, body: { direction, count, reason: reason.trim() } },
      {
        onSuccess: () => {
          toast.show({ tone: 'basari', title: 'Damga düzeltildi' });
          onClose();
        },
      },
    );
  };

  return (
    <Modal
      open
      title="Damgayı düzelt"
      onClose={onClose}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            disabled={max < 1}
            loading={adjust.isPending}
            loadingLabel="Kaydediliyor…"
            onClick={submit}
          >
            Düzeltmeyi kaydet
          </Button>
        </>
      }
    >
      <div className={styles.dialogBody}>
        <p className={styles.lead}>
          Kâğıt karttan geçen damgaları ekleyin veya yanlış düşen damgayı geri alın. Düzeltme
          adınızla ve saatiyle kaydedilir; müşteriye bildirim gitmez.
        </p>
        <div className={styles.field}>
          <span className={styles.label} aria-hidden="true">
            İşlem
          </span>
          <Segmented<LoyaltyAdjustment['direction']>
            legend="İşlem"
            name="sadakat-islem"
            options={directions}
            value={direction}
            onChange={(value) => {
              setDirection(value);
              setCount(1);
            }}
          />
        </div>
        <div className={styles.field}>
          <span className={styles.label} id="sadakat-sayi">
            Damga sayısı
          </span>
          <div className={styles.stepper} role="group" aria-labelledby="sadakat-sayi">
            <Button
              aria-label="Bir azalt"
              icon={<Minus size={14} aria-hidden="true" />}
              disabled={count <= 1}
              onClick={() => {
                setCount((value) => Math.max(1, value - 1));
              }}
            />
            <output className={styles.stepperValue} aria-live="polite">
              {String(count)}
            </output>
            <Button
              aria-label="Bir artır"
              icon={<Plus size={14} aria-hidden="true" />}
              disabled={count >= max}
              onClick={() => {
                setCount((value) => Math.min(max, value + 1));
              }}
            />
          </div>
          {max < 1 ? <p className={styles.hint}>Geri alınacak damga yok.</p> : null}
        </div>
        <TextField
          label="Neden"
          value={reason}
          maxLength={reasonMax}
          autoComplete="off"
          hint="Kayıtta görünür; müşteriye gösterilmez."
          error={reasonError}
          onChange={(event) => {
            setReason(event.target.value);
          }}
          onBlur={() => {
            setTouched(true);
          }}
        />
        {max >= 1 ? (
          <div className={styles.after}>
            <span>Düzeltmeden sonra</span>
            <strong>
              {`${String(after)}/${String(stampTarget)} damga${earned > 0 ? ` · ${String(earned)} hediye hakkı` : ''}`}
            </strong>
          </div>
        ) : null}
        {adjust.isError && !problem?.errors.reason ? (
          <Banner tone="hata" title="Düzeltme kaydedilemedi">
            {errorMessage(problem?.code)}
          </Banner>
        ) : null}
      </div>
    </Modal>
  );
}
