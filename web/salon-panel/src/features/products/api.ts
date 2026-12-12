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

// Ürünler ve stok (Dilim 11, C3): liste, ayrıntı, ekle, düzenle, stok hareketi, sayım. Yalnız üretilmiş istemciyle.
export type ProductSummary = components['schemas']['ProductSummary'];
export type ProductDetail = components['schemas']['ProductDetail'];
export type ProductListSummary = components['schemas']['ProductListSummary'];
export type ProductListFilter = components['schemas']['ProductListFilter'];
export type ProductCreateRequest = components['schemas']['ProductCreateRequest'];
export type ProductUpdateRequest = components['schemas']['ProductUpdateRequest'];
export type StockMovementRequest = components['schemas']['StockMovementRequest'];
export type StockMovementKind = StockMovementRequest['kind'];
export type ProductStockMovement = components['schemas']['ProductStockMovementView'];
export type StockCountRequest = components['schemas']['StockCountRequest'];
export type ProductSaleRequest = components['schemas']['ProductSaleRequest'];
export type ProductSaleDetail = components['schemas']['ProductSaleDetail'];
export type ProductReturnRequest = components['schemas']['ProductReturnRequest'];

/** Liste ve dört blok (şubenin stoğu; bloklar süzgeçten bağımsız). `q` ad veya barkod parçası. */
export function productsQuery(api: Api, branchId: string, filter: ProductListFilter, q: string) {
  return infiniteQueryOptions({
    queryKey: queryKeys.products(branchId, filter, q),
    queryFn: ({ pageParam }) =>
      unwrap(
        api.GET('/api/v1/manage/products', {
          params: {
            query: {
              branchId,
              filter,
              ...(q ? { q } : {}),
              ...(pageParam ? { cursor: pageParam } : {}),
            },
          },
        }),
      ),
    initialPageParam: null as string | null,
    getNextPageParam: (last) => last.nextCursor,
    enabled: branchId !== '',
  });
}

/** Satış penceresinde ürün arama (aktif ürünler, ilk sayfa). */
export function productSearchQuery(api: Api, branchId: string, q: string) {
  return queryOptions({
    queryKey: [...queryKeys.products(branchId, 'All', q), 'search'] as const,
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/manage/products', {
          params: { query: { branchId, filter: 'All', q } },
        }),
      ),
  });
}

/** Yan panel: şube stoğu, son hareketler ve sürüm (düzenleme If-Match). */
export function productQuery(api: Api, productId: string, branchId: string) {
  return queryOptions({
    queryKey: queryKeys.product(productId, branchId),
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/manage/products/{productId}', {
          params: { path: { productId }, query: { branchId } },
        }),
      ),
  });
}

function useProductInvalidation() {
  const queryClient = useQueryClient();
  return () => queryClient.invalidateQueries({ queryKey: ['products'] });
}

/** "Ürünü ekle" (manageCreateProduct): pencere başına bir Idempotency-Key. */
export function useCreateProduct() {
  const api = useApi();
  const invalidate = useProductInvalidation();
  return useMutation({
    mutationFn: ({ key, body }: { key: string; body: ProductCreateRequest }) =>
      unwrap(
        api.POST('/api/v1/manage/products', {
          params: { header: { 'Idempotency-Key': key } },
          body,
        }),
      ),
    onSuccess: invalidate,
  });
}

/** Düzenle, arşivle, arşivden çıkar (manageUpdateProduct, If-Match). */
export function useUpdateProduct() {
  const api = useApi();
  const invalidate = useProductInvalidation();
  return useMutation({
    mutationFn: ({
      product,
      branchId,
      body,
    }: {
      product: ProductDetail;
      branchId: string;
      body: ProductUpdateRequest;
    }) =>
      unwrap(
        api.PATCH('/api/v1/manage/products/{productId}', {
          params: {
            path: { productId: product.id },
            query: { branchId },
            header: ifMatch(product.version),
          },
          body,
        }),
      ),
    onSuccess: invalidate,
  });
}

/** "Girişi kaydet" / "Çıkışı kaydet" (manageRecordStockMovement). */
export function useRecordStockMovement() {
  const api = useApi();
  const invalidate = useProductInvalidation();
  return useMutation({
    mutationFn: ({
      key,
      productId,
      body,
    }: {
      key: string;
      productId: string;
      body: StockMovementRequest;
    }) =>
      unwrap(
        api.POST('/api/v1/manage/products/{productId}/stock-movements', {
          params: { path: { productId }, header: { 'Idempotency-Key': key } },
          body,
        }),
      ),
    onSuccess: invalidate,
  });
}

/** "Sayımı kaydet" (manageRecordStockCount): yalnız sayılan satırlar gönderilir. */
export function useRecordStockCount() {
  const api = useApi();
  const invalidate = useProductInvalidation();
  return useMutation({
    mutationFn: ({ key, body }: { key: string; body: StockCountRequest }) =>
      unwrap(
        api.POST('/api/v1/manage/stock-counts', {
          params: { header: { 'Idempotency-Key': key } },
          body,
        }),
      ),
    onSuccess: invalidate,
  });
}

/** Satış bütün kasa ve ürün sorgularını etkiler (stok, bu ay satılan, Kasa satırı). */
function useSaleInvalidation() {
  const queryClient = useQueryClient();
  return () =>
    Promise.all([
      queryClient.invalidateQueries({ queryKey: ['products'] }),
      queryClient.invalidateQueries({ queryKey: ['cash'] }),
      queryClient.invalidateQueries({ queryKey: ['product-sales'] }),
    ]);
}

/** "Ürün sat" (manageSellProducts): pencere başına bir Idempotency-Key. */
export function useSellProducts() {
  const api = useApi();
  const invalidate = useSaleInvalidation();
  return useMutation({
    mutationFn: ({ key, body }: { key: string; body: ProductSaleRequest }) =>
      unwrap(
        api.POST('/api/v1/manage/product-sales', {
          params: { header: { 'Idempotency-Key': key } },
          body,
        }),
      ),
    onSuccess: invalidate,
  });
}

/** Ürün iadesi penceresi (UrunIade): satırlar, iade edilen adetler, tahsilatlar ve sürüm. */
export function productSaleQuery(api: Api, productSaleId: string) {
  return queryOptions({
    queryKey: queryKeys.productSale(productSaleId),
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/manage/product-sales/{productSaleId}', {
          params: { path: { productSaleId } },
        }),
      ),
  });
}

/** "İadeyi kaydet" (manageReturnProducts, If-Match). */
export function useReturnProducts() {
  const api = useApi();
  const invalidate = useSaleInvalidation();
  return useMutation({
    mutationFn: ({ sale, body }: { sale: ProductSaleDetail; body: ProductReturnRequest }) =>
      unwrap(
        api.POST('/api/v1/manage/product-sales/{productSaleId}/returns', {
          params: { path: { productSaleId: sale.id }, header: ifMatch(sale.version) },
          body,
        }),
      ),
    onSuccess: invalidate,
  });
}
