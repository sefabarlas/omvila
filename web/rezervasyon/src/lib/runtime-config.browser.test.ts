import { afterEach, describe, expect, it, vi } from 'vitest';
import { apiBaseUrl, fallbackPrivacyNoticeVersion } from './runtime-config';

describe('runtime config in the browser', () => {
  afterEach(() => {
    delete window.__OMVILA_CONFIG__;
    vi.unstubAllEnvs();
  });

  it('reads what the root layout wrote, not the process environment', () => {
    vi.stubEnv('API_URL', 'https://wrong.example');
    window.__OMVILA_CONFIG__ = {
      apiUrl: 'https://api.omvila.com.tr',
      privacyNoticeVersion: 'musteri-v2',
    };
    expect(apiBaseUrl()).toBe('https://api.omvila.com.tr');
    expect(fallbackPrivacyNoticeVersion()).toBe('musteri-v2');
  });

  it('falls back to local development without a config', () => {
    expect(apiBaseUrl()).toBe('http://localhost:4010');
    expect(fallbackPrivacyNoticeVersion()).toBe('musteri-v1');
  });
});
