import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatDate, formatMoney } from '@omvila/ui-web/format';
import {
  Badge,
  Banner,
  Button,
  Drawer,
  Modal,
  Skeleton,
  TextArea,
  useToast,
} from '@omvila/ui-web/panel';
import { toBranchDate } from '@omvila/ui-web/time';
import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { defaultTimeZone } from '@/app/config';
import { useSession } from '@/app/session';
import { serviceList } from '@/features/cash/cash-view';
import { methodLabels } from '@/features/checkout/checkout';
import { giftVoucherQuery, useCancelGiftVoucher } from './api';
import type { GiftVoucherDetail } from './api';
import { CopyCodeButton } from './CopyCodeButton';
import styles from './GiftVouchers.module.css';
import { giftVoucherStatusBadge } from './labels';
import { longDate } from './SellGiftVoucherModal';

const reasonMaxLength = 300;

/**
 * Hediye çeki ayrıntısı (salon-paneli/HediyeCekiDetay): kalan bakiye, kod ve "Kodu kopyala", satış (gün, şube,
 * tahsilat, satan, satın alan), kullanımlar ve "Çeki iptal et". İptal yalnız hiç kullanılmamış Aktif çekte, neden
 * zorunlu; satış tahsilatı iade işaretlenir (parayı salon kendisi iade eder).
 */
export function GiftVoucherDrawer({
  giftVoucherId,
  onClose,
}: {
  giftVoucherId: string;
  onClose: () => void;
}) {
  const api = useApi();
  const query = useQuery(giftVoucherQuery(api, giftVoucherId));
  const [cancelling, setCancelling] = useState(false);
  const voucher = query.data;

  if (!voucher) {
    return (
      <Drawer open onClose={onClose} title="Hediye çeki" titleStyle="context">
        {query.isError ? (
          <Banner
            tone="hata"
            title={errorMessage(query.error instanceof ApiProblem ? query.error.code : undefined)}
            action={
              <Button size="sm" onClick={() => void query.refetch()}>
                Tekrar dene
              </Button>
            }
          />
        ) : (
          <Skeleton variant="block" height="240px" />
        )}
      </Drawer>
    );
  }

  const cancellable = voucher.status === 'Active' && voucher.redemptions.length === 0;
  return (
    <>
      <Drawer
        open={!cancelling}
        onClose={onClose}
        title={`Hediye çeki · ${voucher.branchName} şubesinde satıldı`}
        titleStyle="context"
        footer={
          voucher.status === 'Active' ? (
            <div className={styles.drawerFoot}>
              <Button
                variant="danger"
                disabled={!cancellable}
                onClick={() => {
                  setCancelling(true);
                }}
              >
                Çeki iptal et
              </Button>
              <p className={styles.hint}>
                Kullanılmış çek iptal edilmez. Kullanılmamış çekte iptal, satış tahsilatını iade
                işaretler.
              </p>
            </div>
          ) : undefined
        }
      >
        <VoucherBody voucher={voucher} />
      </Drawer>
      {cancelling ? (
        <CancelModal
          voucher={voucher}
          onClose={() => {
            setCancelling(false);
          }}
        />
      ) : null}
    </>
  );
}

