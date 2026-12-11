import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatDate, formatMoney, moneyInputValue, parseMoneyInput } from '@omvila/ui-web/format';
import { Banner, Button, Modal, Select, TextField } from '@omvila/ui-web/panel';
import { addDays, branchToday } from '@omvila/ui-web/time';
import { Gift, UserPlus } from 'lucide-react';
import { useState } from 'react';
import { useClock } from '@/app/clock';
import { defaultTimeZone } from '@/app/config';
import { CustomerPicker } from '@/features/appointments/CustomerPicker';
import type { CustomerChoice } from '@/features/appointments/CustomerPicker';
import { methodLabels } from '@/features/checkout/checkout';
import { untilLabel } from '@/features/packages/labels';
import { Segmented } from '@/shared/Segmented';
import { useSellGiftVoucher } from './api';
import type { GiftVoucherDetail, GiftVoucherSaleRequest } from './api';
import { CopyCodeButton } from './CopyCodeButton';
import styles from './GiftVouchers.module.css';
import { defaultValidityDays, maxAmountMinor, minAmountMinor, validityOptions } from './labels';

type Method = GiftVoucherSaleRequest['paymentMethod'];

const methods: readonly { value: Method; label: string }[] = [
  { value: 'Cash', label: 'Nakit' },
  { value: 'Card', label: 'Kart' },
  { value: 'Transfer', label: 'Havale' },
];

/** Tutar kuralı: tam lira, 50 ₺ – 50.000 ₺ (sunucu da aynı aralıkla 400 döner). */
export function amountError(minor: number | null): string | undefined {
  if (minor === null || minor % 100 !== 0) {
    return 'Tutarı tam lira yazın: 1.000';
  }

  return minor < minAmountMinor || minor > maxAmountMinor
    ? `Tutar ${formatMoney({ amountMinor: minAmountMinor, currency: 'TRY' })} ile ${formatMoney({ amountMinor: maxAmountMinor, currency: 'TRY' })} arasında olmalı.`
    : undefined;
}

/**
 * Hediye çeki sat (salon-paneli/HediyeCekiSat) ve hazır ekranı (HediyeCekiOlustu): tutar, geçerlilik, isteğe bağlı
 * satın alan müşteri, ödeme yöntemi. OMVILA ödeme almaz: "Kart" salonun kendi POS'udur, yalnız yöntem kaydedilir.
 * Pencere başına bir Idempotency-Key. Kod SMS veya e-postayla gönderilmez; salon müşteriye kendisi verir.
 */
