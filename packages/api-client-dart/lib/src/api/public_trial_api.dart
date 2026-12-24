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

import 'package:omvila_api/src/model/problem.dart';
import 'package:omvila_api/src/model/public_trial_offer.dart';

class PublicTrialApi {

  final Dio _dio;

  const PublicTrialApi(this._dio);

  /// Bugün kaydolana verilen deneme
  /// Tanıtım sitesi deneme süresini ve hediyesini buradan yazar (T-188). Giriş istemez. Süren kampanya varsa trialDays ve trialCredits kampanyanındır ve campaign dolar; yoksa standart deneme döner (Platform:TrialDays, Platform:TrialCredits) ve campaign null&#39;dır. Kampanyanın panel adı dönmez. Çağrı başarısız olursa site standart denemeyi gösterir. Yanıt kısa süre önbelleklenir (Cache-Control: public, max-age &#x3D; Platform:TrialOfferCacheSeconds). 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PublicTrialOffer] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PublicTrialOffer>> publicGetTrialOffer({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/public/trial-offer';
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

    PublicTrialOffer? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<PublicTrialOffer, PublicTrialOffer>(rawData, 'PublicTrialOffer', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PublicTrialOffer>(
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
