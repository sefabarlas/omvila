import { ifMatch, unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { keepPreviousData, queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';

type Schemas = components['schemas'];
export type AppVersionPolicy = Schemas['AdminAppVersionPolicy'];
export type AppVersionPolicyList = Schemas['AdminAppVersionPolicyList'];
export type AppVersionPolicyUpdate = Schemas['AdminAppVersionPolicyUpdate'];

/** Sürüm kuralları (adminListAppVersionPolicies): dört satır, uygulama × platform. */
export function appVersionPoliciesQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.appVersions(),
    queryFn: () => unwrap(api.GET('/api/v1/admin/app-version-policies')),
  });
}

/** En düşük sürümü yükseltmenin etkisi (adminGetAppVersionImpact); yalnız geçerli ve yükselen sürümde çağrılır. */
export function appVersionImpactQuery(
  api: Api,
  policy: Pick<AppVersionPolicy, 'app' | 'platform'>,
  minimumVersion: string,
  enabled: boolean,
) {
  return queryOptions({
    queryKey: queryKeys.appVersionImpact(policy.app, policy.platform, minimumVersion),
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/admin/app-version-policies/{app}/{platform}/impact', {
          params: {
            path: { app: policy.app, platform: policy.platform },
            query: { minimumVersion },
          },
        }),
      ),
    enabled,
    placeholderData: keepPreviousData,
  });
}

/** "Sürüm kuralını düzenle" (adminUpdateAppVersionPolicy; If-Match). Cihaz sayıları değişebildiğinden liste yenilenir. */
export function useUpdateAppVersionPolicy() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ policy, body }: { policy: AppVersionPolicy; body: AppVersionPolicyUpdate }) =>
      unwrap(
        api.PUT('/api/v1/admin/app-version-policies/{app}/{platform}', {
          params: {
            path: { app: policy.app, platform: policy.platform },
            header: ifMatch(policy.version),
          },
          body,
        }),
      ),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: queryKeys.appVersions() }),
  });
}
