import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatMoney, formatTime, moneyInputValue, parseMoneyInput } from '@omvila/ui-web/format';
import {
  Avatar,
  Badge,
  Button,
  Modal,
  Select,
  Switch,
  TextField,
  useToast,
} from '@omvila/ui-web/panel';
import { displayStatus, statusLabels } from '@omvila/ui-web/status';
import { useQueries, useQuery, useQueryClient } from '@tanstack/react-query';
import { Gift, Plus, X } from 'lucide-react';
import { useState } from 'react';
import type { ReactNode } from 'react';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';
import { useSession } from '@/app/session';
import type { AppointmentDetail } from '@/features/calendar/api';
import { giftVoucherLookupQuery } from '@/features/gift-vouchers/api';
import { customerLoyaltyCardQuery, loyaltyProgramQuery } from '@/features/loyalty/api';
import { linesTotalMinor, ProductLines } from '@/features/products/ProductLines';
import type { ProductLine } from '@/features/products/ProductLines';
import { staffQuery } from '@/features/services/api';
import { notificationSettingsQuery } from '@/features/settings/notification-api';
import { Segmented } from '@/shared/Segmented';
import { genitive } from '@/shared/turkish';
import { customerPackagesQuery, useCompleteAppointment } from './api';
import styles from './Checkout.module.css';
import {
  amountToCollect,
  checkRows,
  depositLine,
  firstName,
  itemAmount,
  maxPaymentRows,
  methodLabels,
  redemptionMatches,
  remainderFor,
} from './checkout';
import type { CollectedMethod, PaymentRow } from './checkout';
import {
  lookupCode,
  maxGiftVoucherRows,
  suggestedMinor,
  voucherProblem,
  voucherRowErrors,
} from './gift-voucher';
import { GiftVoucherCodeField, GiftVoucherStatus } from './GiftVoucherFields';
import { earnsStamp, loyaltyGift } from './loyalty-gift';

interface CheckoutModalProps {
  detail: AppointmentDetail;
  /** Şubede bugün (paketin son kullanım günü ve "bugün 10:30–12:00"). */
  today: string;
  /** Randevu gününün etiketi ("bugün"). */
  dayLabel: string;
  onClose: () => void;
  onCompleted: () => void;
  /** 412: yan panel "Kayıt çakışması" şeridini gösterir. */
  onConflict: () => void;
}

type MethodChoice = CollectedMethod | 'GiftVoucher' | 'Package';

const collectedOptions: { value: MethodChoice; label: string }[] = (
  ['Cash', 'Card', 'Transfer'] as const
).map((value) => ({ value, label: methodLabels[value] }));
const voucherOption = { value: 'GiftVoucher' as MethodChoice, label: methodLabels.GiftVoucher };
const ordinal = ['İkinci', 'Üçüncü'];

/**
 * "Tamamla ve ödeme al" (salon-paneli/OdemeAl, dilim-05 KK5): kalemler, salonda kalan kapora, alınacak tutar, yöntem
 * ve tutar; "İkinci ödeme ekle" ile en çok üç satır. "Kart" salonun kendi POS'udur: yalnız yöntem kaydı, kart formu yok
 * (OMVILA ödeme almaz). "Paketten" müşterinin kullanılabilir paket kalemi varsa görünür ve eşleşen kalemleri paketten
 * düşer; kalan tutar için ödeme satırı kalır. Pencere başına bir Idempotency-Key; sunucu reddederse yenilenir.
 * "Sadakat hediyesini kullan" (OdemeAlHediye, C6) müşterinin hakkıyla aynı hizmetteki kalemi 0 ₺ "Hediye" yapar; o
 * kalem paketten düşülmez ve primi yazılmaz. "Hediye çeki" (OdemeAlHediyeCeki, C4) kodla çeki bulur; tutar
 * min(bakiye, kalan) önerilir, en çok iki çek. Çekle ödenen tutar tahsilat değildir (satış günü tahsil edildi).
 * "Ürünler" (OdemeAlUrun, C3; payment.collect) satılan ürünleri alınacak tutara ekler; satan personel varsayılan ilk
 * kalemin personelidir. Hediye çeki ürün tutarını ödemez: çek önerisi hizmet tutarıyla sınırlıdır.
 */
