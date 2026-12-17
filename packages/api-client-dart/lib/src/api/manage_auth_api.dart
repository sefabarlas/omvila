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

import 'package:omvila_api/src/model/account_deletion_confirm.dart';
import 'package:omvila_api/src/model/manage_account_deletion_result.dart';
import 'package:omvila_api/src/model/manage_auth_result.dart';
import 'package:omvila_api/src/model/manage_otp_request.dart';
import 'package:omvila_api/src/model/otp_challenge_response.dart';
import 'package:omvila_api/src/model/otp_verify_request.dart';
import 'package:omvila_api/src/model/problem.dart';
import 'package:omvila_api/src/model/refresh_request.dart';
import 'package:omvila_api/src/model/signup_request.dart';
import 'package:omvila_api/src/model/token_pair.dart';

class ManageAuthApi {

  final Dio _dio;

  const ManageAuthApi(this._dio);

  /// Hesabı sil (personel ve şube yöneticisi; kodla onay)
  /// HesapSilKod → HesapSilindi. Kod doğruysa silme hemen uygulanır: kullanıcının bu markadaki üyeliği kapanır (UserMembership Disabled), bütün oturumları (panel ve uygulama) kapanır, uygulama cihazları silinir. Kullanıcının platform rolü yoksa giriş kaydı anonimleşir (telefon ve ad silinir; aynı numara sonradan yeni bir hesap açabilir). Personel kaydı (Staff) ve randevu, tahsilat ve prim kayıtları salona aittir, değişmez; salon personeli Personel ekranında pasife alabilir. İşletme sahibi bu uçla hesabını silemez: 409 last_owner_required (sahip manageRequestBrandClosure kullanır). Kod hatalıysa 422 otp_invalid, süresi dolmuşsa 422 otp_expired. Denetime yazılır (Delete, UserMembership). Yanıttan sonra jetonlar geçersizdir; uygulama HesapSilindi ekranını gösterir. 
  ///
  /// Parameters:
  /// * [accountDeletionConfirm] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ManageAccountDeletionResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ManageAccountDeletionResult>> manageDeleteAccount({ 
    required AccountDeletionConfirm accountDeletionConfirm,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/me/account/deletion';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'manageBearer',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(accountDeletionConfirm);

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

    ManageAccountDeletionResult? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ManageAccountDeletionResult, ManageAccountDeletionResult>(rawData, 'ManageAccountDeletionResult', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ManageAccountDeletionResult>(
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

  /// Oturumu kapat
  /// 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> manageLogout({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/auth/logout';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'manageBearer',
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

    return _response;
  }

  /// Erişim jetonunu yenile
  /// Web: yenileme çerezi otomatik gönderilir; X-Requested-With başlığı zorunludur. Mobil: gövdede refreshToken. Yenileme jetonu her kullanımda döndürülür. 
  ///
  /// Parameters:
  /// * [xClientType] - web ise yenileme jetonu HttpOnly çerezde, mobile ise gövdede döner
  /// * [refreshRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [TokenPair] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<TokenPair>> manageRefreshToken({ 
    required String xClientType,
    RefreshRequest? refreshRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/auth/refresh';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'X-Client-Type': xClientType,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(refreshRequest);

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

    TokenPair? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<TokenPair, TokenPair>(rawData, 'TokenPair', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<TokenPair>(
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

  /// Hesabı sil için doğrulama kodu iste (\&quot;Kodla onayla ve sil\&quot;, \&quot;Kodla onayla ve talep gönder\&quot;)
  /// İşletme uygulaması Menü › Hesap › Hesabı sil (isletme-uygulamasi/HesapSil.png personel, IsletmeKapat.png sahip; R1, Apple 5.1.1(v)). Oturumdaki kullanıcının kendi giriş numarasına kod gönderir (OtpChallenge.Purpose AccountDeletion; müşteri hesabı silmeyle aynı amaç, kod hangi oturumda doğrulanırsa yalnız o kullanıcıya uygulanır). Kod iki işte kullanılır: sahip olmayan kullanıcı manageDeleteAccount ile hesabını siler; işletme sahibi manageRequestBrandClosure ile işletmeyi kapatma talebi gönderir. Sınırlar giriş koduyla aynıdır (429). İzin gerekmez; her rol kendi hesabı için ister. 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [OtpChallengeResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<OtpChallengeResponse>> manageRequestAccountDeletionOtp({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/me/account/deletion/otp';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'manageBearer',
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

    OtpChallengeResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<OtpChallengeResponse, OtpChallengeResponse>(rawData, 'OtpChallengeResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<OtpChallengeResponse>(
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

  /// SMS kodu iste (giriş veya kayıt)
  /// \&quot;Panele giriş\&quot; ve \&quot;İşletmenizi oluşturun\&quot; ekranlarındaki \&quot;SMS kodu gönder\&quot;. Numaranın kayıtlı olup olmadığı yanıtta açık edilmez (her durumda 202). 
  ///
  /// Parameters:
  /// * [xClientType] - web ise yenileme jetonu HttpOnly çerezde, mobile ise gövdede döner
  /// * [manageOtpRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [OtpChallengeResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<OtpChallengeResponse>> manageRequestOtp({ 
    required String xClientType,
    required ManageOtpRequest manageOtpRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/auth/otp/request';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'X-Client-Type': xClientType,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(manageOtpRequest);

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

    OtpChallengeResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<OtpChallengeResponse, OtpChallengeResponse>(rawData, 'OtpChallengeResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<OtpChallengeResponse>(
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

  /// İşletmeyi oluştur
  /// Marka, ilk şube, Owner üyeliği ve deneme aboneliği tek transaction&#39;da oluşur.
  ///
  /// Parameters:
  /// * [xClientType] - web ise yenileme jetonu HttpOnly çerezde, mobile ise gövdede döner
  /// * [idempotencyKey] - İstemcinin ürettiği UUID; aynı anahtarla tekrar gelen istek ilk yanıtı alır (24 saat)
  /// * [signupRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ManageAuthResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ManageAuthResult>> manageSignup({ 
    required String xClientType,
    required String idempotencyKey,
    required SignupRequest signupRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/auth/signup';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'X-Client-Type': xClientType,
        r'Idempotency-Key': idempotencyKey,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(signupRequest);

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

    ManageAuthResult? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ManageAuthResult, ManageAuthResult>(rawData, 'ManageAuthResult', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ManageAuthResult>(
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

  /// SMS kodunu doğrula
  /// Kullanıcı varsa oturum açar (result &#x3D; SignedIn). Yoksa kayıt için kısa ömürlü signupToken döner (result &#x3D; SignupRequired). Web istemcisinde (X-Client-Type: web) yenileme jetonu HttpOnly çerez olarak döner, gövdede yer almaz. 
  ///
  /// Parameters:
  /// * [xClientType] - web ise yenileme jetonu HttpOnly çerezde, mobile ise gövdede döner
  /// * [otpVerifyRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ManageAuthResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ManageAuthResult>> manageVerifyOtp({ 
    required String xClientType,
    required OtpVerifyRequest otpVerifyRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/auth/otp/verify';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'X-Client-Type': xClientType,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(otpVerifyRequest);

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

    ManageAuthResult? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ManageAuthResult, ManageAuthResult>(rawData, 'ManageAuthResult', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ManageAuthResult>(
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
