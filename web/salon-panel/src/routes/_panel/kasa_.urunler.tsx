import { createFileRoute } from '@tanstack/react-router';
import { ProductsPage } from '@/features/products/ProductsPage';
import { RequirePermission } from '@/shared/RequirePermission';

// Kasa › Ürünler (payment.collect; dilim-11): Kasa altında alt rota, menüde Kasa seçili kalır.
function ProductsRoute() {
  return (
    <RequirePermission permission="payment.collect">
      <ProductsPage />
    </RequirePermission>
  );
}

export const Route = createFileRoute('/_panel/kasa_/urunler')({
  component: ProductsRoute,
});
