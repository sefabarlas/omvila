import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatMoney } from '@omvila/ui-web/format';
import { Banner, Button, EmptyState, Modal, Skeleton, useToast } from '@omvila/ui-web/panel';
import { useQuery } from '@tanstack/react-query';
import { useId, useState } from 'react';
import { useApi } from '@/app/api-context';
import { subscriptionPlansQuery, useSelectPlan } from './api';
import type { BillingCycle, SubscriptionDetail, SubscriptionPlan } from './api';
import { cycle as cycleWord, planLimitReason, planLimits, planMissing } from './labels';
import styles from './Subscription.module.css';

type Failure = { kind: 'conflict' } | { kind: 'other'; text: string };

const cycles: { value: BillingCycle; label: string }[] = [
  { value: 'Monthly', label: 'Aylık' },
  { value: 'Yearly', label: 'Yıllık' },
];

const priceOf = (plan: SubscriptionPlan, cycle: BillingCycle) =>
  cycle === 'Yearly' ? plan.yearlyPrice : plan.monthlyPrice;
const totalOf = (plan: SubscriptionPlan, cycle: BillingCycle) =>
  cycle === 'Yearly' ? plan.yearlyTotal : plan.monthlyTotal;

export interface PlanSelectModalProps {
  open: boolean;
  detail: SubscriptionDetail;
  onClose: () => void;
  /** 412: güncel aboneliği yeniden okur. */
  onRefresh: () => void;
}

/**
 * "Plan seç" (salon-paneli/PlanSec; T-192): etkin planlar fiyatlarıyla, aylık veya yıllık. Personel veya şube sınırı aşan
 * plan pasiftir ve nedeni yazar; kesin denetim sunucudadır (409 plan_limit_exceeded). 412'de "Kayıt çakışması" + Yenile.
 */
export function PlanSelectModal({ open, ...props }: PlanSelectModalProps) {
  return open ? <PlanSelectDialog {...props} /> : null;
}

