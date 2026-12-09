import { unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import {
  infiniteQueryOptions,
  queryOptions,
  useMutation,
  useQueryClient,
} from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';

export type RebookDueCustomer = components['schemas']['RebookDueCustomer'];

/**
 * Tekrar zamanı gelen müşteriler (manageListRebookDueCustomers; dilim 7). Sıra sunucudadır (gecikme oranı); total Genel bakış
 * satırının sayısıdır. Yalnız customer.phone.view ile çağrılır.
 */
export function rebookDueQuery(api: Api, limit: number) {
  return infiniteQueryOptions({
    queryKey: queryKeys.rebookDue(limit),
    queryFn: ({ pageParam }) =>
      unwrap(
        api.GET('/api/v1/manage/customers/rebook-due', {
          params: { query: { limit, ...(pageParam ? { cursor: pageParam } : {}) } },
        }),
      ),
    initialPageParam: null as string | null,
    getNextPageParam: (last) => last.nextCursor,
  });
}

/** İlk iki adın gösterildiği özet. */
const summaryNames = 2;

/** Genel bakış satırı (dilim 7 kriter 10): sayı (total) ve ilk iki ad; ilk sayfa yeter. */
export function rebookDueSummaryQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.rebookDueSummary,
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/manage/customers/rebook-due', {
          params: { query: { limit: summaryNames } },
        }),
      ),
  });
}

/** "Arandı" (manageMarkCustomerCalled): müşteri 14 gün listeden düşer; liste ve Genel bakış satırı yenilenir. */
export function useMarkCustomerCalled() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (brandCustomerId: string) =>
      unwrap(
        api.POST('/api/v1/manage/customers/{brandCustomerId}/rebook-call', {
          params: { path: { brandCustomerId } },
        }),
      ),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['customers', 'rebook-due'] }),
  });
}
