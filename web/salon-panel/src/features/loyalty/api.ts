import { ifMatch, unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';

export type LoyaltyProgram = components['schemas']['LoyaltyProgram'];
export type LoyaltyProgramUpdate = components['schemas']['LoyaltyProgramUpdate'];
export type LoyaltyEligibleScope = components['schemas']['LoyaltyEligibleScope'];
export type CustomerLoyaltyCard = components['schemas']['CustomerLoyaltyCard'];
export type CustomerLoyaltyReward = components['schemas']['CustomerLoyaltyReward'];
export type LoyaltyAdjustment = components['schemas']['LoyaltyAdjustmentRequest'];

/** Sadakat kartı kuralı (manageGetLoyaltyProgram; settings.manage). Hiç kaydedilmediyse configured = false, version W/"0". */
export function loyaltyProgramQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.loyaltyProgram(),
    queryFn: () => unwrap(api.GET('/api/v1/manage/brand/loyalty-program')),
  });
}

/** "Değişiklikleri kaydet" (manageUpdateLoyaltyProgram). Hedef düşerse kartlarda hak doğabileceği için müşteri sorguları yenilenir. */
export function useUpdateLoyaltyProgram() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, body }: { version: string; body: LoyaltyProgramUpdate }) =>
      unwrap(
        api.PUT('/api/v1/manage/brand/loyalty-program', {
          params: { header: ifMatch(version) },
          body,
        }),
      ),
    onSuccess: async (program) => {
      queryClient.setQueryData(queryKeys.loyaltyProgram(), program);
      await queryClient.invalidateQueries({ queryKey: ['customers'] });
    },
  });
}

/** Müşteri kartı sadakat bloğu ve Tamamla ve ödeme al hediye kutusu (manageGetCustomerLoyaltyCard; customer.view). */
export function customerLoyaltyCardQuery(api: Api, brandCustomerId: string) {
  return queryOptions({
    queryKey: queryKeys.customerLoyaltyCard(brandCustomerId),
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/manage/customers/{brandCustomerId}/loyalty-card', {
          params: { path: { brandCustomerId } },
        }),
      ),
  });
}

/** "Düzeltmeyi kaydet" (manageAdjustCustomerLoyaltyCard; loyalty.adjust). Yanıt güncel karttır. */
export function useAdjustLoyaltyCard() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({
      brandCustomerId,
      key,
      body,
    }: {
      brandCustomerId: string;
      key: string;
      body: LoyaltyAdjustment;
    }) =>
      unwrap(
        api.POST('/api/v1/manage/customers/{brandCustomerId}/loyalty-card/adjustments', {
          params: { path: { brandCustomerId }, header: { 'Idempotency-Key': key } },
          body,
        }),
      ),
    onSuccess: (card, { brandCustomerId }) => {
      queryClient.setQueryData(queryKeys.customerLoyaltyCard(brandCustomerId), card);
    },
  });
}
