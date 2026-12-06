import { createFileRoute } from '@tanstack/react-router';
import { ProfilePage } from '@/features/profile/ProfilePage';

// Profilim (T-159): her rol kendi kaydını görür; personel kaydı yoksa sunucu 404 döner.
export const Route = createFileRoute('/_panel/profil')({
  component: ProfilePage,
});
