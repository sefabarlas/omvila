import type { components } from '@omvila/api-client-ts';
import { formatDate, formatTime } from '@omvila/ui-web/format';
import { toBranchDate } from '@omvila/ui-web/time';
import { platformTimeZone } from '@/app/config';

type Schemas = components['schemas'];

export const appNames: Record<Schemas['MobileApp'], string> = {
  Customer: 'OMVILA',
  Business: 'OMVILA İşletme',
};

export const platformNames: Record<Schemas['DevicePlatform'], string> = {
  iOS: 'iOS',
  Android: 'Android',
};

/** Mağaza onayı ("1.1.0 App Store'da herkese açık"). */
export function storeName(platform: Schemas['DevicePlatform']): string {
  return platform === 'Android' ? "Google Play'de" : "App Store'da";
}

// Sunucudaki AppVersion kuralı: noktayla ayrılmış üç sayı, baştaki sıfırsız, en çok dört basamak.
const versionPattern = /^(0|[1-9]\d{0,3})\.(0|[1-9]\d{0,3})\.(0|[1-9]\d{0,3})$/;

/** "1.1.0" → [1, 1, 0]; biçim hatalıysa null. */
export function parseVersion(value: string): [number, number, number] | null {
  const match = versionPattern.exec(value.trim());
  if (!match) return null;
  return [Number(match[1]), Number(match[2]), Number(match[3])];
}

/** Sayısal karşılaştırma (1.10.0 > 1.9.0); ikisi de geçerli olmalı. */
export function compareVersions(a: string, b: string): number {
  const left = parseVersion(a);
  const right = parseVersion(b);
  if (!left || !right) return 0;
  for (let i = 0; i < 3; i += 1) {
    const diff = (left[i] ?? 0) - (right[i] ?? 0);
    if (diff !== 0) return diff;
  }
  return 0;
}

/** "Ayşe Demir · 18 Ara 14:20"; hiç düzenlenmediyse "Varsayılan". */
export function lastChangeText(policy: Schemas['AdminAppVersionPolicy']): string {
  if (!policy.updatedAtUtc) return 'Varsayılan';
  const day = toBranchDate(new Date(policy.updatedAtUtc), platformTimeZone);
  const when = `${formatDate(day, 'dayMonthShort')} ${formatTime(policy.updatedAtUtc, platformTimeZone)}`;
  return policy.updatedByName ? `${policy.updatedByName} · ${when}` : when;
}
