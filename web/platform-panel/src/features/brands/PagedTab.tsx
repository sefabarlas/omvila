import { Button, Skeleton } from '@omvila/ui-web/panel';
import type { ReactNode } from 'react';
import { QueryState } from '@/shared/QueryState';

interface Paged<T> {
  data: { pages: { items: T[] }[] } | undefined;
  error: unknown;
  isPending: boolean;
  hasNextPage: boolean;
  isFetchingNextPage: boolean;
  fetchNextPage: () => Promise<unknown>;
  refetch: () => Promise<unknown>;
}

/** İmleçli sekme: yükleniyor, hata, boş ve "Daha fazla göster". */
export function PagedTab<T>({
  query,
  children,
}: {
  query: Paged<T>;
  children: (rows: T[], footer: ReactNode) => ReactNode;
}) {
  const rows = query.data?.pages.flatMap((page) => page.items);
  return (
    <QueryState
      query={{ ...query, data: rows }}
      loading={<Skeleton variant="block" height="calc(var(--bosluk-12) * 3)" />}
    >
      {(items) =>
        children(
          items,
          query.hasNextPage ? (
            <Button
              size="sm"
              loading={query.isFetchingNextPage}
              loadingLabel="Yükleniyor…"
              onClick={() => void query.fetchNextPage()}
            >
              Daha fazla göster
            </Button>
          ) : null,
        )
      }
    </QueryState>
  );
}
