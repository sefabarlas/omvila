import { createFileRoute } from '@tanstack/react-router';
import { loyaltyProgramQuery } from '@/features/loyalty/api';
import { LoyaltySettingsPage } from '@/features/settings/LoyaltySettingsPage';

export const Route = createFileRoute('/_panel/ayarlar/sadakat')({
  loader: ({ context }) => context.queryClient.query(loyaltyProgramQuery(context.api)),
  component: LoyaltySettingsPage,
});
