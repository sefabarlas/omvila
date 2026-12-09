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

import 'package:omvila_api/src/model/bank_account.dart';
import 'package:omvila_api/src/model/bank_account_write.dart';
import 'package:omvila_api/src/model/booking_page_settings.dart';
import 'package:omvila_api/src/model/booking_page_settings_update.dart';
import 'package:omvila_api/src/model/brand.dart';
import 'package:omvila_api/src/model/brand_gallery_order.dart';
import 'package:omvila_api/src/model/brand_settings.dart';
import 'package:omvila_api/src/model/brand_update.dart';
import 'package:omvila_api/src/model/data_export_request.dart';
import 'package:omvila_api/src/model/data_export_request_result.dart';
import 'package:omvila_api/src/model/loyalty_program.dart';
import 'package:omvila_api/src/model/loyalty_program_update.dart';
import 'package:omvila_api/src/model/privacy_settings.dart';
import 'package:omvila_api/src/model/privacy_settings_update.dart';
import 'package:omvila_api/src/model/problem.dart';
import 'package:omvila_api/src/model/staff_permission_settings.dart';
import 'package:omvila_api/src/model/staff_permission_settings_update.dart';

class ManageBrandApi {

  final Dio _dio;

  const ManageBrandApi(this._dio);

  /// Galeriye fotoğraf ekle (\&quot;Fotoğraf ekle\&quot;)
  /// Ayarlar › İşletme bilgileri › Galeri kartındaki \&quot;Fotoğraf ekle\&quot; (design/ekranlar/salon-paneli/AyarlarIsletme.png, GaleriKirp.png; T-165). Fotoğraf galerinin sonuna eklenir ve hemen kaydedilir; \&quot;Değişiklikleri kaydet\&quot; beklenmez. Dosya kuralları marka logosuyla aynıdır (manageUploadBrandLogo): PNG veya JPG, en fazla 2 MB, iki kenarı da en az 400 piksel; biçim içerikten anlaşılır; sunucu yeniden kodlar (meta veri atılır) ve uzun kenarı en fazla 1024 piksele küçültür. Panel 4:3 kırpar; sunucu oranı zorlamaz, rezervasyon sayfası 4:3 kaplayarak gösterir. Galeri en fazla GalleryMaxPhotos (10; sureler-ve-ayarlar.md) fotoğraf alır. Hatalar 400 validation_failed: errors.photo &#x3D; [required] / [too_large] / [invalid_format] / [too_small] / [limit_reached]. If-Match Brand.version&#39;dır; yanıt güncel Brand ve yeni ETag&#39;dir. İzin: settings.manage. 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [photo] - PNG veya JPG, en fazla 2 MB, iki kenarı da en az 400 piksel
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Brand] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Brand>> manageAddBrandGalleryPhoto({ 
    required String ifMatch,
    required MultipartFile photo,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/gallery';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'If-Match': ifMatch,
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
      contentType: 'multipart/form-data',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = FormData.fromMap(<String, dynamic>{
        r'photo': photo,
      });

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

    Brand? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Brand, Brand>(rawData, 'Brand', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Brand>(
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

  /// Galeri fotoğrafını kaldır (\&quot;Fotoğrafı kaldır\&quot;)
  /// Fotoğraf galeriden çıkar ve dosyası silinir; onay sorulmaz (T-165). Galeride olmayan kimlik 404. If-Match Brand.version&#39;dır. İzin: settings.manage. 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [photoId] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Brand] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Brand>> manageDeleteBrandGalleryPhoto({ 
    required String ifMatch,
    required String photoId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/gallery/{photoId}'.replaceAll('{' r'photoId' '}', photoId.toString());
    final _options = Options(
      method: r'DELETE',
      headers: <String, dynamic>{
        r'If-Match': ifMatch,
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

    Brand? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Brand, Brand>(rawData, 'Brand', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Brand>(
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

  /// Logoyu kaldır
  /// Logo kaldırılır, logoUrl null olur; rezervasyon sayfası ve uygulamalar baş harfleri gösterir. Logo yoksa da 200 döner. İzin: settings.manage. 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Brand] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Brand>> manageDeleteBrandLogo({ 
    required String ifMatch,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/logo';
    final _options = Options(
      method: r'DELETE',
      headers: <String, dynamic>{
        r'If-Match': ifMatch,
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

    Brand? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Brand, Brand>(rawData, 'Brand', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Brand>(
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

  /// Kaporanın gönderileceği hesap (Kapora ve IBAN)
  /// Ayarlar → Kapora ve IBAN (AyarlarOdeme) formu ve Randevu kuralları (Ayarlar) kapora bölümündeki \&quot;Kapora IBAN&#39;ı tanımlı · Defne Kaya · TR12 •••• 6789 01\&quot; özeti. Markada tek hesap vardır (tekil kaynak). Hesap hiç tanımlanmadıysa da 200 döner: configured &#x3D; false, alıcı, banka ve IBAN alanları yoktur; transferCodePrefix ve transferWindowMinutes varsayılanlarla (OMV, 120) gelir ki form varsayılanlarla açılsın. Bu durumda ETag W/\&quot;0\&quot; olur ve ilk PUT bu değerle gönderilir. IBAN&#39;ın tamamı bu uçtan hiç dönmez (ibanMasked + ibanLast4). Tam IBAN yalnız müşteriye, randevunun havale bilgisinde (DepositInstructions) gösterilir. İzin: settings.payment (yalnız Owner); diğer roller 403 forbidden. 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [BankAccount] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<BankAccount>> manageGetBankAccount({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/bank-account';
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

    BankAccount? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<BankAccount, BankAccount>(rawData, 'BankAccount', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<BankAccount>(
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

  /// Rezervasyon sayfası ayarları ve bağlantısı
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
  /// Returns a [Future] containing a [Response] with a [BookingPageSettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<BookingPageSettings>> manageGetBookingPageSettings({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/booking-page';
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

    BookingPageSettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<BookingPageSettings, BookingPageSettings>(rawData, 'BookingPageSettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<BookingPageSettings>(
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

  /// İşletme bilgileri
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
  /// Returns a [Future] containing a [Response] with a [Brand] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Brand>> manageGetBrand({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand';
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

    Brand? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Brand, Brand>(rawData, 'Brand', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Brand>(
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

  /// Randevu kuralları ve kapora ayarları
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
  /// Returns a [Future] containing a [Response] with a [BrandSettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<BrandSettings>> manageGetBrandSettings({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/settings';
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

    BrandSettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<BrandSettings, BrandSettings>(rawData, 'BrandSettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<BrandSettings>(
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

  /// Son dışa aktarma isteğinin durumu
  /// AyarlarKvkk \&quot;Tüm verileri dışa aktar\&quot; satırındaki durum rozeti (\&quot;Hazırlanıyor\&quot;, \&quot;Gönderildi\&quot;) sayfa açılışında buradan okunur. Markanın en son isteği döner (isteği markadaki hangi kullanıcı yaptıysa); bağlantı e-postayla gittiyse linkExpiresUtc bağlantının geçerlilik sonudur. Markada hiç istek yoksa 204. İndirme bağlantısı bu yanıtta yoktur, yalnız e-postada gider. İzin: customer.export (yalnız Owner). 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [DataExportRequestResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<DataExportRequestResult>> manageGetLatestDataExport({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/data-exports/latest';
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

    DataExportRequestResult? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<DataExportRequestResult, DataExportRequestResult>(rawData, 'DataExportRequestResult', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<DataExportRequestResult>(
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

  /// Sadakat kartı kuralı (Ayarlar › Sadakat kartı)
  /// AyarlarSadakat ekranı (yol haritası C6, docs/dilimler/dilim-08-sadakat-karti.md). Marka başına bir kural, bütün şubelerde geçerli. Kural hiç kaydedilmediyse de 200 döner: configured &#x3D; false, isEnabled &#x3D; false, stampTarget varsayılan (10), rewardService null; ETag ve version W/\&quot;0\&quot; olur ve ilk PUT bu değerle gönderilir. stampTargetMin ve stampTargetMax formun sınırıdır (platform varsayılanı). İzin: settings.manage. 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [LoyaltyProgram] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<LoyaltyProgram>> manageGetLoyaltyProgram({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/loyalty-program';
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

    LoyaltyProgram? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<LoyaltyProgram, LoyaltyProgram>(rawData, 'LoyaltyProgram', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<LoyaltyProgram>(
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

  /// KVKK ve veri (aydınlatma metni, saklama süresi)
  /// AyarlarKvkk \&quot;Aydınlatma metni\&quot; (\&quot;OMVILA standart aydınlatma metni · Son güncelleme 1 Kasım 2026\&quot;, \&quot;Önizle\&quot;, \&quot;Kendi metnimi kullan\&quot;) ve \&quot;Veri saklama\&quot; (\&quot;İşlem kayıtlarını saklama süresi\&quot; 3 / 5 / 10 yıl). \&quot;Silme talepleri\&quot; manageListDeletionRequests ile gelir. Veri sorumlusu olarak işletme adı ve iletişim bilgisi metne sunucuda eklenir. İzin: settings.manage (Owner). 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PrivacySettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PrivacySettings>> manageGetPrivacySettings({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/privacy';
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

    PrivacySettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<PrivacySettings, PrivacySettings>(rawData, 'PrivacySettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PrivacySettings>(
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

  /// Personele ek yetkiler (Ayarlar → Roller)
  /// AyarlarRoller \&quot;Personele ek yetkiler\&quot;: \&quot;Personel kendi randevusunu iptal edebilir\&quot; ve \&quot;Personel kapora işaretleyebilir\&quot;. İkisi de marka düzeyindedir, bütün personele uygulanır ve varsayılan kapalıdır (S-07, T-162). Açıkken personel yalnız kendi kalemi olan randevularda kullanır (roller-yetkiler.md K*): iptal yalnız Onaylandı durumundaki randevuda; kapora yetkisi \&quot;Kapora geldi\&quot; ve \&quot;Hatırlat\&quot;tır, \&quot;Salon iade etti\&quot; ve \&quot;Kaporasız onayla\&quot; yöneticilerde kalır. Kapalıyken personelin isteği 403 forbidden; ManageSession.permissions personel rolünde bu iki izni yalnız ayar açıkken içerir. İzin: settings.roles (Owner). 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [StaffPermissionSettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<StaffPermissionSettings>> manageGetStaffPermissionSettings({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/staff-permissions';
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

    StaffPermissionSettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<StaffPermissionSettings, StaffPermissionSettings>(rawData, 'StaffPermissionSettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<StaffPermissionSettings>(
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

  /// Galeri sırasını değiştir (\&quot;Sola taşı\&quot;, \&quot;Sağa taşı\&quot;)
  /// Galeri kartındaki sıra düğmeleri (T-165). photoIds galerideki fotoğrafların tamamıdır, her biri bir kez, yeni sırasıyla; eksik, fazla veya tekrarlanan kimlik 400 validation_failed: errors.photoIds &#x3D; [invalid]. If-Match Brand.version&#39;dır. İzin: settings.manage. 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [brandGalleryOrder] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Brand] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Brand>> manageReorderBrandGallery({ 
    required String ifMatch,
    required BrandGalleryOrder brandGalleryOrder,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/gallery/order';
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
      _bodyData = jsonEncode(brandGalleryOrder);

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

    Brand? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Brand, Brand>(rawData, 'Brand', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Brand>(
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

  /// Tüm verileri dışa aktar (\&quot;Dışa aktarma iste\&quot;)
  /// AyarlarKvkk \&quot;Tüm verileri dışa aktar · Müşteriler, randevular ve ödemeler CSV olarak e-postanıza gönderilir\&quot;. İstek kuyruğa alınır (202); dosyalar arka planda hazırlanır, indirme bağlantısı e-postayla gider (bağlantı süresi yapılandırmadadır). email verilmezse kullanıcının kayıtlı e-postası kullanılır; ikisi de yoksa 400 validation_failed (errors.email &#x3D; [required]). Markada hazırlanmakta olan istek varsa yeni istek açılmaz, o istek 202 ile döner. Her istek denetime yazılır (Export). İzin: customer.export (yalnız Owner). 
  ///
  /// Parameters:
  /// * [idempotencyKey] - İstemcinin ürettiği UUID; aynı anahtarla tekrar gelen istek ilk yanıtı alır (24 saat)
  /// * [dataExportRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [DataExportRequestResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<DataExportRequestResult>> manageRequestDataExport({ 
    required String idempotencyKey,
    DataExportRequest? dataExportRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/data-exports';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'Idempotency-Key': idempotencyKey,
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
      _bodyData = jsonEncode(dataExportRequest);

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

    DataExportRequestResult? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<DataExportRequestResult, DataExportRequestResult>(rawData, 'DataExportRequestResult', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<DataExportRequestResult>(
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

  /// Kapora hesabını kaydet (\&quot;Kaydet\&quot;)
  /// AyarlarOdeme \&quot;Kaydet\&quot;. Hesap yoksa oluşturur (If-Match: W/\&quot;0\&quot;), varsa günceller (If-Match: GET&#39;teki ETag). Hesap varken W/\&quot;0\&quot; gönderilirse veya ETag uyuşmazsa 412 concurrency_conflict. iban boşluklu veya boşluksuz, küçük harfle de gönderilebilir; sunucu boşlukları atar, büyük harfe çevirir, TR biçimini (TR + 24 hane, toplam 26 karakter) ve mod-97 denetim hanesini doğrular. Geçersizse 400 validation_failed, errors.iban &#x3D; [invalid_format]. iban ilk kayıtta zorunludur (yoksa errors.iban &#x3D; [required]); hesap varken gönderilmezse kayıtlı IBAN korunur (form maskeli IBAN&#39;ı gösterir, yalnız yeni IBAN yazılırsa gönderilir). transferWindowMinutes yalnız bundan sonra oluşan kaporalı randevulara uygulanır; bekleyen randevuların süresi değişmez. Havale süresi yalnız bu uçtan düzenlenir (BrandSettings&#39;te alanı yoktur). Kayıttan sonra hesap aktiftir (isActive &#x3D; true) ve BrandSettings.depositAvailable true olur. IBAN ve alıcı adı günlüğe yazılmaz. İzin: settings.payment (yalnız Owner). 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [bankAccountWrite] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [BankAccount] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<BankAccount>> manageUpdateBankAccount({ 
    required String ifMatch,
    required BankAccountWrite bankAccountWrite,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/bank-account';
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
      _bodyData = jsonEncode(bankAccountWrite);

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

    BankAccount? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<BankAccount, BankAccount>(rawData, 'BankAccount', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<BankAccount>(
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

  /// Rezervasyon sayfası ayarlarını kaydet
  /// AyarlarRezervasyon ekranı. Bağlantı adı (slug) değişirse eski bağlantı 30 gün yönlendirilir. Ad başka bir işletmede kullanılıyorsa veya başka bir işletmenin yönlendirmesi süren eski bağlantısıysa ya da ayrılmış bir adsa (r, b, d, api, giris, kayit, admin, panel, www…) 409 slug_unavailable. İzin: settings.manage
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [bookingPageSettingsUpdate] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [BookingPageSettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<BookingPageSettings>> manageUpdateBookingPageSettings({ 
    required String ifMatch,
    required BookingPageSettingsUpdate bookingPageSettingsUpdate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/booking-page';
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
      _bodyData = jsonEncode(bookingPageSettingsUpdate);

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

    BookingPageSettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<BookingPageSettings, BookingPageSettings>(rawData, 'BookingPageSettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<BookingPageSettings>(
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

  /// İşletme bilgilerini güncelle
  /// İzin: settings.manage
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [brandUpdate] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Brand] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Brand>> manageUpdateBrand({ 
    required String ifMatch,
    required BrandUpdate brandUpdate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand';
    final _options = Options(
      method: r'PATCH',
      headers: <String, dynamic>{
        r'If-Match': ifMatch,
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
      _bodyData = jsonEncode(brandUpdate);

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

    Brand? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Brand, Brand>(rawData, 'Brand', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Brand>(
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

  /// Ayarları kaydet (\&quot;Değişiklikleri kaydet\&quot;)
  /// İzin: settings.manage
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [brandSettings] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [BrandSettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<BrandSettings>> manageUpdateBrandSettings({ 
    required String ifMatch,
    required BrandSettings brandSettings,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/settings';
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
      _bodyData = jsonEncode(brandSettings);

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

    BrandSettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<BrandSettings, BrandSettings>(rawData, 'BrandSettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<BrandSettings>(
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

  /// Sadakat kartı kuralını kaydet
  /// AyarlarSadakat \&quot;Değişiklikleri kaydet\&quot;. Toplanan damgalar ve doğmuş hediye hakları korunur; kapalıyken damga düşmez, kasada hediye önerilmez ve müşteriye gösterilmez. Hedef düşürülürse sayacı yeni hedefe ulaşan kartlarda haklar aynı işlemde doğar (yeni hedefe göre). Doğmuş hak, doğduğu andaki hediye hizmete bağlı kalır. Doğrulama 400 validation_failed: stampTarget aralık dışı (errors.stampTarget), isEnabled &#x3D; true iken rewardServiceId yok veya markanın aktif hizmeti değil (errors.rewardServiceId), eligibleScope &#x3D; SelectedServices iken liste boş veya markanın olmayan hizmet (errors.eligibleServiceIds). İzin: settings.manage (yalnız Owner). 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [loyaltyProgramUpdate] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [LoyaltyProgram] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<LoyaltyProgram>> manageUpdateLoyaltyProgram({ 
    required String ifMatch,
    required LoyaltyProgramUpdate loyaltyProgramUpdate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/loyalty-program';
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
      _bodyData = jsonEncode(loyaltyProgramUpdate);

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

    LoyaltyProgram? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<LoyaltyProgram, LoyaltyProgram>(rawData, 'LoyaltyProgram', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<LoyaltyProgram>(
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

  /// KVKK ayarlarını kaydet (\&quot;Değişiklikleri kaydet\&quot;)
  /// noticeMode &#x3D; Custom ise customNoticeText zorunludur (yoksa 400 validation_failed, errors.customNoticeText &#x3D; [required]); Standard&#39;a dönünce salonun metni saklanır ama gösterilmez. transactionRetentionYears yalnız 3, 5 veya 10 olabilir (yoksa errors.transactionRetentionYears &#x3D; [out_of_range]). Kaydedilen metin rezervasyon sayfasında ve müşteri uygulamasında gösterilir; değişiklik denetime yazılır. İzin: settings.manage (Owner). 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [privacySettingsUpdate] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PrivacySettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PrivacySettings>> manageUpdatePrivacySettings({ 
    required String ifMatch,
    required PrivacySettingsUpdate privacySettingsUpdate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/privacy';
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
      _bodyData = jsonEncode(privacySettingsUpdate);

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

    PrivacySettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<PrivacySettings, PrivacySettings>(rawData, 'PrivacySettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PrivacySettings>(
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

  /// Personele ek yetkileri kaydet (anahtar değişince)
  /// İki anahtar birlikte gönderilir (eksikse 400 validation_failed, errors.&lt;alan&gt; &#x3D; [required]). Değişiklik bir sonraki istekten itibaren geçerlidir; personelin açık oturumu izinleri ManageSession ile yeniden okuyunca menü ve butonlar güncellenir. Değişiklik denetime yazılır. İzin: settings.roles (Owner). 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [staffPermissionSettingsUpdate] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [StaffPermissionSettings] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<StaffPermissionSettings>> manageUpdateStaffPermissionSettings({ 
    required String ifMatch,
    required StaffPermissionSettingsUpdate staffPermissionSettingsUpdate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/staff-permissions';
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
      _bodyData = jsonEncode(staffPermissionSettingsUpdate);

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

    StaffPermissionSettings? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<StaffPermissionSettings, StaffPermissionSettings>(rawData, 'StaffPermissionSettings', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<StaffPermissionSettings>(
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

  /// Logo yükle (\&quot;Logo yükle\&quot;)
  /// Ayarlar › İşletme bilgileri › Marka kartındaki \&quot;Logo yükle\&quot; (design/ekranlar/salon-paneli/AyarlarIsletme.png). Dosya hemen kaydedilir; \&quot;Değişiklikleri kaydet\&quot; beklenmez. PNG veya JPG, en fazla 2 MB, iki kenarı da en az 400 piksel (guvenlik-kvkk.md § Dosya yükleme, alan-modeli.md Brand.LogoUrl). Biçim dosyanın içeriğinden anlaşılır; dosya adına ve başlığa güvenilmez. Sunucu resmi yeniden kodlar (meta veri atılır) ve uzun kenarı en fazla 1024 piksele küçültür. Her yükleme yeni bir adres üretir; logoUrl publicGetBrandLogo&#39;yu gösterir. Hatalar 400 validation_failed: errors.logo &#x3D; [required] / [too_large] / [invalid_format] / [too_small]. Yanıt güncel Brand ve yeni ETag&#39;dir. İzin: settings.manage. 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [logo] - PNG veya JPG, en fazla 2 MB, iki kenarı da en az 400 piksel
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Brand] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Brand>> manageUploadBrandLogo({ 
    required String ifMatch,
    required MultipartFile logo,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/brand/logo';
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
            'name': 'manageBearer',
          },
        ],
        ...?extra,
      },
      contentType: 'multipart/form-data',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = FormData.fromMap(<String, dynamic>{
        r'logo': logo,
      });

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

    Brand? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Brand, Brand>(rawData, 'Brand', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Brand>(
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
