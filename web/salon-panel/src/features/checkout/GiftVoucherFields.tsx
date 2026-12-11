import { formatMoney, parseMoneyInput } from '@omvila/ui-web/format';
import { TextField } from '@omvila/ui-web/panel';
import { CircleAlert, CircleCheck } from 'lucide-react';
import { untilLabel } from '@/features/packages/labels';
import styles from './Checkout.module.css';
import type { PaymentRow } from './checkout';
import { lookupCode, voucherProblem } from './gift-voucher';

/** "Çek kodu" alanı; çek, kod tamamlanınca (8 karakter) ödeme penceresinde aranır. */
export function GiftVoucherCodeField({
  code,
  error,
  onCode,
}: {
  code: string;
  error?: string | undefined;
  onCode: (code: string) => void;
}) {
  return (
    <TextField
      label="Çek kodu"
      placeholder="7K4M-Q2PX"
      autoComplete="off"
      autoCapitalize="characters"
      spellCheck={false}
      value={code}
      error={error}
      onChange={(event) => {
        onCode(event.target.value);
      }}
    />
  );
}

/** Çekin durumu: "Kalan 1.500 ₺ · 18 Kasım 2027'ye kadar · ödemeden sonra 260 ₺ kalır" veya neden kullanılamadığı. */
export function GiftVoucherStatus({ row, today }: { row: PaymentRow; today: string }) {
  const complete = lookupCode(row.code ?? '');
  if (!complete) {
    return null;
  }

  if (row.voucher === undefined) {
    return <p className={styles.voucherInfo}>Çek aranıyor…</p>;
  }

  if (row.voucher === null) {
    return (
      <p className={styles.voucherProblem} role="alert">
        <CircleAlert size={16} aria-hidden="true" />
        Bu kodla çek bulunamadı. Kodu kontrol edin.
      </p>
    );
  }

  const problem = voucherProblem(row.voucher, today);
  if (problem) {
    return (
      <p className={styles.voucherProblem} role="alert">
        <CircleAlert size={16} aria-hidden="true" />
        {problem}
      </p>
    );
  }

  const balance = row.voucher.balance;
  const left = balance.amountMinor - (parseMoneyInput(row.amount) ?? 0);
  return (
    <p className={styles.voucherOk}>
      <CircleCheck size={16} aria-hidden="true" />
      <span>
        <strong>{`Kalan ${formatMoney(balance)}`}</strong>
        {` · ${untilLabel(row.voucher.expiresOn)}`}
        {left >= 0
          ? ` · ödemeden sonra ${formatMoney({ amountMinor: left, currency: balance.currency })} kalır`
          : ''}
      </span>
    </p>
  );
}
