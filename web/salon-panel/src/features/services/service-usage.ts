import { ApiProblem } from '@omvila/api-client-ts';

export interface UsageRow {
  label: string;
  value: string;
}

/**
 * `service_in_use` (409) yanıtının satırları (salon-paneli/HizmetPasifEngel): satıştaki paket, kalan paket seansı, sadakat
 * kartı hediyesi. Başka hatada undefined.
 */
export function serviceUsageRows(problem: unknown, serviceName: string): UsageRow[] | undefined {
  if (!(problem instanceof ApiProblem) || problem.code !== 'service_in_use') {
    return undefined;
  }

  const { packageNames, remainingSessions, customerCount, isLoyaltyReward, unusedRewardCount } =
    problem.meta;
  const rows: UsageRow[] = [];
  if (Array.isArray(packageNames) && packageNames.length > 0) {
    rows.push({ label: 'Satıştaki paket', value: packageNames.join(', ') });
  }

  if (Number(remainingSessions) > 0) {
    rows.push({
      label: 'Kalan paket seansı',
      value: `${String(remainingSessions)} seans · ${String(customerCount)} müşteri`,
    });
  }

  if (isLoyaltyReward === true || Number(unusedRewardCount) > 0) {
    rows.push({ label: 'Sadakat kartı hediyesi', value: serviceName });
  }

  return rows;
}
