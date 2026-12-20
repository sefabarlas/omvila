import { createFileRoute } from '@tanstack/react-router';
import { AppVersionsPage } from '@/features/app-versions/AppVersionsPage';
import { RequirePermission } from '@/shared/RequirePermission';

function AppVersions() {
  return (
    <RequirePermission permission="platform.app-versions.view">
      <AppVersionsPage />
    </RequirePermission>
  );
}

export const Route = createFileRoute('/_panel/surumler')({ component: AppVersions });
