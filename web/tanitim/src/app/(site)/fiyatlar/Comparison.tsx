'use client';

import { Check } from 'lucide-react';
import { useState } from 'react';
import type { ReactNode } from 'react';
import { formatCount } from '@omvila/ui-web/format';
import { TrialCredits } from '@/components/TrialOffer';
import { priceText, pricing, staffCell } from '@/lib/pricing';
import type { Pricing } from '@/lib/pricing';
import styles from './page.module.css';

// Fiyatlar.png "Her plan tam ürün": planlar personel ve şube sayısına göre ayrılır, özellik kapatılmaz.
// Masaüstünde üç sütunlu tablo; 900 px altında plan sekmeli tek sütun (FiyatlarMobil.png, varsayılan önerilen plan).

type Cell = ReactNode;

interface Row {
  label: string;
  cells: Cell[];
  /** true: hücre "yok" tonunda (–, "Tek şube") */
  muted?: boolean[];
}

const everyPlan = [
  'Online randevu ve bağlantı',
  'Hatırlatma (SMS, bildirim, e-posta)',
  'Kapora havalesi',
  'Bekleme listesi',
  'Kapıda sıra',
  'Paketler',
  'Kasa ve gün kapatma',
  'Prim',
  'Raporlar',
];

const everyPlanAfter = [
  'Roller ve yetkiler',
  'CSV aktarma ve dışa aktarma',
  'OMVILA İşletme',
  'Müşteri uygulaması',
];

export function comparisonRows(data: Pricing = pricing): Row[] {
  const plans = data.plans;
  const all = (label: string): Row => ({ label, cells: plans.map(() => true as const) });
  const multi = plans.map((plan) => plan.branchesIncluded > 1);
  return [
    { label: 'Personel', cells: plans.map(staffCell) },
    {
      label: 'Şube',
      cells: plans.map((plan) =>
        plan.extraBranchMonthlyMinor === null
          ? formatCount(plan.branchesIncluded)
          : `${formatCount(plan.branchesIncluded)} dahil`,
      ),
    },
    {
      label: 'Ek şube',
      cells: plans.map((plan) => {
        const price = priceText(plan.extraBranchMonthlyMinor, data);
        return price === null ? '–' : `${price}/ay`;
      }),
      muted: plans.map((plan) => plan.extraBranchMonthlyMinor === null),
    },
    ...everyPlan.map(all),
    {
      label: 'Şubeler arası rapor',
      cells: multi.map((m) => (m ? true : 'Tek şube')),
      muted: multi.map((m) => !m),
    },
    ...everyPlanAfter.map(all),
    { label: 'Deneme kontörü', cells: plans.map(() => <TrialCredits key="deneme" />) },
  ];
}

function CellView({ cell, muted }: { cell: Cell; muted: boolean }) {
  if (cell === true) {
    return (
      <td>
        <Check size={20} className={styles.yes} aria-label="Var" />
      </td>
    );
  }
  return <td className={muted ? styles.muted : styles.value}>{cell}</td>;
}

export function Comparison() {
  const rows = comparisonRows();
  const recommended = Math.max(
    0,
    pricing.plans.findIndex((plan) => plan.recommended),
  );
  const [selected, setSelected] = useState(recommended);
  const plan = pricing.plans[selected];
  return (
    <>
      <div className={styles.tableBox}>
        <table className={styles.compare}>
          <thead>
            <tr>
              <th scope="col">Plan karşılaştırması</th>
              {pricing.plans.map((p) => (
                <th
                  key={p.code}
                  scope="col"
                  className={p.recommended ? styles.highlight : undefined}
                >
                  {p.name}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <tr key={row.label}>
                <th scope="row">{row.label}</th>
                {row.cells.map((cell, i) => (
                  <CellView
                    key={pricing.plans[i]?.code ?? i}
                    cell={cell}
                    muted={row.muted?.[i] ?? false}
                  />
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <div className={styles.compareMobile}>
        <div className={styles.planTabs} role="group" aria-label="Karşılaştırılacak plan">
          {pricing.plans.map((p, i) => (
            <button
              key={p.code}
              type="button"
              aria-pressed={i === selected}
              onClick={() => {
                setSelected(i);
              }}
            >
              {p.name}
            </button>
          ))}
        </div>
        {plan && (
          <table key={plan.code} className={styles.compareOne}>
            <caption className={styles.srOnly}>{plan.name} planı</caption>
            <thead>
              <tr>
                <th scope="col">Özellik</th>
                <th scope="col">{plan.name}</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.label}>
                  <th scope="row">{row.label}</th>
                  <CellView
                    cell={row.cells[selected] ?? '–'}
                    muted={row.muted?.[selected] ?? false}
                  />
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </>
  );
}
