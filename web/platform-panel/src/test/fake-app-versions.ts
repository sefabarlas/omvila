import type { components } from '@omvila/api-client-ts';

// Sahte sürüm kuralı uçları (T-183; platform-paneli/PSurumler, PSurumDuzenle). Veriler tasarımdaki satırlarla aynı.
type Schemas = components['schemas'];

export interface AppVersionFakeOptions {
  /** PUT 412 döner. */
  conflict?: boolean;
}

export const appVersionPoliciesFixture: Schemas['AdminAppVersionPolicyList'] = {
  deviceWindowDays: 30,
  items: [
    {
      app: 'Customer',
      platform: 'iOS',
      minimumVersion: '1.0.0',
      recommendedVersion: '1.0.0',
      devicesBelowRecommended: 0,
      updatedAtUtc: '2026-12-18T11:20:00Z',
      updatedByName: 'Ayşe Demir',
      version: 'W/"11"',
    },
    {
      app: 'Customer',
      platform: 'Android',
      minimumVersion: '1.0.0',
      recommendedVersion: '1.0.0',
      devicesBelowRecommended: 0,
      updatedAtUtc: '2026-12-18T11:20:00Z',
      updatedByName: 'Ayşe Demir',
      version: 'W/"12"',
    },
    {
      app: 'Business',
      platform: 'iOS',
      minimumVersion: '1.0.0',
      recommendedVersion: '1.1.0',
      devicesBelowRecommended: 37,
      updatedAtUtc: '2026-12-19T07:05:00Z',
      updatedByName: 'Ayşe Demir',
      version: 'W/"13"',
    },
    {
      app: 'Business',
      platform: 'Android',
      minimumVersion: '1.0.0',
      recommendedVersion: '1.1.0',
      devicesBelowRecommended: 22,
      version: 'W/"0"',
    },
  ],
};

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

const policyPath =
  /^\/api\/v1\/admin\/app-version-policies\/(Customer|Business)\/(iOS|Android)(\/impact)?$/;

export async function appVersionRoute(
  key: string,
  url: URL,
  request: Request,
  options: AppVersionFakeOptions,
): Promise<Response | undefined> {
  if (key === 'GET /api/v1/admin/app-version-policies') {
    return json(200, appVersionPoliciesFixture);
  }

  const match = policyPath.exec(url.pathname);
  if (!match) return undefined;
  const current = appVersionPoliciesFixture.items.find(
    (p) => p.app === match[1] && p.platform === match[2],
  );
  if (!current) return undefined;
  if (request.method === 'GET' && match[3]) {
    const minimumVersion = url.searchParams.get('minimumVersion') ?? '';
    return json(200, {
      minimumVersion,
      devicesBelow: minimumVersion === current.minimumVersion ? 0 : 37,
      deviceWindowDays: 30,
    });
  }

  if (request.method === 'PUT' && !match[3]) {
    if (options.conflict) {
      return json(412, { title: 'x', status: 412, code: 'concurrency_conflict', meta: {} });
    }

    const body = (await request.clone().json()) as Schemas['AdminAppVersionPolicyUpdate'];
    return json(200, {
      ...current,
      minimumVersion: body.minimumVersion,
      recommendedVersion: body.recommendedVersion,
      version: 'W/"99"',
    });
  }

  return undefined;
}
