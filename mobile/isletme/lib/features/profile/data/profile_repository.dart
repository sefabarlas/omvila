import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Primim (Profil). Kullanıcının bu markada personel kaydı yoksa sunucu 404
/// döner: null (prim bölümü gizlenir).
final FutureProvider<MyCommissionSummary?> myCommissionProvider =
    FutureProvider.autoDispose<MyCommissionSummary?>((ref) async {
      try {
        return await _call(
          () => ref
              .watch(apiProvider)
              .getManageTodayApi()
              .manageGetMyCommissionSummary(),
        );
      } on ApiProblem catch (e) {
        if (e.status == 404) {
          return null;
        }

        rethrow;
      }
    });

/// Kendi bildirim tercihlerim (BildirimAyar).
final FutureProvider<MyNotificationPreferences> myPreferencesProvider =
    FutureProvider.autoDispose<MyNotificationPreferences>(
      (ref) => _call(
        () => ref
            .watch(apiProvider)
            .getManageNotificationsApi()
            .manageGetMyNotificationPreferences(),
      ),
    );

/// Tercihleri kaydeder (anahtarların hepsi, If-Match = okunan sürüm).
final savePreferencesProvider =
    Provider<
      Future<MyNotificationPreferences> Function(MyNotificationPreferences)
    >(
      (ref) =>
          (prefs) => _call(
            () => ref
                .read(apiProvider)
                .getManageNotificationsApi()
                .manageUpdateMyNotificationPreferences(
                  ifMatch: ifMatch(prefs.version ?? '*'),
                  myNotificationPreferences: prefs,
                ),
          ),
    );

/// Profilim (manageGetMyProfile). Kullanıcının bu markada personel kaydı
/// yoksa sunucu 404 döner: null (Profil başlığı Profilim'e götürmez).
final FutureProvider<MyProfile?> myProfileProvider =
    FutureProvider.autoDispose<MyProfile?>((ref) async {
      try {
        return await _call(
          () => ref.watch(apiProvider).getManageStaffApi().manageGetMyProfile(),
        );
      } on ApiProblem catch (e) {
        if (e.status == 404) {
          return null;
        }

        rethrow;
      }
    });

/// Profilimi kaydeder (If-Match = okunan sürüm). Üretilmiş istemci `title`'ı
/// her istekte yazar (T-113 (3)); çağıran güncel unvanı verir.
final saveMyProfileProvider =
    Provider<Future<MyProfile> Function(MyProfile, MyProfileUpdate)>(
      (ref) =>
          (profile, update) => _call(
            () => ref
                .read(apiProvider)
                .getManageStaffApi()
                .manageUpdateMyProfile(
                  ifMatch: ifMatch(profile.version),
                  myProfileUpdate: update,
                ),
          ),
    );

/// Kendi fotoğrafını yükler (manageUploadStaffPhoto; If-Match = Profilim
/// sürümü).
final uploadMyPhotoProvider =
    Provider<Future<StaffDetail> Function(MyProfile, PickedImage)>(
      (ref) =>
          (profile, image) => _call(
            () => ref
                .read(apiProvider)
                .getManageStaffApi()
                .manageUploadStaffPhoto(
                  ifMatch: ifMatch(profile.version),
                  staffId: profile.staffId,
                  photo: multipartImage(image),
                ),
          ),
    );

/// Marka logosunu yükler (manageUploadBrandLogo): sürüm yüklemeden hemen önce
/// okunur (manageGetBrand), If-Match ile gider.
final uploadBrandLogoProvider = Provider<Future<Brand> Function(PickedImage)>(
  (ref) => (image) async {
    final api = ref.read(apiProvider).getManageBrandApi();
    final brand = await _call(api.manageGetBrand);
    return await _call(
      () => api.manageUploadBrandLogo(
        ifMatch: ifMatch(brand.version),
        logo: multipartImage(image),
      ),
    );
  },
);

/// Marka logosunu kaldırır (manageDeleteBrandLogo): sürüm hemen önce okunur
/// (manageGetBrand), If-Match ile gider.
final deleteBrandLogoProvider = Provider<Future<Brand> Function()>(
  (ref) => () async {
    final api = ref.read(apiProvider).getManageBrandApi();
    final brand = await _call(api.manageGetBrand);
    return await _call(
      () => api.manageDeleteBrandLogo(ifMatch: ifMatch(brand.version)),
    );
  },
);
