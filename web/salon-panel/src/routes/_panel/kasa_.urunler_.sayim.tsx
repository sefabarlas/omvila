import { createFileRoute } from '@tanstack/react-router';
import { StockCountPage } from '@/features/products/StockCountPage';
import { RequirePermission } from '@/shared/RequirePermission';

// Kasa › Ürünler › Stok sayımı (stock.manage; dilim-11).
function StockCountRoute() {
  return (
    <RequirePermission permission="stock.manage">
      <StockCountPage />
    </RequirePermission>
  );
}

export const Route = createFileRoute('/_panel/kasa_/urunler_/sayim')({
  component: StockCountRoute,
});
