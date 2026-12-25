import { ApiProblem } from '@omvila/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import type { QueryClient } from '@tanstack/react-query';
import { useRouter } from '@tanstack/react-router';
import { useEffect, useState } from 'react';
import type { ManageSession } from './api';
import { queryKeys } from './query-keys';
import { useSession } from './session';

const isSuspended = (error: unknown) =>
  error instanceof ApiProblem && error.code === 'brand_suspended';

/**
 * Panel açıkken marka askıya alınırsa (dilim-13): ilk 403 `brand_suspended` yanıtında oturum özeti yeniden okunur ve
 * sayfa yenilenir; oturumda askı bilgisi geldiğinden HesapAskida açılır. Bileşen ağacının dışında durur: sayfanın
 * hatası ağacı düşürse de çalışır.
 */
export function watchBrandSuspension(
  queryClient: QueryClient,
  router: { invalidate: () => Promise<void> },
): void {
  let rechecking = false;
  const recheck = async () => {
    const session = queryClient.getQueryData<ManageSession>(queryKeys.session());
    if (rechecking || !session || session.suspension) {
      return;
    }

    rechecking = true;
    try {
      await queryClient.refetchQueries({ queryKey: queryKeys.session(), exact: true });
      await router.invalidate();
    } finally {
      rechecking = false;
    }
  };
  const onAction = (action: { type: string; error?: unknown }) => {
    // `failed`: yeniden denemeler bitmeden, ilk yanıtta.
    if ((action.type === 'failed' || action.type === 'error') && isSuspended(action.error)) {
      void recheck();
    }
  };
  queryClient.getQueryCache().subscribe((event) => {
    if (event.type === 'updated') onAction(event.action);
  });
  queryClient.getMutationCache().subscribe((event) => {
    if (event.type === 'updated') onAction(event.action);
  });
}

/**
 * Marka askıda mı. Yeniden açılınca askıdayken hata almış sorgular silinir ve sayfa verileri yüklenir; panel ancak
 * ondan sonra çizilir (yeni giriş istenmez).
 */
export function useBrandSuspended(): boolean {
  const queryClient = useQueryClient();
  const router = useRouter();
  const suspended = Boolean(useSession().session.suspension);
  const [closed, setClosed] = useState(suspended);
  if (suspended && !closed) {
    setClosed(true);
  }

  useEffect(() => {
    if (closed && !suspended) {
      queryClient.removeQueries({ predicate: (query) => isSuspended(query.state.error) });
      void router.invalidate().finally(() => {
        setClosed(false);
      });
    }
  }, [closed, queryClient, router, suspended]);

  return suspended || closed;
}
