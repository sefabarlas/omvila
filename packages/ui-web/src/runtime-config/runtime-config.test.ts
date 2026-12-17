import { afterEach, describe, expect, it } from 'vitest';
import { browserRuntimeConfig, firstUrl, runtimeConfigScript } from './index';

describe('runtime config', () => {
  afterEach(() => {
    delete window.__OMVILA_CONFIG__;
  });

  it('reads the config the page loaded before the app', () => {
    window.__OMVILA_CONFIG__ = { apiUrl: 'https://api.omvila.com.tr' };
    expect(browserRuntimeConfig()).toEqual({ apiUrl: 'https://api.omvila.com.tr' });
  });

  it('is empty when no config was loaded', () => {
    expect(browserRuntimeConfig()).toEqual({});
  });

  it('prefers the first non-empty candidate and trims the trailing slash', () => {
    expect(
      firstUrl('http://localhost:4010', undefined, ' ', 'https://api.test.omvila.com.tr/'),
    ).toBe('https://api.test.omvila.com.tr');
    expect(firstUrl('http://localhost:4010', 'https://a.example', 'https://b.example')).toBe(
      'https://a.example',
    );
    expect(firstUrl('http://localhost:4010/')).toBe('http://localhost:4010');
  });

  it('writes a script that sets the config and cannot close its own tag', () => {
    const script = runtimeConfigScript({
      apiUrl: 'https://api.omvila.com.tr',
      privacyNoticeVersion: "</script><script>alert('&')",
    });
    expect(script).not.toMatch(/[<>&']/);
    const prefix = 'window.__OMVILA_CONFIG__=';
    expect(script.startsWith(prefix)).toBe(true);
    expect(JSON.parse(script.slice(prefix.length))).toEqual({
      apiUrl: 'https://api.omvila.com.tr',
      privacyNoticeVersion: "</script><script>alert('&')",
    });
  });

  it('leaves out empty values', () => {
    expect(
      runtimeConfigScript({ apiUrl: 'https://api.omvila.com.tr', privacyNoticeVersion: '' }),
    ).toBe('window.__OMVILA_CONFIG__={"apiUrl":"https://api.omvila.com.tr"}');
  });
});
