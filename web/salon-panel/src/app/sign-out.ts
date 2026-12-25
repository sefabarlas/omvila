import { useQueryClient } from '@tanstack/react-query';
import { useNavigate } from '@tanstack/react-router';
import { useApi } from './api-context';
import { auth } from './auth';

/** Çıkış: sunucu yenileme çerezini siler ve zinciri iptal eder; istek başarısız olsa da yerel oturum kapanır. */
export function useSignOut(): () => Promise<void> {
  const navigate = useNavigate();
  const api = useApi();
  const queryClient = useQueryClient();
  return async () => {
    try {
      await api.POST('/api/v1/manage/auth/logout');
    } catch {
      // Ağ hatasında da yerel oturum kapanır.
    }
    auth.setToken(null);
    queryClient.clear();
    await navigate({ to: '/giris' });
  };
}
