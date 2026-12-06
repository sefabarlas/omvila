import { ifMatch, unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';

export type MyProfile = components['schemas']['MyProfile'];
export type MyProfileUpdate = components['schemas']['MyProfileUpdate'];

export function myProfileQuery(api: Api) {
  return queryOptions({
    queryKey: queryKeys.myProfile(),
    queryFn: () => unwrap(api.GET('/api/v1/manage/me/profile')),
  });
}

function useProfileInvalidation() {
  const queryClient = useQueryClient();
  // Ad kenar menüde (session), personel kartında ve takvimde; fotoğraf aynı yerlerde görünür.
  return () =>
    Promise.all([
      queryClient.invalidateQueries({ queryKey: queryKeys.session() }),
      queryClient.invalidateQueries({ queryKey: queryKeys.staff() }),
      queryClient.invalidateQueries({ queryKey: ['calendar'] }),
    ]);
}

/** "Değişiklikleri kaydet" (manageUpdateMyProfile). */
export function useUpdateMyProfile() {
  const api = useApi();
  const queryClient = useQueryClient();
  const invalidate = useProfileInvalidation();
  return useMutation({
    mutationFn: ({ version, body }: { version: string; body: MyProfileUpdate }) =>
      unwrap(
        api.PATCH('/api/v1/manage/me/profile', { params: { header: ifMatch(version) }, body }),
      ),
    onSuccess: async (profile) => {
      queryClient.setQueryData(queryKeys.myProfile(), profile);
      await invalidate();
    },
  });
}

/** Kendi fotoğrafı (manageUploadStaffPhoto, kendi personel kaydı; T-159). */
export function useUploadMyPhoto() {
  const api = useApi();
  const queryClient = useQueryClient();
  const invalidate = useProfileInvalidation();
  return useMutation({
    mutationFn: ({ profile, file }: { profile: MyProfile; file: File }) =>
      unwrap(
        api.PUT('/api/v1/manage/staff/{staffId}/photo', {
          params: { path: { staffId: profile.staffId }, header: ifMatch(profile.version) },
          // Üretilen tür ikiliyi string sayar; gövde FormData olarak gider.
          body: { photo: file as unknown as string },
          bodySerializer: (body) => {
            const form = new FormData();
            form.append('photo', body.photo as unknown as Blob);
            return form;
          },
        }),
      ),
    onSuccess: async (staff, { profile }) => {
      queryClient.setQueryData<MyProfile>(queryKeys.myProfile(), {
        ...profile,
        photoUrl: staff.photoUrl ?? null,
        version: staff.version,
      });
      await invalidate();
    },
  });
}
