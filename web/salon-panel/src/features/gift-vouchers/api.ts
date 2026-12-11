import { ifMatch, unwrap } from '@omvila/api-client-ts';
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

// Hediye çekleri (Dilim 9, C4): liste, satış, ayrıntı, iptal. Yalnız üretilmiş istemciyle (api-client-ts).
export type GiftVoucherSummary = components['schemas']['GiftVoucherSummary'];
export type GiftVoucherDetail = components['schemas']['GiftVoucherDetail'];
export type GiftVoucherStatus = components['schemas']['GiftVoucherStatus'];
export type GiftVoucherSaleRequest = components['schemas']['GiftVoucherSaleRequest'];
export type GiftVoucherListSummary = components['schemas']['GiftVoucherListSummary'];
export type GiftVoucherFilter = GiftVoucherStatus | 'All';

/** Liste ve dört blok (çağıranın şube kapsamı; bloklar süzgeçten bağımsız). `q` kod parçası. */
export function giftVouchersQuery(api: Api, status: GiftVoucherFilter, q: string) {
  return infiniteQueryOptions({
    queryKey: queryKeys.giftVouchers(status, q),
    queryFn: ({ pageParam }) =>
      unwrap(
        api.GET('/api/v1/manage/gift-vouchers', {
          params: {
            query: {
              status,
              ...(q ? { q } : {}),
              ...(pageParam ? { cursor: pageParam } : {}),
            },
          },
        }),
      ),
    initialPageParam: null as string | null,
    getNextPageParam: (last) => last.nextCursor,
  });
}

/** Yan panel: kullanımlar ve sürüm (iptal If-Match). */
export function giftVoucherQuery(api: Api, giftVoucherId: string) {
  return queryOptions({
    queryKey: queryKeys.giftVoucher(giftVoucherId),
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/manage/gift-vouchers/{giftVoucherId}', {
          params: { path: { giftVoucherId } },
        }),
      ),
  });
}

/**
 * Kasada kodla arama (manageLookupGiftVoucher): marka geneli, şube kapsamından bağımsız. Bilinmeyen kod 404; tekrar
 * denenmez.
 */
export function giftVoucherLookupQuery(api: Api, code: string) {
  return queryOptions({
    queryKey: queryKeys.giftVoucherLookup(code),
    queryFn: () =>
      unwrap(api.GET('/api/v1/manage/gift-vouchers/lookup', { params: { query: { code } } })),
    retry: false,
    staleTime: 0,
  });
}

function useGiftVoucherInvalidation() {
  const queryClient = useQueryClient();
  return () =>
    Promise.all([
      queryClient.invalidateQueries({ queryKey: ['gift-vouchers'] }),
      queryClient.invalidateQueries({ queryKey: ['cash'] }),
      queryClient.invalidateQueries({ queryKey: ['customers'] }),
    ]);
}

/** "{tutar} al ve çeki oluştur" (manageSellGiftVoucher): para kaydettiği için pencere başına bir Idempotency-Key. */
export function useSellGiftVoucher() {
  const api = useApi();
  const invalidate = useGiftVoucherInvalidation();
  return useMutation({
    mutationFn: ({ key, body }: { key: string; body: GiftVoucherSaleRequest }) =>
      unwrap(
        api.POST('/api/v1/manage/gift-vouchers', {
          params: { header: { 'Idempotency-Key': key } },
          body,
        }),
      ),
    onSuccess: invalidate,
  });
}

/** "Çeki iptal et" (If-Match): yalnız hiç kullanılmamış Active çek; satış tahsilatı iade işaretlenir. */
export function useCancelGiftVoucher() {
  const api = useApi();
  const invalidate = useGiftVoucherInvalidation();
  return useMutation({
    mutationFn: ({ voucher, reason }: { voucher: GiftVoucherDetail; reason: string }) =>
      unwrap(
        api.POST('/api/v1/manage/gift-vouchers/{giftVoucherId}/cancel', {
          params: { path: { giftVoucherId: voucher.id }, header: ifMatch(voucher.version) },
          body: { reason },
        }),
      ),
    onSuccess: invalidate,
  });
}
