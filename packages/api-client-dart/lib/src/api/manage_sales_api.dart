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

import 'package:omvila_api/src/model/cash_day.dart';
import 'package:omvila_api/src/model/cash_day_close_request.dart';
import 'package:omvila_api/src/model/gift_voucher_cancel_request.dart';
import 'package:omvila_api/src/model/gift_voucher_detail.dart';
import 'package:omvila_api/src/model/gift_voucher_page.dart';
import 'package:omvila_api/src/model/gift_voucher_sale_request.dart';
import 'package:omvila_api/src/model/gift_voucher_summary.dart';
import 'package:omvila_api/src/model/problem.dart';

class ManageSalesApi {

  final Dio _dio;

  const ManageSalesApi(this._dio);

  /// Çeki iptal et
  /// HediyeCekiDetay \&quot;Çeki iptal et\&quot;: yalnız hiç kullanılmamış Active çek. Çek Cancelled olur, satış tahsilatı tutarın tamamıyla iade işaretlenir (\&quot;Salon iade etti\&quot; gibi; parayı salon kendisi iade eder, nakit iade o günün beklenen nakdinden düşer). Kullanılmış veya Active olmayan çek 409 invalid_state_transition. reason boşsa 400 validation_failed. Bildirim gönderilmez. İzin: payment.collect (satış şubesi kapsamında). 
  ///
  /// Parameters:
  /// * [ifMatch] - GET yanıtındaki ETag değeri
  /// * [giftVoucherId] 
  /// * [giftVoucherCancelRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [GiftVoucherDetail] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<GiftVoucherDetail>> manageCancelGiftVoucher({ 
    required String ifMatch,
    required String giftVoucherId,
    required GiftVoucherCancelRequest giftVoucherCancelRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/gift-vouchers/{giftVoucherId}/cancel'.replaceAll('{' r'giftVoucherId' '}', giftVoucherId.toString());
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
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(giftVoucherCancelRequest);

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

