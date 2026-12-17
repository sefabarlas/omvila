import { describe, expect, it } from 'vitest';
import { branchAddress } from './address';

// Şube adresi işletme tarafından girilir ve boş olabilir (yeni işletme); boş parça ayırıcı bırakmaz.
describe('branchAddress', () => {
  it('adres, ilçe ve il: "Moda Cad. 42, Kadıköy · İstanbul"', () => {
    expect(
      branchAddress({ addressLine: 'Moda Cad. 42', district: 'Kadıköy', city: 'İstanbul' }),
    ).toBe('Moda Cad. 42, Kadıköy · İstanbul');
  });

  it('il istenmezse yalnız adres ve ilçe', () => {
    expect(branchAddress({ addressLine: 'Moda Cad. 42', district: 'Kadıköy' })).toBe(
      'Moda Cad. 42, Kadıköy',
    );
  });

  it('boş parçalar atlanır; ayırıcı kalmaz', () => {
    expect(branchAddress({ addressLine: '', district: 'Kadıköy', city: 'İstanbul' })).toBe(
      'Kadıköy · İstanbul',
    );
    expect(branchAddress({ addressLine: 'Moda Cad. 42', district: ' ', city: '' })).toBe(
      'Moda Cad. 42',
    );
    expect(branchAddress({ addressLine: '', district: '', city: 'İstanbul' })).toBe('İstanbul');
  });

  it('hepsi boşsa null', () => {
    expect(branchAddress({ addressLine: '', district: '', city: '' })).toBeNull();
    expect(branchAddress({ addressLine: '', district: '' })).toBeNull();
  });
});
