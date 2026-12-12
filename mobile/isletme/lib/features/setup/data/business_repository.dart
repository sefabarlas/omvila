import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// İşletme bilgileri: marka ve oturumdaki ilk şube (ikinci şube salon
/// panelinden eklenir).
typedef BusinessInfo = ({Brand brand, Branch branch});

/// İşletme bilgileri (IsletmeBilgileri).
final FutureProvider<BusinessInfo> businessInfoProvider =
    FutureProvider.autoDispose<BusinessInfo>((ref) async {
      final session = await ref.watch(authControllerProvider.future);
      final api = ref.watch(apiProvider);
      final branchId = session!.branches.first.id;
      final (brand, branch) = await (
        _call(api.getManageBrandApi().manageGetBrand),
        _call(
          () => api.getManageBranchesApi().manageGetBranch(branchId: branchId),
        ),
      ).wait;
      return (brand: brand, branch: branch);
    });

/// Formdaki değerler.
typedef BusinessDraft = ({
  String name,
  IndustryCode industryCode,
  String branchName,
  String addressLine,
  String district,
  String city,

  /// Sunucu E.164'e çevirir (PhoneInput); boşsa null.
  String? phone,
});

/// Değişen kaydı If-Match ile kaydeder (önce marka, sonra şube). Üretilmiş
/// istemci boş alanları da yazar (T-113 (3)): formda olmayan alanlar güncel
/// değerleriyle gider. Marka adı değişince oturum yenilenir.
final saveBusinessInfoProvider =
    Provider<Future<BusinessInfo> Function(BusinessInfo, BusinessDraft)>(
      (ref) => (info, draft) async {
        final api = ref.read(apiProvider);
        var brand = info.brand;
        var branch = info.branch;
        if (draft.name != brand.name ||
            draft.industryCode != brand.industryCode) {
          brand = await _call(
            () => api.getManageBrandApi().manageUpdateBrand(
              ifMatch: ifMatch(brand.version),
              brandUpdate: BrandUpdate(
                name: draft.name,
                industryCode: draft.industryCode,
                shortDescription: brand.shortDescription,
                phone: brand.phone,
                email: brand.email,
                instagram: brand.instagram,
                website: brand.website,
                legalName: brand.legalName,
                taxOffice: brand.taxOffice,
                taxNumber: brand.taxNumber,
              ),
            ),
          );
        }

        if (draft.branchName != branch.name ||
            draft.addressLine != branch.addressLine ||
            draft.district != branch.district ||
            draft.city != branch.city ||
            draft.phone != branch.phone) {
          final slot = branch.slotIntervalMinutes;
          branch = await _call(
            () => api.getManageBranchesApi().manageUpdateBranch(
              ifMatch: ifMatch(branch.version),
              branchId: branch.id,
              branchUpdate: BranchUpdate(
                name: draft.branchName,
                addressLine: draft.addressLine,
                district: draft.district,
                city: draft.city,
                phone: draft.phone,
                postalCode: branch.postalCode,
                latitude: branch.latitude,
                longitude: branch.longitude,
                email: branch.email,
                slotIntervalMinutes: slot == null
                    ? null
                    : BranchUpdateSlotIntervalMinutesEnum.values.byName(
                        slot.name,
                      ),
              ),
            ),
          );
        }

        if (brand.name != info.brand.name || branch.name != info.branch.name) {
          await ref.read(authControllerProvider.notifier).reloadSession();
        }

        return (brand: brand, branch: branch);
      },
    );