function PlanSelectDialog({ detail, onClose, onRefresh }: Omit<PlanSelectModalProps, 'open'>) {
  const toast = useToast();
  const plans = useQuery({ ...subscriptionPlansQuery(useApi()), refetchOnMount: 'always' });
  const select = useSelectPlan();
  const missing = planMissing(detail);
  const [cycle, setCycle] = useState<BillingCycle>(detail.billingCycle);
  const [selected, setSelected] = useState<string | null>(missing ? null : detail.plan.code);
  const [failure, setFailure] = useState<Failure | null>(null);
  const items = plans.data?.items ?? [];
  const available = (plan: SubscriptionPlan) =>
    !plan.staffLimitExceeded && !plan.branchLimitExceeded && priceOf(plan, cycle) !== null;
  const chosen = items.find((plan) => plan.code === selected && available(plan));
  const total = chosen ? totalOf(chosen, cycle) : null;
  const unchanged = !missing && chosen?.code === detail.plan.code && cycle === detail.billingCycle;

  const save = () => {
    if (!chosen) return;
    setFailure(null);
    select.mutate(
      { version: detail.version ?? '', body: { planCode: chosen.code, billingCycle: cycle } },
      {
        onSuccess: () => {
          toast.show({
            tone: 'basari',
            title: 'Planınız seçildi',
            message: `${chosen.name} · ${cycleWord[cycle]}`,
          });
          onClose();
        },
        onError: (problem) => {
          if (problem instanceof ApiProblem && problem.status === 412) {
            setFailure({ kind: 'conflict' });
            return;
          }

          const code = problem instanceof ApiProblem ? problem.code : undefined;
          if (code === 'plan_limit_exceeded') {
            // Personel veya şube bu arada eklendi: sınır bilgisi tazelenir, plan nedeniyle birlikte pasif olur.
            void plans.refetch();
          }

          setFailure({
            kind: 'other',
            text:
              code === 'plan_limit_exceeded'
                ? 'Personel veya şube sayınız bu planın sınırını aşıyor.'
                : errorMessage(code),
          });
        },
      },
    );
  };

  return (
    <Modal
      open
      onClose={onClose}
      size="ml"
      title="Plan seç"
      description="Plan hemen geçerli olur. İlk ödemenize kadar değiştirebilirsiniz."
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            disabled={!chosen || unchanged}
            loading={select.isPending}
            loadingLabel="Seçiliyor…"
            onClick={save}
          >
            Planı seç
          </Button>
        </>
      }
    >
      {plans.isPending ? (
        <Skeleton variant="block" height="320px" />
      ) : plans.isError ? (
        <EmptyState
          headingLevel={3}
          title="Planlar yüklenemedi"
          description={errorMessage(
            plans.error instanceof ApiProblem ? plans.error.code : undefined,
          )}
          actions={<Button onClick={() => void plans.refetch()}>Tekrar dene</Button>}
        />
      ) : items.length === 0 ? (
        <EmptyState
          headingLevel={3}
          title="Seçilebilir plan yok"
          description="Planlar tanımlandığında burada görünür."
        />
      ) : (
        <div className={styles.planForm}>
          {failure?.kind === 'conflict' ? (
            <Banner
              tone="uyari"
              title="Kayıt çakışması"
              action={
                <Button
                  size="sm"
                  onClick={() => {
                    setFailure(null);
                    onRefresh();
                  }}
                >
                  Yenile
                </Button>
              }
            >
              Aboneliğiniz bu arada değişti. Yenileyip tekrar seçin.
            </Banner>
          ) : failure ? (
            <Banner tone="hata" title="Plan seçilemedi">
              {failure.text}
            </Banner>
          ) : null}
          {detail.hasOpenInvoice ? (
            <Banner tone="bilgi" title="Kesilmiş faturanız değişmez">
              Yeni plan sonraki faturadan uygulanır; şimdi açık faturanızı ödersiniz.
            </Banner>
          ) : null}
          <fieldset className={styles.planGroup}>
            <legend className={styles.planLegend}>Fatura dönemi</legend>
            <div className={styles.cycleList}>
              {cycles.map((option) => (
                <label key={option.value} className={styles.cycleOption}>
                  <input
                    type="radio"
                    name="fatura-donemi"
                    value={option.value}
                    checked={cycle === option.value}
                    className={styles.packageRadio}
                    onChange={() => {
                      setCycle(option.value);
                    }}
                  />
                  <span className={styles.packageName}>{option.label}</span>
                </label>
              ))}
            </div>
          </fieldset>
          <fieldset className={styles.planGroup}>
            <legend className={styles.planLegend}>Plan</legend>
            {items.map((plan) => (
              <PlanOption
                key={plan.code}
                plan={plan}
                cycle={cycle}
                reason={planLimitReason(plan, {
                  staff: detail.staff.count,
                  branches: detail.branches.count,
                })}
                disabled={!available(plan)}
                checked={chosen?.code === plan.code}
                onSelect={() => {
                  setSelected(plan.code);
                }}
              />
            ))}
          </fieldset>
          {total ? (
            <p className={styles.planTotal} role="status">
              <span>
                {detail.hasOpenInvoice
                  ? 'Sonraki fatura (KDV dahil)'
                  : 'Ödenecek tutar (KDV dahil)'}
              </span>
              <strong>{formatMoney(total)}</strong>
            </p>
          ) : null}
        </div>
      )}
    </Modal>
  );
}

function PlanOption({
  plan,
  cycle,
  reason,
  disabled,
  checked,
  onSelect,
}: {
  plan: SubscriptionPlan;
  cycle: BillingCycle;
  reason: string | null;
  disabled: boolean;
  checked: boolean;
  onSelect: () => void;
}) {
  const id = useId();
  const price = priceOf(plan, cycle);
  return (
    <label
      className={
        disabled ? `${styles.planOption ?? ''} ${styles.planDisabled ?? ''}` : styles.planOption
      }
    >
      <input
        type="radio"
        name="plan"
        value={plan.code}
        checked={checked}
        disabled={disabled}
        aria-labelledby={`${id}-ad`}
        aria-describedby={`${id}-ayrinti ${id}-fiyat`}
        className={styles.packageRadio}
        onChange={onSelect}
      />
      <span className={styles.planText}>
        <span id={`${id}-ad`} className={styles.packageName}>
          {plan.name}
        </span>
        <span id={`${id}-ayrinti`} className={styles.planDetails}>
          <span className={styles.muted}>{planLimits(plan)}</span>
          {reason ? <span className={styles.planReason}>{reason}</span> : null}
        </span>
      </span>
      <span id={`${id}-fiyat`} className={styles.planPrice}>
        {price ? (
          <>
            <strong>{formatMoney(price)}</strong>
            <span className={styles.muted}>
              {cycle === 'Yearly' ? 'yılda + KDV' : 'ayda + KDV'}
            </span>
          </>
        ) : (
          <span className={styles.muted}>Fiyat henüz tanımlı değil</span>
        )}
      </span>
    </label>
  );
}
