import { describe, expect, it, vi } from 'vitest';

// Kural: "Haber al" onayı gösterilen metnin sürümüyle gider (publicCreateLaunchNotification consentVersion; KVKK onay ispatı).
const post = vi.hoisted(() => vi.fn());
vi.mock('@omvila/api-client-ts', () => ({
  createPublicClient: () => ({ POST: post }),
  unwrap: async (p: Promise<unknown>) => p,
}));

describe('createLaunchNotification', () => {
  it('consentVersion = KVKK metninin sürümü', async () => {
    post.mockResolvedValue({});
    const { createLaunchNotification } = await import('./api');
    await createLaunchNotification('defne@ornek.com', true);
    expect(post).toHaveBeenCalledWith('/api/v1/public/launch-notifications', {
      body: { email: 'defne@ornek.com', consent: true, consentVersion: '2026-12-03' },
    });
  });
});
