import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

// Kural: "Haber al" onayı gösterilen metnin sürümüyle gider (publicCreateLaunchNotification consentVersion; KVKK onay ispatı).
const post = vi.hoisted(() => vi.fn());
const createPublicClient = vi.hoisted(() => vi.fn(() => ({ POST: post })));
vi.mock('@omvila/api-client-ts', () => ({
  createPublicClient,
  unwrap: async (p: Promise<unknown>) => p,
}));

const fetchMock = vi.fn<typeof fetch>();

function config(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status });
}

describe('createLaunchNotification', () => {
  beforeEach(() => {
    vi.resetModules();
    vi.stubGlobal('fetch', fetchMock);
    post.mockResolvedValue({});
  });

  afterEach(() => {
    vi.unstubAllGlobals();
    vi.unstubAllEnvs();
    fetchMock.mockReset();
  });

  it('consentVersion = KVKK metninin sürümü', async () => {
    fetchMock.mockResolvedValue(config({}));
    const { createLaunchNotification } = await import('./api');
    await createLaunchNotification('defne@ornek.com', true);
    expect(post).toHaveBeenCalledWith('/api/v1/public/launch-notifications', {
      body: { email: 'defne@ornek.com', consent: true, consentVersion: '2026-12-19' },
    });
  });

  // Aynı imaj kuralı (ADR-0013): API kökü derlemede gömülmez, kapsayıcının /config.json'ından okunur.
  it('API kökünü çalışma zamanı ayarından okur ve sayfa boyunca saklar', async () => {
    vi.stubEnv('NEXT_PUBLIC_API_URL', 'http://localhost:4010');
    fetchMock.mockResolvedValue(config({ apiUrl: 'https://api.omvila.com.tr' }));
    const { createLaunchNotification } = await import('./api');
    await createLaunchNotification('defne@ornek.com', true);
    await createLaunchNotification('defne@ornek.com', true);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(fetchMock).toHaveBeenCalledWith('/config.json', { cache: 'no-cache' });
    expect(createPublicClient).toHaveBeenLastCalledWith({ baseUrl: 'https://api.omvila.com.tr' });
  });

  it('ayar boşsa yerel geliştirme kökü', async () => {
    vi.stubEnv('NEXT_PUBLIC_API_URL', 'http://localhost:4011/');
    fetchMock.mockResolvedValue(config({}));
    const { apiBaseUrl } = await import('./api');
    await expect(apiBaseUrl()).resolves.toBe('http://localhost:4011');
  });

  it('ayar okunamazsa göndermez ve sonraki denemede yeniden okur', async () => {
    fetchMock.mockResolvedValueOnce(config({}, 502));
    fetchMock.mockResolvedValueOnce(config({ apiUrl: 'https://api.omvila.com.tr' }));
    const { createLaunchNotification } = await import('./api');
    await expect(createLaunchNotification('defne@ornek.com', true)).rejects.toThrow(
      '/config.json 502',
    );
    expect(post).not.toHaveBeenCalled();
    await createLaunchNotification('defne@ornek.com', true);
    expect(post).toHaveBeenCalledTimes(1);
  });
});
