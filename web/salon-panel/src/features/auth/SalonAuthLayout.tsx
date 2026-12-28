import { AuthLayout } from '@omvila/ui-web/panel';
import type { ReactNode } from 'react';

/** Salon paneli giriş ve kayıt düzeni (salon-paneli/Giris): ortak düzen, salonun sloganıyla. */
export function SalonAuthLayout({
  children,
  sloganText = 'Takvim, müşteriler, personel ve kasa. Salonunuzun bütün günü tek ekranda.',
}: {
  children: ReactNode;
  sloganText?: string;
}) {
  return (
    <AuthLayout
      sloganTitle={
        <>
          Her randevu
          <br />
          tek yerde.
        </>
      }
      sloganText={sloganText}
    >
      {children}
    </AuthLayout>
  );
}