export function SellGiftVoucherModal({
  branchId,
  branchName,
  onClose,
}: {
  branchId: string;
  branchName: string;
  onClose: () => void;
}) {
  const clock = useClock();
  const sell = useSellGiftVoucher();
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [amountText, setAmountText] = useState(moneyInputValue(100_000));
  const [validityDays, setValidityDays] = useState(defaultValidityDays);
  const [choice, setChoice] = useState<CustomerChoice | null>(null);
  const [method, setMethod] = useState<Method>('Card');
  const [showErrors, setShowErrors] = useState(false);
  const [problem, setProblem] = useState<string | null>(null);
  const [sold, setSold] = useState<GiftVoucherDetail | null>(null);
  const today = branchToday(clock, defaultTimeZone);
  const minor = parseMoneyInput(amountText);
  const error = amountError(minor);
  const amount = { amountMinor: minor ?? 0, currency: 'TRY' as const };

  if (sold) {
    return <CreatedModal voucher={sold} onClose={onClose} />;
  }

  const submit = () => {
    setShowErrors(true);
    setProblem(null);
    if (error || minor === null) {
      return;
    }

    sell.mutate(
      {
        key,
        body: {
          branchId,
          amount,
          validityDays,
          paymentMethod: method,
          purchaserCustomerId: choice?.kind === 'existing' ? choice.customer.id : null,
        },
      },
      {
        onSuccess: setSold,
        onError: (failure) => {
          setProblem(errorMessage(failure instanceof ApiProblem ? failure.code : undefined));
        },
      },
    );
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="Hediye çeki sat"
      size="ml"
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            loading={sell.isPending}
            loadingLabel="Kaydediliyor…"
            onClick={submit}
          >
            {error ? 'Çeki oluştur' : `${formatMoney(amount)} al ve çeki oluştur`}
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <p className={styles.branchStrip}>
          <Gift size={16} aria-hidden="true" />
          <span>
            <strong>{branchName}</strong> şubesinde satılır · bütün şubelerde geçerli
          </span>
        </p>
        <div className={styles.row}>
          <TextField
            label="Tutar"
            inputMode="numeric"
            suffix="₺"
            autoComplete="off"
            value={amountText}
            error={showErrors ? error : undefined}
            onChange={(event) => {
              setAmountText(event.target.value);
            }}
          />
          <Select
            label="Geçerlilik"
            value={String(validityDays)}
            options={validityOptions.map((o) => ({ value: String(o.days), label: o.label }))}
            onChange={(event) => {
              setValidityDays(Number(event.target.value));
            }}
          />
        </div>
        {choice ? (
          <CustomerPicker
            label="Satın alan müşteri (isteğe bağlı)"
            value={choice}
            onChange={setChoice}
            today={today}
            allowNew={false}
          />
        ) : (
          <div className={styles.purchaser}>
            <h3 className={styles.sectionTitle}>
              Satın alan müşteri <span className={styles.muted}>(isteğe bağlı)</span>
            </h3>
            <Button
              icon={<UserPlus size={16} aria-hidden="true" />}
              className={styles.pickButton}
              onClick={() => {
                setChoice({ kind: 'search' });
              }}
            >
              Müşteri seç
            </Button>
          </div>
        )}
        <dl className={styles.summary}>
          <div className={styles.summaryLine}>
            <dt>Son gün</dt>
            <dd>{untilLabel(addDays(today, validityDays))}</dd>
          </div>
          <div className={styles.summaryLine}>
            <dt>Kullanım</dt>
            <dd>Randevu ödemesinde, kodla</dd>
          </div>
          <div className={[styles.summaryLine, styles.summaryTotal].join(' ')}>
            <dt>Tutar</dt>
            <dd>{error ? '—' : formatMoney(amount)}</dd>
          </div>
        </dl>
        <section className={styles.method} aria-labelledby="cek-odeme-yontemi">
          <h3 id="cek-odeme-yontemi" className={styles.sectionTitle}>
            Ödeme yöntemi
          </h3>
          <Segmented<Method>
            legend="Ödeme yöntemi"
            name="cek-odeme-yontemi"
            options={methods}
            value={method}
            onChange={setMethod}
          />
        </section>
        <p className={styles.hint}>
          Çek yalnız salonunuzda randevu ödemesinde kullanılır; online satılmaz. Satış bugünkü
          kasaya tahsilat olarak yazılır, satış primi yoktur.
        </p>
      </div>
    </Modal>
  );
}

/** Hediye çeki hazır (HediyeCekiOlustu): kod, tutar, son gün, tahsilat, satın alan; "Kodu kopyala". */
function CreatedModal({ voucher, onClose }: { voucher: GiftVoucherDetail; onClose: () => void }) {
  return (
    <Modal
      open
      onClose={onClose}
      title="Hediye çeki hazır"
      footer={
        <>
          <CopyCodeButton code={voucher.displayCode} />
          <Button variant="primary" onClick={onClose}>
            Kapat
          </Button>
        </>
      }
    >
      <div className={styles.created}>
        <span className={styles.createdIcon} aria-hidden="true">
          <Gift size={20} />
        </span>
        <span className={styles.createdLabel}>Çek kodu</span>
        <strong className={styles.createdCode}>{voucher.displayCode}</strong>
      </div>
      <dl className={styles.summary}>
        <div className={styles.summaryLine}>
          <dt>Tutar</dt>
          <dd>{formatMoney(voucher.amount)}</dd>
        </div>
        <div className={styles.summaryLine}>
          <dt>Son gün</dt>
          <dd>{longDate(voucher.expiresOn)}</dd>
        </div>
        <div className={styles.summaryLine}>
          <dt>Tahsilat</dt>
          <dd>{`${methodLabels[voucher.paymentMethod]} · bugünkü kasaya yazıldı`}</dd>
        </div>
        <div className={styles.summaryLine}>
          <dt>Satın alan</dt>
          <dd>{voucher.purchaser?.fullName ?? '—'}</dd>
        </div>
      </dl>
      <p className={styles.hint}>
        Kodu müşteriye verin; çek kodla kullanılır. Kod SMS veya e-postayla gönderilmez.
      </p>
    </Modal>
  );
}

/** "2027-11-25" → "25 Kasım 2027". */
export function longDate(localDate: string): string {
  return `${formatDate(localDate, 'dayMonth')} ${localDate.slice(0, 4)}`;
}
