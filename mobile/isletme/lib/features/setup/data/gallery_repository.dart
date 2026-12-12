import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/setup/data/business_repository.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Galeri sınırı (GalleryMaxPhotos, sureler-ve-ayarlar.md; sunucu da
/// `limit_reached` ile denetler).
const galleryMaxPhotos = 10;

/// Galeri (Brand.gallery; gösterim sırasıyla).
final FutureProvider<Brand> galleryBrandProvider =
    FutureProvider.autoDispose<Brand>(
      (ref) => _call(ref.watch(apiProvider).getManageBrandApi().manageGetBrand),
    );

/// [ids] içinde [index]teki fotoğrafı [to] konumuna taşır.
List<String> movePhoto(List<String> ids, int index, int to) {
  final next = [...ids];
  final id = next.removeAt(index);
  next.insert(to.clamp(0, next.length), id);
  return next;
}

/// Galeri eylemleri: her biri marka sürümünü If-Match ile taşır.
class GalleryActions {
  /// Eylemler.
  const new(this._ref);

  final Ref _ref;

  ManageBrandApi get _api => _ref.read(apiProvider).getManageBrandApi();

  /// Fotoğrafı galerinin sonuna ekler; sürüm hemen önce okunur.
  Future<Brand> add(PickedImage image) async {
    final brand = await _call(_api.manageGetBrand);
    return _done(
      await _call(
        () => _api.manageAddBrandGalleryPhoto(
          ifMatch: ifMatch(brand.version),
          photo: multipartImage(image),
        ),
      ),
    );
  }

  /// Yeni sıra (fotoğrafların tamamı).
  Future<Brand> reorder(Brand brand, List<String> ids) async => _done(
    await _call(
      () => _api.manageReorderBrandGallery(
        ifMatch: ifMatch(brand.version),
        brandGalleryOrder: BrandGalleryOrder(photoIds: ids),
      ),
    ),
  );

  /// Fotoğrafı kaldırır (onay sorulmaz, T-165).
  Future<Brand> remove(Brand brand, String photoId) async => _done(
    await _call(
      () => _api.manageDeleteBrandGalleryPhoto(
        ifMatch: ifMatch(brand.version),
        photoId: photoId,
      ),
    ),
  );

  Brand _done(Brand brand) {
    _ref
      ..invalidate(galleryBrandProvider)
      ..invalidate(businessInfoProvider);
    return brand;
  }
}

/// Galeri eylemleri.
final Provider<GalleryActions> galleryActionsProvider =
    Provider<GalleryActions>(GalleryActions.new);
