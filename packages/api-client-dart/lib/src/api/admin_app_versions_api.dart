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

import 'package:omvila_api/src/model/admin_app_version_impact.dart';
import 'package:omvila_api/src/model/admin_app_version_policy.dart';
import 'package:omvila_api/src/model/admin_app_version_policy_list.dart';
import 'package:omvila_api/src/model/admin_app_version_policy_update.dart';
import 'package:omvila_api/src/model/device_platform.dart';
import 'package:omvila_api/src/model/mobile_app.dart';
import 'package:omvila_api/src/model/problem.dart';

class AdminAppVersionsApi {

  final Dio _dio;

  const AdminAppVersionsApi(this._dio);

  /// En düşük sürümü yükseltmenin etkisi
  /// PSurumDuzenle uyarısı (\&quot;Son 30 günde görülen 37 cihaz güncellemeden uygulamayı kullanamayacak\&quot;): son deviceWindowDays günde görülen ve minimumVersion&#39;dan eski kayıtlı cihaz sayısı. Pencere en düşük sürüm alanı değiştikçe çağırır. Sürüm biçimi hatalıysa 400 (minimumVersion invalid_format). İzin: platform.app-versions.view. 
  ///
  /// Parameters:
  /// * [minimumVersion] - Denenen en düşük sürüm
  /// * [app] - Uygulama (Customer = OMVILA, Business = OMVILA İşletme)
  /// * [platform] - Mağaza platformu
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AdminAppVersionImpact] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AdminAppVersionImpact>> adminGetAppVersionImpact({ 
    required String minimumVersion,
    required MobileApp app,
    required DevicePlatform platform,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/admin/app-version-policies/{app}/{platform}/impact'.replaceAll('{' r'app' '}', app.toString()).replaceAll('{' r'platform' '}', platform.toString());
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'adminBearer',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      r'minimumVersion': minimumVersion,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AdminAppVersionImpact? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AdminAppVersionImpact, AdminAppVersionImpact>(rawData, 'AdminAppVersionImpact', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AdminAppVersionImpact>(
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

  /// Uygulama sürümleri
  /// PSurumler (Destek › Uygulama sürümleri): uygulama ve platform başına en düşük ve önerilen sürüm, \&quot;Önerilenin altında\&quot; (son 30 günde görülen ve recommendedVersion&#39;dan eski kayıtlı cihaz; Device.AppVersion, Device.LastSeenUtc), \&quot;Son değişiklik\&quot;. Dört satır her zaman döner (Customer/Business × iOS/Android); hiç düzenlenmemiş satırda değerler yapılandırmadaki varsayılandır, updatedAtUtc ve updatedByName yoktur. İzin: platform.app-versions.view (bütün platform rolleri; Destek ve Finans görüntüler, \&quot;Düzenle\&quot; kilitli). 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AdminAppVersionPolicyList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AdminAppVersionPolicyList>> adminListAppVersionPolicies({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/admin/app-version-policies';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'adminBearer',
          },
        ],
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

    AdminAppVersionPolicyList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AdminAppVersionPolicyList, AdminAppVersionPolicyList>(rawData, 'AdminAppVersionPolicyList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AdminAppVersionPolicyList>(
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

  /// Sürüm kuralını kaydet (\&quot;Sürüm kuralını düzenle\&quot;)
  /// PSurumDuzenle penceresi. Sürümler noktayla ayrılmış üç sayıdır (ör. 1.1.0); değilse 400 (errors.minimumVersion veya recommendedVersion &#x3D; [invalid_format]). recommendedVersion minimumVersion&#39;dan eski olamaz: 400 (errors.recommendedVersion &#x3D; [out_of_range]). minimumVersion yükseliyorsa storeAvailabilityConfirmed true olmalıdır (\&quot;1.1.0 App Store&#39;da herkese açık\&quot;); değilse 400 (errors.storeAvailabilityConfirmed &#x3D; [required]). Düşürmek ve önerileni değiştirmek onay istemez. Kayıt ilk kez düzenleniyorsa If-Match W/\&quot;0\&quot; gönderilir. Denetime yazılır (Update, AppVersionPolicy; eski ve yeni sürümler). İzin: platform.app-versions.manage (yalnız PlatformAdmin); Destek ve Finans 403. 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [app] - Uygulama (Customer = OMVILA, Business = OMVILA İşletme)
  /// * [platform] - Mağaza platformu
  /// * [adminAppVersionPolicyUpdate] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AdminAppVersionPolicy] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AdminAppVersionPolicy>> adminUpdateAppVersionPolicy({ 
    required String ifMatch,
    required MobileApp app,
    required DevicePlatform platform,
    required AdminAppVersionPolicyUpdate adminAppVersionPolicyUpdate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/admin/app-version-policies/{app}/{platform}'.replaceAll('{' r'app' '}', app.toString()).replaceAll('{' r'platform' '}', platform.toString());
    final _options = Options(
      method: r'PUT',
      headers: <String, dynamic>{
        r'If-Match': ifMatch,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'adminBearer',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(adminAppVersionPolicyUpdate);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AdminAppVersionPolicy? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AdminAppVersionPolicy, AdminAppVersionPolicy>(rawData, 'AdminAppVersionPolicy', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AdminAppVersionPolicy>(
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
