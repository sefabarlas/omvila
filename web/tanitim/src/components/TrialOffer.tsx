'use client';

import { Tag } from 'lucide-react';
import { formatCount } from '@omvila/ui-web/format';
import { trialText } from '@/lib/pricing';
import { useTrialOffer } from '@/lib/trial-offer';
import styles from './sections.module.css';

/** "14 gün ücretsiz"; kampanya sürerken kampanyanın süresi (T-188). */
export function TrialText() {
  return trialText(useTrialOffer());
}

/** "Denemede 200 SMS kontörü hediye." metnindeki cümle; hediye yoksa hiç yazılmaz. */
export function TrialGift({ unit = 'SMS kontörü hediye' }: { unit?: string }) {
  const { trialCredits } = useTrialOffer();
  return trialCredits ? `Denemede ${formatCount(trialCredits)} ${unit}.` : null;
}

/** Karşılaştırma tablosundaki "Deneme kontörü" hücresi. */
export function TrialCredits() {
  const { trialCredits } = useTrialOffer();
  return trialCredits ? formatCount(trialCredits) : '–';
}

/** MainKampanya: süren kampanyanın platform panelinde yazılan metni; kampanya yoksa çizilmez. */
export function CampaignNote() {
  const { campaign } = useTrialOffer();
  return campaign ? (
    <p className={styles.campaign}>
      <Tag size={18} aria-hidden />
      {campaign.siteText}
    </p>
  ) : null;
}