function VoucherBody({ voucher }: { voucher: GiftVoucherDetail }) {
  const { session } = useSession();
  const badge = giftVoucherStatusBadge(voucher.status);
  const branchName = (id: string) => session.branches.find((b) => b.id === id)?.name ?? '';
  const sale = [
    { label: 'Gün', value: longDate(toBranchDate(new Date(voucher.soldUtc), defaultTimeZone)) },
    { label: 'Şube', value: voucher.branchName },
    {
      label: 'Tahsilat',
      value: `${methodLabels[voucher.paymentMethod]} · ${formatMoney(voucher.amount)}`,
    },
    { label: 'Satan', value: voucher.soldByName ?? '—' },
    { label: 'Satın alan', value: voucher.purchaser?.fullName ?? '—' },
    ...(voucher.status === 'Cancelled'
      ? [
          {
            label: 'İptal',
            value: voucher.cancelledUtc
              ? longDate(toBranchDate(new Date(voucher.cancelledUtc), defaultTimeZone))
              : '—',
          },
          { label: 'İptal nedeni', value: voucher.cancelReason ?? '—' },
        ]
      : []),
  ];

  return (
    <div className={styles.detail}>
      <section className={styles.balanceCard} aria-label="Kalan bakiye">
        <div className={styles.balanceHead}>
          <span className={styles.balanceLabel}>Kalan bakiye</span>
          <Badge tone={badge.tone}>{badge.label}</Badge>
        </div>
        <strong className={styles.balanceValue}>{formatMoney(voucher.balance)}</strong>
        <span className={styles.balanceSub}>
          {`${formatMoney(voucher.amount)} çekten · son gün ${longDate(voucher.expiresOn)}`}
        </span>
      </section>
      <div className={styles.codeBox}>
        <span className={styles.codeText}>
          <span className={styles.muted}>Kod</span>
          <strong className={styles.code}>{voucher.displayCode}</strong>
        </span>
        <CopyCodeButton code={voucher.displayCode} size="sm" />
      </div>
      <section aria-labelledby="cek-satis">
        <h3 id="cek-satis" className={styles.sectionTitle}>
          Satış
        </h3>
        <dl className={styles.summary}>
          {sale.map((line) => (
            <div key={line.label} className={styles.summaryLine}>
              <dt>{line.label}</dt>
              <dd>{line.value}</dd>
            </div>
          ))}
        </dl>
      </section>
      <section aria-labelledby="cek-kullanimlar">
        <h3 id="cek-kullanimlar" className={styles.sectionTitle}>
          Kullanımlar
        </h3>
        {voucher.redemptions.length === 0 ? (
          <p className={styles.hint}>Çek henüz kullanılmadı.</p>
        ) : (
          <ul className={styles.uses}>
            {voucher.redemptions.map((use) => (
              <li key={use.id} className={styles.use}>
                <span className={styles.useText}>
                  <strong>{use.customer?.fullName ?? '—'}</strong>
                  <span className={styles.muted}>
                    {[
                      formatDate(
                        toBranchDate(new Date(use.redeemedUtc), defaultTimeZone),
                        'dayMonth',
                      ),
                      serviceList(use.serviceNames),
                      branchName(use.branchId),
                    ]
                      .filter(Boolean)
                      .join(' · ')}
                  </span>
                </span>
                <strong>{`−${formatMoney(use.amount)}`}</strong>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}

/** "Çeki iptal et": neden zorunlu (en çok 300 karakter), If-Match. 409 → çek bu arada kullanıldı. */
function CancelModal({ voucher, onClose }: { voucher: GiftVoucherDetail; onClose: () => void }) {
  const cancel = useCancelGiftVoucher();
  const toast = useToast();
  const [reason, setReason] = useState('');
  const [showError, setShowError] = useState(false);
  const [problem, setProblem] = useState<string | null>(null);
  const trimmed = reason.trim();

  const submit = () => {
    setShowError(true);
    setProblem(null);
    if (trimmed === '') {
      return;
    }

    cancel.mutate(
      { voucher, reason: trimmed },
      {
        onSuccess: () => {
          toast.show({ tone: 'basari', title: 'Çek iptal edildi', message: voucher.displayCode });
          onClose();
        },
        onError: (error) => {
          setProblem(
            error instanceof ApiProblem && error.status === 412
              ? 'Kayıt çakışması. Çek yenilendi, tekrar deneyin.'
              : error instanceof ApiProblem && error.status === 409
                ? 'Çek kullanıldığı veya durumu değiştiği için iptal edilemez.'
                : errorMessage(error instanceof ApiProblem ? error.code : undefined),
          );
        },
      },
    );
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="Çeki iptal et"
      description={`${voucher.displayCode} · ${formatMoney(voucher.amount)}`}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="danger"
            loading={cancel.isPending}
            loadingLabel="İptal ediliyor…"
            onClick={submit}
          >
            Çeki iptal et
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <TextArea
          label="İptal nedeni"
          rows={3}
          maxLength={reasonMaxLength}
          placeholder="Yanlış tutar"
          value={reason}
          error={showError && trimmed === '' ? 'İptal nedenini yazın.' : undefined}
          onChange={(event) => {
            setReason(event.target.value);
          }}
        />
        <p className={styles.hint}>
          {`Satış tahsilatı ${formatMoney(voucher.amount)} iade edildi olarak işaretlenir. Parayı müşteriye salon iade eder.`}
        </p>
      </div>
    </Modal>
  );
}