export function CheckoutModal({
  detail,
  today,
  dayLabel,
  onClose,
  onCompleted,
  onConflict,
}: CheckoutModalProps) {
  const api = useApi();
  const toast = useToast();
  const queryClient = useQueryClient();
  const { can, channels } = useSession();
  const complete = useCompleteAppointment();
  const customerId = detail.customer.brandCustomerId;
  const packages = useQuery({
    ...customerPackagesQuery(api, customerId),
    enabled: can('customer.view'),
  });
  // Değerlendirme daveti ayarı yalnız ayarları yöneten kullanıcıya okunur; bilinmiyorsa metinde anılmaz.
  const invite = useQuery({
    ...notificationSettingsQuery(api),
    enabled: can('settings.manage'),
  }).data?.reviewInviteEnabled;
  const loyaltyCard = useQuery({
    ...customerLoyaltyCardQuery(api, customerId),
    enabled: can('customer.view'),
  }).data;
  // Kural (damga veren hizmetler) yalnız ayarları yöneten kullanıcıya okunur; bilinmiyorsa damga metinde anılmaz.
  const loyaltyProgram = useQuery({
    ...loyaltyProgramQuery(api),
    enabled: can('settings.manage'),
  }).data;
  const gift = loyaltyGift(detail, loyaltyCard);
  const [useGift, setUseGift] = useState(false);
  const appliedGift = useGift ? gift : null;
  const packageDetail = appliedGift
    ? { ...detail, items: detail.items.filter((item) => item.id !== appliedGift.appointmentItemId) }
    : detail;
  const matches = redemptionMatches(packageDetail, packages.data?.items ?? [], today);
  const [usePackage, setUsePackage] = useState(false);
  const redemptions = usePackage ? matches : [];
  const [products, setProducts] = useState<ProductLine[]>([]);
  const [addingProducts, setAddingProducts] = useState(false);
  const firstStaffId =
    detail.items.find((item) => item.status !== 'Cancelled' && item.staffId)?.staffId ?? '';
  const [productSeller, setProductSeller] = useState(firstStaffId);
  const [sellerError, setSellerError] = useState<string | undefined>();
  const canSellProducts = can('payment.collect');
  const staff = useQuery({ ...staffQuery(api), enabled: products.length > 0 });
  const sellers = (staff.data?.items ?? []).filter(
    (s) => s.isActive && (s.branchIds.length === 0 || s.branchIds.includes(detail.branchId)),
  );
  const productMinor = linesTotalMinor(products);
  const serviceDue = Math.max(
    0,
    amountToCollect(detail, redemptions) - (appliedGift?.amountMinor ?? 0),
  );
  const due = serviceDue + productMinor;
  const stamp = earnsStamp(detail, loyaltyProgram, appliedGift?.appointmentItemId ?? null);
  const [rows, setRows] = useState<PaymentRow[]>(() => [
    { method: 'Cash', amount: moneyInputValue(detail.amountDue.amountMinor) },
  ]);
  const [rowErrors, setRowErrors] = useState<(string | undefined)[]>([]);
  const [codeErrors, setCodeErrors] = useState<(string | undefined)[]>([]);
  const [totalError, setTotalError] = useState<string | undefined>();
  const [key, setKey] = useState(() => idempotencyKey()['Idempotency-Key']);
  const deposit = depositLine(detail);
  const tz = detail.timeZone;
  const status = displayStatus(detail.displayStatus);
  const showRows = due > 0;
  const canUseVouchers = can('payment.collect');
  // Çek satırları: kod tamamlanınca aranır; bulunamayan kod null. Tutar boşsa min(bakiye, kalan) önerilir.
  const lookups = useQueries({
    queries: rows.map((row) => {
      const code = row.method === 'GiftVoucher' ? lookupCode(row.code ?? '') : null;
      return { ...giftVoucherLookupQuery(api, code ?? ''), enabled: code !== null };
    }),
  });
  const resolved = rows.map((row, i): PaymentRow => {
    if (row.method !== 'GiftVoucher' || !lookupCode(row.code ?? '')) {
      return row;
    }

    const lookup = lookups[i];
    const notFound = lookup?.error instanceof ApiProblem && lookup.error.status === 404;
    return { ...row, voucher: lookup?.data ?? (notFound ? null : undefined) };
  });
  const effectiveRows = resolved.map((row, i): PaymentRow => {
    if (
      row.method !== 'GiftVoucher' ||
      row.amountEdited === true ||
      !row.voucher ||
      voucherProblem(row.voucher, today)
    ) {
      return row;
    }

    const others = resolved.reduce(
      (sum, other, j) => (j === i ? sum : sum + (parseMoneyInput(other.amount) ?? 0)),
      0,
    );
    // Çek ürün tutarını ödemez: öneri, diğer çek satırları düşülmüş hizmet tutarını aşmaz.
    const otherVouchers = resolved.reduce(
      (sum, other, j) =>
        j === i || other.method !== 'GiftVoucher'
          ? sum
          : sum + (parseMoneyInput(other.amount) ?? 0),
      0,
    );
    const suggested = Math.min(
      suggestedMinor(row.voucher, others, due),
      Math.max(0, serviceDue - otherVouchers),
    );
    return { ...row, amount: suggested > 0 ? moneyInputValue(suggested) : '' };
  });
  const voucherRows = rows.filter((row) => row.method === 'GiftVoucher').length;
  const optionsFor = (row: PaymentRow, base: { value: MethodChoice; label: string }[]) =>
    canUseVouchers && (row.method === 'GiftVoucher' || voucherRows < maxGiftVoucherRows)
      ? [
          ...base.slice(0, collectedOptions.length),
          voucherOption,
          ...base.slice(collectedOptions.length),
        ]
      : base;

  const resetErrors = () => {
    setRowErrors([]);
    setCodeErrors([]);
    setTotalError(undefined);
  };

  /** Yöntem değişince: çek satırı kod ve tutarla boş açılır; çekten dönen satıra kalan tutar önerilir. */
  const chooseMethod = (index: number, method: PaymentRow['method']) => {
    const row = rows[index];
    if (method === 'GiftVoucher') {
      updateRow(index, { method, code: '', amount: '', amountEdited: false });
    } else if (row?.method === 'GiftVoucher') {
      updateRow(index, {
        method,
        code: undefined,
        amountEdited: undefined,
        amount: remainderFor(
          effectiveRows.filter((_, i) => i !== index),
          due,
        ),
      });
    } else {
      updateRow(index, { method });
    }
  };

  const updateRow = (index: number, patch: Partial<PaymentRow>) => {
    resetErrors();
    setRows((current) => current.map((row, i) => (i === index ? { ...row, ...patch } : row)));
  };

  const toggleGift = (on: boolean) => {
    resetErrors();
    setUseGift(on);
    const giftMinor = on ? (gift?.amountMinor ?? 0) : 0;
    const rest = Math.max(0, amountToCollect(detail, []) - giftMinor) + productMinor;
    setUsePackage(false);
    setRows([{ method: rows[0]?.method ?? 'Cash', amount: rest > 0 ? moneyInputValue(rest) : '' }]);
  };

  const chooseFirst = (choice: MethodChoice) => {
    resetErrors();
    if (choice === 'Package') {
      const rest = amountToCollect(detail, matches) + productMinor;
      setUsePackage(true);
      setRows([{ method: 'Cash', amount: rest > 0 ? moneyInputValue(rest) : '' }]);
      return;
    }

    if (usePackage) {
      setUsePackage(false);
      setRows([
        choice === 'GiftVoucher'
          ? { method: choice, code: '', amount: '' }
          : {
              method: choice,
              amount: moneyInputValue(detail.amountDue.amountMinor + productMinor),
            },
      ]);
      return;
    }

    chooseMethod(0, choice);
  };

  /** Ürün satırları değişince: tek (çek dışı) ödeme satırı yeni alınacak tutarı izler. */
  const changeProducts = (next: ProductLine[]) => {
    resetErrors();
    setProducts(next);
    const nextDue = serviceDue + linesTotalMinor(next);
    setRows((current) =>
      current.length === 1 && current[0] && current[0].method !== 'GiftVoucher'
        ? [{ ...current[0], amount: nextDue > 0 ? moneyInputValue(nextDue) : '' }]
        : current,
    );
  };

  /** "Kaldır" (ikinci ve üçüncü satır) ve son satırda "İkinci/Üçüncü ödeme ekle". */
  const rowActions = (index: number, last: boolean) => (
    <>
      {index > 0 ? (
        <Button
          variant="ghost"
          size="sm"
          icon={<X size={16} aria-hidden="true" />}
          onClick={() => {
            resetErrors();
            setRows((current) => current.filter((_, i) => i !== index));
          }}
        >
          Kaldır
        </Button>
      ) : null}
      {last && rows.length < maxPaymentRows ? (
        <Button
          variant="ghost"
          size="sm"
          icon={<Plus size={16} aria-hidden="true" />}
          onClick={() => {
            resetErrors();
            setRows([...rows, { method: 'Cash', amount: remainderFor(effectiveRows, due) }]);
          }}
        >
          {`${ordinal[rows.length - 1] ?? ''} ödeme ekle`}
        </Button>
      ) : null}
    </>
  );

  const onProblem = (problem: unknown) => {
    // Sunucu isteği reddetti: düzeltilmiş gövde yeni anahtarla gider (aynı anahtar farklı gövdeyle reddedilir).
    if (problem instanceof ApiProblem) {
      setKey(idempotencyKey()['Idempotency-Key']);
    }

    if (problem instanceof ApiProblem && problem.status === 412) {
      onConflict();
      return;
    }

    if (problem instanceof ApiProblem && problem.code === 'payment_total_mismatch') {
      const expected = problem.meta.expectedAmountMinor;
      setTotalError(
        typeof expected === 'number'
          ? `Alınacak tutar ${formatMoney({ amountMinor: expected, currency: detail.total.currency })} olmalı. Tutarları kontrol edin.`
          : errorMessage(problem.code),
      );
      void queryClient.invalidateQueries({ queryKey: queryKeys.appointment(detail.id) });
      return;
    }

    if (problem instanceof ApiProblem && problem.errors.productSellerStaffId) {
      setSellerError('Bu personel bu şubede çalışmıyor. Başka personel seçin.');
      return;
    }

    if (problem instanceof ApiProblem && problem.code === 'product_unavailable') {
      const productId = problem.meta.productId;
      const name = products.find((l) => l.product.id === productId)?.product.name;
      setTotalError(
        name ? `${name} satışta değil. Ürünü listeden kaldırın.` : errorMessage(problem.code),
      );
      return;
    }

    if (problem instanceof ApiProblem && problem.errors.giftVoucherRedemptions) {
      setTotalError('Hediye çeki ürün tutarını ödemez. Ürün tutarı için başka yöntem ekleyin.');
      return;
    }

    if (problem instanceof ApiProblem && problem.code === 'loyalty_reward_unavailable') {
      setTotalError(errorMessage(problem.code));
      setUseGift(false);
      void queryClient.invalidateQueries({
        queryKey: queryKeys.customerLoyaltyCard(customerId),
      });
      return;
    }

    if (problem instanceof ApiProblem && problem.code === 'gift_voucher_unavailable') {
      setTotalError(errorMessage(problem.code));
      void queryClient.invalidateQueries({ queryKey: ['gift-vouchers'] });
      return;
    }

    if (problem instanceof ApiProblem && problem.code === 'package_session_unavailable') {
      setTotalError(errorMessage(problem.code));
      setUsePackage(false);
      void packages.refetch();
      return;
    }

    toast.show({
      tone: 'hata',
      title: errorMessage(problem instanceof ApiProblem ? problem.code : undefined),
    });
    if (problem instanceof ApiProblem && problem.code === 'invalid_state_transition') {
      void queryClient.invalidateQueries({ queryKey: queryKeys.appointment(detail.id) });
      onClose();
    }
  };

  const submit = () => {
    const check = checkRows(effectiveRows, due);
    const voucherMinor = effectiveRows.reduce(
      (sum, row) => (row.method === 'GiftVoucher' ? sum + (parseMoneyInput(row.amount) ?? 0) : sum),
      0,
    );
    if (check.ok && voucherMinor > serviceDue) {
      setTotalError('Hediye çeki ürün tutarını ödemez. Ürün tutarı için başka yöntem ekleyin.');
      return;
    }

    const vouchers =
      due > 0
        ? voucherRowErrors(
            effectiveRows,
            effectiveRows.map((row) => parseMoneyInput(row.amount)),
            today,
          )
        : [];
    if (!check.ok || vouchers.some(Boolean)) {
      setRowErrors(check.ok ? [] : check.rowErrors);
      setTotalError(check.ok ? undefined : check.totalError);
      setCodeErrors(vouchers);
      return;
    }

    resetErrors();
    const currency = detail.total.currency;
    const lines = check.amounts.map((amountMinor, i) => ({
      row: effectiveRows[i],
      amount: { amountMinor, currency },
    }));
    const giftVoucherRedemptions = lines.flatMap(({ row, amount }) =>
      row?.method === 'GiftVoucher' && row.voucher
        ? [{ giftVoucherId: row.voucher.id, amount }]
        : [],
    );
    complete.mutate(
      {
        detail,
        key,
        body: {
          payments: lines.flatMap(({ row, amount }) =>
            row && row.method !== 'GiftVoucher' ? [{ method: row.method, amount }] : [],
          ),
          ...(giftVoucherRedemptions.length > 0 ? { giftVoucherRedemptions } : {}),
          ...(redemptions.length > 0
            ? {
                packageRedemptions: redemptions.map(
                  ({ appointmentItemId, customerPackageItemId }) => ({
                    appointmentItemId,
                    customerPackageItemId,
                  }),
                ),
              }
            : {}),
          ...(products.length > 0
            ? {
                productLines: products.map((l) => ({
                  productId: l.product.id,
                  quantity: l.quantity,
                })),
                ...(productSeller ? { productSellerStaffId: productSeller } : {}),
              }
            : {}),
          ...(appliedGift
            ? {
                loyaltyRewardRedemption: {
                  appointmentItemId: appliedGift.appointmentItemId,
                  loyaltyRewardId: appliedGift.loyaltyRewardId,
                },
              }
            : {}),
        },
      },
      {
        onSuccess: () => {
          void queryClient.invalidateQueries({
            queryKey: queryKeys.customerLoyaltyCard(customerId),
          });
          if (products.length > 0) {
            void queryClient.invalidateQueries({ queryKey: ['products'] });
          }
          toast.show({
            tone: 'basari',
            title: 'Randevu tamamlandı',
            ...(due > 0 ? { message: 'Ödeme kasaya işlendi.' } : {}),
          });
          onCompleted();
        },
        onError: onProblem,
      },
    );
  };

  const firstOptions =
    matches.length > 0
      ? [...collectedOptions, { value: 'Package' as MethodChoice, label: 'Paketten' }]
      : collectedOptions;
  // Hediye kaleminin personeli prim almaz; yalnız hediye kalemi varsa prim cümlesi yoktur.
  const paidStaff = [
    ...new Set(
      detail.items
        .filter((item) => item.status !== 'Cancelled' && item.id !== appliedGift?.appointmentItemId)
        .map((item) => item.staffName)
        .filter((n): n is string => !!n),
    ),
  ];
  const commission =
    appliedGift && paidStaff.length === 0
      ? 'Tamamlandığında randevu kapanır (hediye kaleminde prim yok)'
      : paidStaff.length > 0
        ? `Tamamlandığında ${paidStaff.map((n) => genitive(n)).join(' ve ')} primi hak edilir${appliedGift ? ' (hediye kaleminde prim yok)' : ''}`
        : 'Tamamlandığında randevu kapanır';
  const effects = [
    ...(products.length > 0 ? ['ürün stoktan düşer'] : []),
    ...(invite && channels.smsEnabled ? ['müşteriye değerlendirme daveti gider'] : []),
    ...(stamp ? ['sadakat kartına 1 damga eklenir'] : []),
  ];
  // SMS kapalıyken davet yalnız uygulaması olan müşteriye gider (T-177 (b)).
  const pushInvite =
    invite && !channels.smsEnabled
      ? '; müşterinin uygulaması varsa değerlendirme daveti gider'
      : '';
  const voucherNote =
    (showRows && voucherRows > 0
      ? ' Çekle ödenen tutar bugünkü tahsilata girmez; çek satıldığı gün tahsil edildi.'
      : '') + (products.length > 0 ? ' Hediye çeki ürün tutarını ödemez.' : '');
  const info = `${commission}${effects.length > 0 ? `${effects.length > 1 ? ', ' : ' ve '}${effects.join(' ve ')}` : ''}${pushInvite}.${voucherNote}`;

  return (
    <Modal
      open
      onClose={onClose}
      title="Tamamla ve ödeme al"
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            loading={complete.isPending}
            loadingLabel="Kaydediliyor…"
            onClick={submit}
          >
            Tamamla ve kaydet
          </Button>
        </>
      }
    >
      <div className={styles.body}>
        <div className={styles.customer}>
          <Avatar name={detail.customer.fullName} size="sm" />
          <span>
            <strong>{detail.customer.fullName}</strong>
            {[
              '',
              `${dayLabel} ${formatTime(detail.startUtc, tz)}–${formatTime(detail.endUtc, tz)}`,
              ...(status ? [statusLabels[status]] : []),
            ].join(' · ')}
          </span>
        </div>
        {gift ? (
          <div className={useGift ? styles.giftOn : styles.gift}>
            <Gift size={20} aria-hidden="true" className={styles.giftIcon} />
            <Switch
              className={styles.giftSwitch}
              label="Sadakat hediyesini kullan"
              description={`${String(gift.rewardCount)} hediye hakkı · ${gift.serviceName} kalemine uygulanır`}
              checked={useGift}
              onChange={(event) => {
                toggleGift(event.target.checked);
              }}
            />
          </div>
        ) : null}
        <dl className={styles.lines} aria-label="Kalemler">
          {detail.items
            .filter((item) => item.status !== 'Cancelled')
            .map((item) => (
              <div key={item.id} className={styles.line}>
                <dt>
                  {[item.serviceName, firstName(item.staffName)].filter(Boolean).join(' · ')}
                  {appliedGift?.appointmentItemId === item.id ? (
                    <Badge tone="basari">Hediye</Badge>
                  ) : null}
                </dt>
                <dd>
                  {item.paidFromPackage ? (
                    'Paketten'
                  ) : appliedGift?.appointmentItemId === item.id ? (
                    <>
                      <s className={styles.struck}>
                        {formatMoney({
                          amountMinor: itemAmount(item),
                          currency: item.price.currency,
                        })}
                      </s>{' '}
                      {formatMoney({ amountMinor: 0, currency: item.price.currency })}
                    </>
                  ) : (
                    formatMoney({ amountMinor: itemAmount(item), currency: item.price.currency })
                  )}
                </dd>
              </div>
            ))}
          {deposit ? (
            <div className={styles.line}>
              <dt>{deposit.label}</dt>
              <dd className={styles.minus}>
                {`−${formatMoney({ amountMinor: deposit.amountMinor, currency: detail.total.currency })}`}
              </dd>
            </div>
          ) : null}
          {redemptions.map((r) => (
            <div key={r.appointmentItemId} className={styles.line}>
              <dt>{`Paketten (${r.packageName} · ${r.serviceName})`}</dt>
              <dd className={styles.minus}>
                {`−${formatMoney({ amountMinor: r.amountMinor, currency: detail.total.currency })}`}
              </dd>
            </div>
          ))}
        </dl>
        {canSellProducts ? (
          <section className={styles.products} aria-labelledby="odeme-urunler">
            <div className={styles.productsHead}>
              <h3 id="odeme-urunler" className={styles.blockTitle}>
                Ürünler
              </h3>
              {addingProducts ? null : (
                <Button
                  variant="ghost"
                  size="sm"
                  icon={<Plus size={16} aria-hidden="true" />}
                  onClick={() => {
                    setAddingProducts(true);
                  }}
                >
                  Ürün ekle
                </Button>
              )}
            </div>
            {addingProducts ? (
              <ProductLines branchId={detail.branchId} lines={products} onChange={changeProducts} />
            ) : null}
            {products.length > 0 ? (
              <div className={styles.sellerRow}>
                <span>Satan personel · ürün primi</span>
                <Select
                  label="Satan personel"
                  hideLabel
                  value={productSeller}
                  error={sellerError}
                  options={sellers.map((s) => ({
                    value: s.id,
                    label: s.displayName ?? s.fullName,
                  }))}
                  onChange={(event) => {
                    setSellerError(undefined);
                    setProductSeller(event.target.value);
                  }}
                />
              </div>
            ) : null}
          </section>
        ) : null}
        <dl className={styles.lines} aria-label="Alınacak">
          <div className={styles.totalLine}>
            <dt>Alınacak</dt>
            <dd>{formatMoney({ amountMinor: due, currency: detail.total.currency })}</dd>
          </div>
        </dl>
        {showRows || matches.length > 0 ? (
          <div className={styles.payments}>
            {usePackage ? (
              <PaymentBlock
                index={0}
                title="Ödeme yöntemi"
                options={firstOptions}
                value="Package"
                onChoose={chooseFirst}
              >
                <p className={styles.packageNote}>
                  {redemptions
                    .map(
                      (r) =>
                        `${r.serviceName}: ${r.packageName}, düşümden sonra ${String(r.remainingAfter)} seans kalır`,
                    )
                    .join(' · ')}
                </p>
              </PaymentBlock>
            ) : null}
            {showRows
              ? effectiveRows.map((row, index) => {
                  const position = usePackage ? index + 1 : index;
                  const last = index === rows.length - 1;
                  const isVoucher = row.method === 'GiftVoucher';
                  return (
                    <PaymentBlock
                      key={position}
                      index={position}
                      title={
                        position === 0
                          ? 'Ödeme yöntemi'
                          : usePackage && index === 0
                            ? 'Kalan tutarın yöntemi'
                            : `${ordinal[index - 1] ?? ''} ödeme`
                      }
                      options={optionsFor(row, position === 0 ? firstOptions : collectedOptions)}
                      value={row.method}
                      onChoose={(choice) => {
                        if (position === 0) {
                          chooseFirst(choice);
                        } else if (choice !== 'Package') {
                          chooseMethod(index, choice);
                        }
                      }}
                    >
                      <div className={isVoucher ? styles.voucherRow : styles.amountRow}>
                        {isVoucher ? (
                          <GiftVoucherCodeField
                            code={row.code ?? ''}
                            error={codeErrors[index]}
                            onCode={(code) => {
                              updateRow(index, { code, amount: '', amountEdited: false });
                            }}
                          />
                        ) : null}
                        <TextField
                          className={styles.amount}
                          label="Tutar"
                          inputMode="decimal"
                          suffix="₺"
                          value={row.amount}
                          error={rowErrors[index]}
                          onChange={(event) => {
                            updateRow(index, { amount: event.target.value, amountEdited: true });
                          }}
                        />
                        {isVoucher ? null : rowActions(index, last)}
                      </div>
                      {isVoucher ? (
                        <>
                          <GiftVoucherStatus row={row} today={today} />
                          <div className={styles.amountRow}>{rowActions(index, last)}</div>
                        </>
                      ) : null}
                    </PaymentBlock>
                  );
                })
              : null}
          </div>
        ) : null}
        {totalError ? (
          <p className={styles.error} role="alert">
            {totalError}
          </p>
        ) : null}
        <p className={styles.info}>{info}</p>
      </div>
    </Modal>
  );
}

interface PaymentBlockProps {
  index: number;
  title: string;
  options: readonly { value: MethodChoice; label: string }[];
  value: MethodChoice;
  onChoose: (choice: MethodChoice) => void;
  children: ReactNode;
}

function PaymentBlock({ index, title, options, value, onChoose, children }: PaymentBlockProps) {
  return (
    <section className={styles.block} aria-label={title}>
      <h3 className={styles.blockTitle}>{title}</h3>
      <Segmented<MethodChoice>
        legend={title}
        name={`odeme-yontemi-${String(index)}`}
        options={options}
        value={value}
        onChange={onChoose}
      />
      {children}
    </section>
  );
}
