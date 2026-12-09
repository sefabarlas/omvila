import type { AppointmentDetail } from '@/features/calendar/api';
import type { CustomerLoyaltyCard, LoyaltyProgram } from '@/features/loyalty/api';
import { itemAmount } from './checkout';

// "Sadakat hediyesini kullan" (salon-paneli/OdemeAlHediye, C6). Sunucu aynı kuralı denetler
// (409 loyalty_reward_unavailable): hak Available ve süresi geçmemiş (kart yalnız kullanılabilirleri döner), hakkın
// hizmeti kalemin hizmetiyle aynı, kalem paketten düşülmemiş, kural açık. Bir randevuda en çok bir hak.

export interface LoyaltyGift {
  appointmentItemId: string;
  loyaltyRewardId: string;
  serviceName: string;
  /** Kalemin fiyatı: alınacak tutardan düşer. */
  amountMinor: number;
  /** Karttaki kullanılabilir hak sayısı ("1 hediye hakkı"). */
  rewardCount: number;
}

/** İlk kazanılan haktan başlayarak etkin ve paketten ödenmemiş bir kalemle eşleşen ilk hak. */
export function loyaltyGift(
  detail: AppointmentDetail,
  card: CustomerLoyaltyCard | undefined,
): LoyaltyGift | null {
  if (!card?.program) {
    return null;
  }

  for (const reward of card.rewards) {
    const item = detail.items.find(
      (candidate) =>
        candidate.status === 'Active' &&
        !candidate.paidFromPackage &&
        candidate.serviceId === reward.serviceId,
    );
    if (item) {
      return {
        appointmentItemId: item.id,
        loyaltyRewardId: reward.id,
        serviceName: item.serviceName,
        amountMinor: itemAmount(item),
        rewardCount: card.rewards.length,
      };
    }
  }

  return null;
}

/**
 * Bu randevu damga verir mi: kural açık ve hediye dışında damga veren etkin bir kalem var. Kural yalnız settings.manage
 * izninde okunur; bilinmiyorsa null (metinde anılmaz).
 */
export function earnsStamp(
  detail: AppointmentDetail,
  program: LoyaltyProgram | undefined,
  giftItemId: string | null,
): boolean | null {
  if (!program) {
    return null;
  }

  if (!program.isEnabled || !program.rewardService) {
    return false;
  }

  return detail.items.some(
    (item) =>
      item.status === 'Active' &&
      item.id !== giftItemId &&
      (program.eligibleScope === 'AllServices' ||
        program.eligibleServiceIds.includes(item.serviceId)),
  );
}