    GiftVoucherDetail? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<GiftVoucherDetail, GiftVoucherDetail>(rawData, 'GiftVoucherDetail', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<GiftVoucherDetail>(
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

  /// Günü kapat (\&quot;Günü kapat\&quot;, Kasa sayımı)
  /// Kasa ekranı \&quot;Kasa sayımı\&quot; + \&quot;Günü kapat\&quot;. Beklenen nakit sunucuda hesaplanır (nakit tahsilatlar − o gün işaretlenen nakit iadeler, docs/acik-sorular.md T-86); fark &#x3D; sayılan − beklenen. Fark 0 değilse differenceNote zorunludur (yoksa 400 validation_failed, errors.differenceNote &#x3D; [required]). Gün bugünden sonraysa 400 validation_failed (errors.date &#x3D; [out_of_range]). Gün zaten kapatılmışsa 409 cash_day_already_closed. Kapanmış güne yeni tahsilat yazılabilir; raporda recordedAfterDayClose ile işaretlenir. Para kaydı oluşturduğu için Idempotency-Key ister. İzin: cash.close (Owner, BranchManager kendi şubesinde). 
  ///
  /// Parameters:
  /// * [idempotencyKey] - İstemcinin ürettiği UUID; aynı anahtarla tekrar gelen istek ilk yanıtı alır (24 saat)
  /// * [cashDayCloseRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CashDay] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CashDay>> manageCloseCashDay({ 
    required String idempotencyKey,
    required CashDayCloseRequest cashDayCloseRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/cash/close';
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
      _bodyData = jsonEncode(cashDayCloseRequest);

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

    CashDay? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<CashDay, CashDay>(rawData, 'CashDay', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CashDay>(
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

  /// Kasa (günün tahsilatları)
  /// Kasa ve KasaBos ekranları. Şubenin bir yerel günündeki bütün tahsilat kayıtları (randevu, kapora, paket satışı), yöntem bazında toplamlar, beklenen nakit ve gün kapatma kaydı. date verilmezse şubenin bugünü. \&quot;Önceki günler\&quot; aynı uçla date değiştirilerek açılır. Kayıt yoksa payments boş, toplamlar 0 döner (KasaBos). İzin: payment.collect (Owner, BranchManager kendi şubesinde); personel 403. 
  ///
  /// Parameters:
  /// * [branchId] 
  /// * [date] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CashDay] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CashDay>> manageGetCashDay({ 
    required String branchId,
    DateTime? date,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/cash';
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

    final _queryParameters = <String, dynamic>{
      r'branchId': branchId,
      if (date != null) r'date': formatDateOnly(date),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    CashDay? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<CashDay, CashDay>(rawData, 'CashDay', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CashDay>(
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

  /// Hediye çeki ayrıntısı (yan panel)
  /// HediyeCekiDetay: çek, satış bilgisi ve kullanımları (eskiden yeniye). Şube yöneticisi kapsamı dışındaki şubede satılmış çekte 404. İzin: payment.collect. 
  ///
  /// Parameters:
  /// * [giftVoucherId] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [GiftVoucherDetail] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<GiftVoucherDetail>> manageGetGiftVoucher({ 
    required String giftVoucherId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/gift-vouchers/{giftVoucherId}'.replaceAll('{' r'giftVoucherId' '}', giftVoucherId.toString());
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

    GiftVoucherDetail? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<GiftVoucherDetail, GiftVoucherDetail>(rawData, 'GiftVoucherDetail', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<GiftVoucherDetail>(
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

  /// Hediye çekleri (Kasa › Hediye çekleri)
  /// HediyeCekleri ve HediyeCekleriBos ekranları (C4, docs/dilimler/dilim-09-hediye-ceki.md). Çekler en yeni satış önde; status verilmezse Active. q kodun bir parçasıdır (büyük/küçük harf, boşluk ve tire yok sayılır). summary dört bloğu verir ve status/q süzgecinden bağımsızdır. Şube yöneticisi yalnız kapsamındaki şubelerde satılan çekleri görür (summary de öyle); kasada kodla arama için manageLookupGiftVoucher kullanılır. İzin: payment.collect (Owner, BranchManager kendi şubesinde); personel 403. 
  ///
  /// Parameters:
  /// * [status] 
  /// * [q] - Kod parçası
  /// * [limit] 
  /// * [cursor] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [GiftVoucherPage] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<GiftVoucherPage>> manageListGiftVouchers({ 
    String? status,
    String? q,
    int? limit = 50,
    String? cursor,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/gift-vouchers';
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

    final _queryParameters = <String, dynamic>{
      if (status != null) r'status': status,
      if (q != null) r'q': q,
      if (limit != null) r'limit': limit,
      if (cursor != null) r'cursor': cursor,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    GiftVoucherPage? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<GiftVoucherPage, GiftVoucherPage>(rawData, 'GiftVoucherPage', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<GiftVoucherPage>(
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

  /// Hediye çekini kodla bul (Tamamla ve ödeme al)
  /// OdemeAlHediyeCeki: kasada girilen kodun çekini döner. Çek markanın bütün şubelerinde geçerli olduğu için şube kapsamından bağımsızdır; her durumdaki çek döner (istemci Active olmayanı veya bakiyesi 0 olanı kullanılamaz gösterir). Kod büyük/küçük harf, boşluk ve tireden bağımsızdır. Bilinmeyen kod veya başka markanın kodu 404. İzin: payment.collect. 
  ///
  /// Parameters:
  /// * [code] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [GiftVoucherSummary] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<GiftVoucherSummary>> manageLookupGiftVoucher({ 
    required String code,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/gift-vouchers/lookup';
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

    final _queryParameters = <String, dynamic>{
      r'code': code,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    GiftVoucherSummary? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<GiftVoucherSummary, GiftVoucherSummary>(rawData, 'GiftVoucherSummary', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<GiftVoucherSummary>(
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

  /// Hediye çeki sat (\&quot;1.000 ₺ al ve çeki oluştur\&quot;)
  /// HediyeCekiSat ve HediyeCekiOlustu. OMVILA para almaz; çek yalnız salonda satılır (kural 1). Kod sunucuda üretilir (8 karakter, 0/O/1/I yok, marka içinde benzersiz); expiresOn &#x3D; satış günü + validityDays (satış şubesinin yerel takvimi). Yan etkiler: GiftVoucher(Active) ve Payment(method &#x3D; paymentMethod, tutar &#x3D; amount) + GiftVoucher tahsisi (Kasa&#39;da \&quot;Hediye çeki satışı · 7K4M-Q2PX\&quot;). Satış primi yoktur. Hiçbir bildirim gönderilmez; kodu salon müşteriye kendisi verir. Doğrulama (400 validation_failed): amount GiftVoucherMinAmountMinor–GiftVoucherMaxAmountMinor arasında ve tam lira (errors.amount), validityDays GiftVoucherValidityOptionsDays içinde (errors.validityDays), paymentMethod Cash/Card/Transfer. Kapsam dışı şube veya başka markanın müşterisi 404. Para kaydettiği için Idempotency-Key ister. İzin: payment.collect (Owner, BranchManager kendi şubesinde). 
  ///
  /// Parameters:
  /// * [idempotencyKey] - İstemcinin ürettiği UUID; aynı anahtarla tekrar gelen istek ilk yanıtı alır (24 saat)
  /// * [giftVoucherSaleRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [GiftVoucherDetail] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<GiftVoucherDetail>> manageSellGiftVoucher({ 
    required String idempotencyKey,
    required GiftVoucherSaleRequest giftVoucherSaleRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/manage/gift-vouchers';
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
      _bodyData = jsonEncode(giftVoucherSaleRequest);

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

    GiftVoucherDetail? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<GiftVoucherDetail, GiftVoucherDetail>(rawData, 'GiftVoucherDetail', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<GiftVoucherDetail>(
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
