import { render, screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { catalogFixture, ids } from '@/test/booking-fixtures';
import type { Selection } from '../selection';
import { StaffStep } from './StaffStep';

const selection: Selection = {
  step: 'staff',
  branchId: null,
  serviceIds: [ids.sac],
  sameStaff: true,
  staff: [''],
  date: null,
  time: null,
};

function renderStep(showPrices: boolean) {
  render(
    <StaffStep
      catalog={catalogFixture()}
      selection={selection}
      showPrices={showPrices}
      onChange={() => undefined}
    />,
  );
}

describe('personel adımı alt notu (Personel.png)', () => {
  it('fiyatlar görünürken fiyatın personele göre değişebileceğini söyler', () => {
    renderStep(true);
    expect(
      screen.getByText(
        'Yalnızca seçtiğiniz hizmetleri veren personel listelenir. Fiyat personele göre değişebilir.',
      ),
    ).toBeTruthy();
  });

  it('markada fiyat gösterimi kapalıysa fiyat cümlesi yok', () => {
    renderStep(false);
    expect(
      screen.getByText('Yalnızca seçtiğiniz hizmetleri veren personel listelenir.'),
    ).toBeTruthy();
    expect(document.body.textContent).not.toContain('Fiyat personele göre değişebilir.');
  });
});
