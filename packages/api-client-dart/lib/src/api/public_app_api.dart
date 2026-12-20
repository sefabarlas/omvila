//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';
import 'package:omvila_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:omvila_api/src/model/app_version_policy.dart';
import 'package:omvila_api/src/model/device_platform.dart';
import 'package:omvila_api/src/model/mobile_app.dart';
import 'package:omvila_api/src/model/problem.dart';

class PublicAppApi {

  final Dio _dio;

  const PublicAppApi(this._dio);

  /// Uygulamanın sürüm kuralı (zorunlu güncelleme denetimi)
  /// OMVILA ve OMVILA İşletme açılışta ve ön plana dönünce çağırır (T-183). Giriş istemez. Yüklü sürüm minimumVersion&#39;dan eskiyse \&quot;Güncelleme gerekli\&quot; tam ekranı (GuncellemeZorunlu), recommendedVersion&#39;dan eskiyse ana ekranda kapatılabilir \&quot;Yeni sürüm hazır\&quot; şeridi (MainGuncellemeVar) gösterilir. Sürümler noktayla ayrılmış üç sayıdır (1.10.0 &gt; 1.9.0); karşılaştırma sayısaldır. Çağrı başarısız olursa (çevrimdışı, 5xx) uygulama engel koymaz. storeUrl güncelleme butonunun açtığı mağaza sayfasıdır (iki platformda da; Play uygulama içi güncellemesi sonraya, T-183 (10)). Yanıt kısa süre önbelleklenebilir (Cache-Control: public, max-age &#x3D; Platform:AppVersions:CacheSeconds). 
  ///
  /// Parameters:
  /// * [app] - Uygulama (Customer = OMVILA, Business = OMVILA İşletme)
  /// * [platform] - Mağaza platformu
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppVersionPolicy] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppVersionPolicy>> publicGetAppVersionPolicy({ 
    required MobileApp app,
    required DevicePlatform platform,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/public/app-version-policies/{app}/{platform}'.replaceAll('{' r'app' '}', app.toString()).replaceAll('{' r'platform' '}', platform.toString());
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AppVersionPolicy? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppVersionPolicy, AppVersionPolicy>(rawData, 'AppVersionPolicy', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppVersionPolicy>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
