import type { components } from '@omvila/api-client-ts';
import type { ManageSession } from '@/app/api';

// Sahte sadakat kartı uçları (manageGetLoyaltyProgram, manageUpdateLoyaltyProgram, manageGetCustomerLoyaltyCard,
// manageAdjustCustomerLoyaltyCard). Veriler salon-paneli/AyarlarSadakat ve MusteriKarti'den: hedef 10, 7 damga, 1 Keratin hakkı.
type LoyaltyProgram = components['schemas']['LoyaltyProgram'];
type LoyaltyProgramUpdate = components['schemas']['LoyaltyProgramUpdate'];
type CustomerLoyaltyCard = components['schemas']['CustomerLoyaltyCard'];
type Adjustment = components['schemas']['LoyaltyAdjustmentRequest'];

export interface LoyaltyFakeOptions {
  /** Kural hiç kaydedilmedi (configured = false, W/"0"). */
  unconfigured?: boolean;
  /** Kartta kullanılabilir hak yok. */
  noRewards?: boolean;
  /** Hakkın hizmeti (varsayılan Keratin); takvimdeki randevularla eşleşmesi için Saç kesimi verilir. */
  rewardService?: { id: string; name: string };
}

export const loyaltyRewardId = '0193a8f0-0000-7000-8000-00000000c601';
const keratin = '0193a8f0-0000-7000-8000-0000000000f2';
const serviceNames: Record<string, string> = {
  '0193a8f0-0000-7000-8000-0000000000f1': 'Saç kesimi',
  [keratin]: 'Keratin',
};

const configured = (): LoyaltyProgram => ({
  configured: true,
  isEnabled: true,
  stampTarget: 10,
  stampTargetMin: 2,
  stampTargetMax: 50,
  rewardService: { id: keratin, name: 'Keratin' },
  eligibleScope: 'AllServices',
  eligibleServiceIds: [],
  rewardValidityDays: null,
  version: 'W/"7001"',
});

const unconfigured = (): LoyaltyProgram => ({
  configured: false,
  isEnabled: false,
  stampTarget: 10,
  stampTargetMin: 2,
  stampTargetMax: 50,
  rewardService: null,
  eligibleScope: 'AllServices',
  eligibleServiceIds: [],
  rewardValidityDays: null,
  version: 'W/"0"',
});

export function createLoyaltyFake(session: ManageSession, options: LoyaltyFakeOptions = {}) {
  let program = options.unconfigured ? unconfigured() : configured();
  let stamps = 7;
  let rewards = options.noRewards ? 0 : 1;
  const rewardService = options.rewardService ?? { id: keratin, name: 'Keratin' };
  const can = (permission: string) => session.permissions.includes(permission);
  const json = (status: number, body: unknown) =>
    new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });
  const card = (): CustomerLoyaltyCard =>
    program.isEnabled && program.rewardService
      ? {
          program: {
            stampTarget: program.stampTarget,
            rewardServiceName: program.rewardService.name,
          },
          stampCount: stamps,
          remainingToReward: program.stampTarget - stamps,
          rewards: Array.from({ length: rewards }, (_, i) => ({
            id:
              i === 0
                ? loyaltyRewardId
                : `0193a8f0-0000-7000-8000-00000000c6${String(i + 1).padStart(2, '0')}`,
            serviceId: rewardService.id,
            serviceName: rewardService.name,
            earnedUtc: '2026-11-21T11:30:00Z',
            expiresOn: null,
          })),
        }
      : { program: null, stampCount: stamps, remainingToReward: null, rewards: [] };

  return async (request: Request): Promise<Response | undefined> => {
    const path = new URL(request.url).pathname;
    if (path === '/api/v1/manage/brand/loyalty-program') {
      if (!can('settings.manage')) {
        return json(403, { code: 'forbidden' });
      }

      if (request.method === 'GET') {
        return json(200, program);
      }

      if (request.headers.get('If-Match') !== program.version) {
        return json(412, { code: 'concurrency_conflict' });
      }

      const body = (await request.clone().json()) as LoyaltyProgramUpdate;
      program = {
        ...program,
        configured: true,
        isEnabled: body.isEnabled,
        stampTarget: body.stampTarget,
        rewardService: body.rewardServiceId
          ? { id: body.rewardServiceId, name: serviceNames[body.rewardServiceId] ?? 'Hizmet' }
          : null,
        eligibleScope: body.eligibleScope,
        eligibleServiceIds: body.eligibleServiceIds,
        rewardValidityDays: body.rewardValidityDays,
        version: 'W/"7002"',
      };
      while (stamps >= program.stampTarget) {
        stamps -= program.stampTarget;
        rewards += 1;
      }

      return json(200, program);
    }

    const match = /^\/api\/v1\/manage\/customers\/[^/]+\/loyalty-card(\/adjustments)?$/.exec(path);
    if (!match) {
      return undefined;
    }

    if (match[1] === undefined) {
      return json(200, card());
    }

    if (!can('loyalty.adjust')) {
      return json(403, { code: 'forbidden' });
    }

    const body = (await request.clone().json()) as Adjustment;
    if (body.direction === 'Remove' && body.count > stamps) {
      return json(400, { code: 'validation_failed', errors: { count: ['out_of_range'] } });
    }

    stamps += body.direction === 'Add' ? body.count : -body.count;
    while (stamps >= program.stampTarget) {
      stamps -= program.stampTarget;
      rewards += 1;
    }

    return json(200, card());
  };
}
