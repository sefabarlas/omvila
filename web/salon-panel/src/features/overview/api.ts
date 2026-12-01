import { ifMatch, unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';
import { invalidateCalendar } from '@/features/calendar/api';

export type OnboardingStepKey =
  components['schemas']['OnboardingChecklist']['steps'][number]['key'];

/** Kurulum adımları (manageGetOnboarding). Okumak markayı tamamlanınca Active yapabilir (T-27). */
export function onboardingQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.onboarding(),
    queryFn: () => unwrap(api.GET('/api/v1/manage/onboarding')),
  });
}

export type ManageOverview = components['schemas']['ManageOverview'];
export type OverviewNoShow = components['schemas']['OverviewNoShow'];

/**
 * Gelmedi satırındaki "Geldiyse geri al" (manageUndoNoShow): If-Match satırdaki version; yalnız aynı yerel gün. Başarıda
 * takvim ve Genel bakış tazelenir (satır listeden çıkar).
 */
export function useUndoNoShowById() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ appointmentId, version }: Pick<OverviewNoShow, 'appointmentId' | 'version'>) =>
      unwrap(
        api.POST('/api/v1/manage/appointments/{appointmentId}/undo-no-show', {
          params: { path: { appointmentId }, header: ifMatch(version) },
        }),
      ),
    onSuccess: (saved) => {
      queryClient.setQueryData(queryKeys.appointment(saved.id), saved);
    },
    onSettled: () =>
      Promise.all([
        invalidateCalendar(queryClient),
        queryClient.invalidateQueries({ queryKey: ['overview'] }),
      ]),
  });
}

/**
 * Genel bakış bento ve "Bu hafta doluluk" (manageGetOverview; report.view). Gün ve hafta şubenin saat dilimindedir;
 * kalan süreler generatedUtc'ye göre sayılır.
 */
export function overviewQuery(api: Api, branchId: string) {
  return queryOptions({
    queryKey: queryKeys.overview(branchId),
    queryFn: () => unwrap(api.GET('/api/v1/manage/overview', { params: { query: { branchId } } })),
  });
}
