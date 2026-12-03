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
import 'package:omvila_api/src/model/public_launch_notification_create.dart';

class PublicLaunchApi {

  final Dio _dio;

  const PublicLaunchApi(this._dio);

  /// Açılışta haber al (\&quot;Haber al\&quot;)
  /// \&quot;Yakında yayında\&quot; ekranının formu (design/ekranlar/tanitim-sitesi/Yakinda.png). Giriş istemez. Adres kırpılıp küçük harfe çevrilerek saklanır. Aynı adres yeniden gelirse yeni kayıt açılmaz ve yanıt yine 204&#39;tür: adresin kayıtlı olup olmadığı belli edilmez. consent true olmalıdır (\&quot;OMVILA&#39;nın açılış duyurusunu e-postayla almak istiyorum.\&quot;); değilse 400 validation_failed (consent required). Biçim hatası 400 validation_failed (email invalid_format / too_long, consentVersion invalid_format). İstemci IP&#39;si başına hız sınırı: 429 rate_limited. Onayın ispatı için onay anı, consentVersion ve istek IP&#39;si saklanır (KVKK, 6563); ilk onay kaydı korunur. Adres yalnız açılış duyurusu için kullanılır; günlüğe yazılmaz (docs/acik-sorular.md T-153). 
  ///
  /// Parameters:
  /// * [idempotencyKey] - İstemcinin ürettiği UUID; aynı anahtarla tekrar gelen istek ilk yanıtı alır (24 saat)
  /// * [publicLaunchNotificationCreate] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> publicCreateLaunchNotification({ 
    required String idempotencyKey,
    required PublicLaunchNotificationCreate publicLaunchNotificationCreate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/public/launch-notifications';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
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
      _bodyData = jsonEncode(publicLaunchNotificationCreate);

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

    return _response;
  }

}
