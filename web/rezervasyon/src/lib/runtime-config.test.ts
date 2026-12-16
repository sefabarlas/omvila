// @vitest-environment node
import { afterEach, describe, expect, it, vi } from 'vitest';
import { apiBaseUrl, browserConfig, fallbackPrivacyNoticeVersion, siteUrl } from './runtime-config';

// Sunucu yolu: node ortamı (window yok).
describe('runtime config on the server', () => {
  afterEach(() => {
    vi.unstubAllEnvs();
  });

  it('reads the addresses from the container environment at run time', () => {
    vi.stubEnv('API_URL', 'https://api.omvila.com.tr/');
    vi.stubEnv('SITE_URL', 'https://r.omvila.com.tr');
    expect(apiBaseUrl()).toBe('https://api.omvila.com.tr');
    expect(siteUrl()).toBe('https://r.omvila.com.tr');
  });

  it('falls back to local development addresses', () => {
    vi.stubEnv('API_URL', '');
    vi.stubEnv('SITE_URL', '');
    expect(apiBaseUrl()).toBe('http://localhost:4010');
    expect(siteUrl()).toBe('http://localhost:3000');
  });

  it('uses the configured privacy notice version only when set', () => {
    vi.stubEnv('PRIVACY_NOTICE_VERSION', '');
    expect(fallbackPrivacyNoticeVersion()).toBe('musteri-v1');
    vi.stubEnv('PRIVACY_NOTICE_VERSION', 'musteri-v2');
    expect(fallbackPrivacyNoticeVersion()).toBe('musteri-v2');
  });

  it('hands the browser the API root and the privacy notice version', () => {
    vi.stubEnv('API_URL', 'https://api.test.omvila.com.tr');
    vi.stubEnv('PRIVACY_NOTICE_VERSION', 'musteri-v2');
    expect(browserConfig()).toEqual({
      apiUrl: 'https://api.test.omvila.com.tr',
      privacyNoticeVersion: 'musteri-v2',
    });
  });
});
