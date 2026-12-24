import { ifMatch, unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';

type Schemas = components['schemas'];
export type PlanCatalog = Schemas['AdminPlanCatalog'];
export type Plan = Schemas['AdminPlan'];
export type PlanUpdate = Schemas['AdminPlanUpdate'];
export type PackageCatalog = Schemas['AdminCreditPackageCatalog'];
export type CreditPackage = Schemas['AdminCreditPackage'];
export type TrialCampaign = Schemas['AdminTrialCampaign'];
export type TrialCampaignList = Schemas['AdminTrialCampaignList'];
export type TrialCampaignInput = Schemas['AdminTrialCampaignInput'];

/** Kontör paketleri (adminListCreditPackages). */
export function creditPackagesQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.creditPackages(),
    queryFn: () => unwrap(api.GET('/api/v1/admin/credit-packages')),
  });
}

/** "Planı düzenle" (adminUpdatePlans; If-Match). Yanıt güncel katalogdur. */
export function useUpdatePlans() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, plans }: { version: string; plans: PlanUpdate[] }) =>
      unwrap(
        api.PUT('/api/v1/admin/plans', { params: { header: ifMatch(version) }, body: { plans } }),
      ),
    onSuccess: (catalog) => {
      queryClient.setQueryData(queryKeys.plans(), catalog);
    },
  });
}

/** "Paketleri düzenle" (adminUpdateCreditPackages; If-Match). */
export function useUpdatePackages() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ version, packages }: { version: string; packages: CreditPackage[] }) =>
      unwrap(
        api.PUT('/api/v1/admin/credit-packages', {
          params: { header: ifMatch(version) },
          body: { packages },
        }),
      ),
    onSuccess: (catalog) => {
      queryClient.setQueryData(queryKeys.creditPackages(), catalog);
    },
  });
}

/** Deneme kampanyaları ve standart deneme (adminListTrialCampaigns; T-188). */
export function trialCampaignsQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.trialCampaigns(),
    queryFn: () => unwrap(api.GET('/api/v1/admin/trial-campaigns')),
  });
}

/** Kampanya ekle (Idempotency-Key istemcide) veya planlananı düzenle (If-Match). */
export function useSaveTrialCampaign() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({
      campaign,
      body,
    }: {
      campaign: TrialCampaign | null;
      body: TrialCampaignInput;
    }) =>
      campaign
        ? unwrap(
            api.PUT('/api/v1/admin/trial-campaigns/{campaignId}', {
              params: { path: { campaignId: campaign.id }, header: ifMatch(campaign.version) },
              body,
            }),
          )
        : unwrap(api.POST('/api/v1/admin/trial-campaigns', { body })),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: queryKeys.trialCampaigns() }),
  });
}

/** "Kampanyayı bitir" (adminEndTrialCampaign; If-Match). */
export function useEndTrialCampaign() {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (campaign: TrialCampaign) =>
      unwrap(
        api.POST('/api/v1/admin/trial-campaigns/{campaignId}/end', {
          params: { path: { campaignId: campaign.id }, header: ifMatch(campaign.version) },
        }),
      ),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: queryKeys.trialCampaigns() }),
  });
}
