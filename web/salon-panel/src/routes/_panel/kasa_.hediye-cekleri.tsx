import { createFileRoute } from '@tanstack/react-router';
import { GiftVouchersPage } from '@/features/gift-vouchers/GiftVouchersPage';
import { RequirePermission } from '@/shared/RequirePermission';

// Kasa › Hediye çekleri (payment.collect; dilim-09): Kasa altında alt rota, menüde Kasa seçili kalır.
function GiftVouchersRoute() {
  return (
    <RequirePermission permission="payment.collect">
      <GiftVouchersPage />
    </RequirePermission>
  );
}

export const Route = createFileRoute('/_panel/kasa_/hediye-cekleri')({
  component: GiftVouchersRoute,
});
