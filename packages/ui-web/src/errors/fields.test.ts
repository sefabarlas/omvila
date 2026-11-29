import { ApiProblem } from '@omvila/api-client-ts';
import { describe, expect, it } from 'vitest';
import {
  fieldErrorMessage,
  fieldErrorMessages,
  serverFieldErrors,
  validationErrors,
} from './index';

// Kural: docs/sozlesme/api-kurallari.md § Hata — 400 validation_failed + errors (alan yolu → kod listesi). Form, sunucunun
// alan hatasını ilgili alanın altında gösterir; eşlenemeyen alan genel bildirime kalır.
const problem = (errors: Record<string, string[]>, code = 'validation_failed') =>
  new ApiProblem(400, { type: 'about:blank', title: code, status: 400, code, errors });

describe('validationErrors', () => {
  it('yalnız validation_failed alan hatalarını döner', () => {
    expect(validationErrors(problem({ name: ['already_exists'] }))).toEqual({
      name: ['already_exists'],
    });
    expect(validationErrors(problem({ name: ['x'] }, 'conflict'))).toEqual({});
    expect(validationErrors(new Error('ağ'))).toEqual({});
  });
});

describe('fieldErrorMessage', () => {
  it('bilinen kod için alan mesajı, bilinmeyen kod için genel', () => {
    expect(fieldErrorMessage('required')).toBe(fieldErrorMessages.required);
    expect(fieldErrorMessage('yeni_kod')).toBe(fieldErrorMessages.invalid_format);
    expect(fieldErrorMessage(undefined)).toBe(fieldErrorMessages.invalid_format);
  });

  it.each(Object.entries(fieldErrorMessages))('%s: ünlem, "lütfen" yok', (_, message) => {
    expect(message).not.toMatch(/!|lütfen|başarıyla|kolayca|sadece/i);
  });
});

describe('serverFieldErrors', () => {
  const toField = (path: string) =>
    ({ name: 'name', durationMinutes: 'duration', 'price.amountMinor': 'price' })[path];

  it('alan yollarını form alanına eşler; özel mesaj önceliklidir; eşlenmeyenleri sayar', () => {
    const result = serverFieldErrors(
      problem({
        name: ['already_exists'],
        'price.amountMinor': ['out_of_range'],
        staffIds: ['required'],
      }),
      toField,
      (field, code) =>
        field === 'name' && code === 'already_exists' ? 'Bu adda bir hizmet zaten var.' : undefined,
    );
    expect(result.fields).toEqual({
      name: 'Bu adda bir hizmet zaten var.',
      price: fieldErrorMessages.out_of_range,
    });
    expect(result.unmapped).toBe(1);
  });

  it('doğrulama hatası değilse boş', () => {
    expect(serverFieldErrors(new Error('ağ'), toField)).toEqual({ fields: {}, unmapped: 0 });
  });
});
