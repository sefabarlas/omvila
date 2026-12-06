import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Galeriden seçilen görsel (Profilim fotoğrafı, işletme logosu; T-159,
/// T-160). İçerik günlüğe yazılmaz.
class PickedImage {
  /// Görsel.
  const PickedImage({required this.bytes, required this.name});

  /// Dosya içeriği.
  final Uint8List bytes;

  /// Dosya adı ("IMG_0001.jpg").
  final String name;
}

/// Sözleşme sınırları (manageUploadStaffPhoto, manageUploadBrandLogo;
/// guvenlik-kvkk.md § Dosya yükleme). Sunucu yine denetler.
abstract final class ImageUploadLimits {
  /// "en fazla 2 MB".
  static const int maxBytes = 2 * 1024 * 1024;

  /// "en az 400 × 400 piksel".
  static const minSide = 400;

  /// Sunucunun küçülttüğü uzun kenar; kırpılan çıktı da bundan büyük olmaz.
  static const maxSide = 1024;

  /// Seçicinin küçülttüğü uzun kenar: kırpma için kaynak çözünürlüğü
  /// (yakınlaştırılan bölge 400'ün altına daha geç iner), bellekte en fazla
  /// 2048 × 2048 çözülür.
  static const pickMaxSide = 2048;
}

/// Galeriden görsel seçer; vazgeçilirse `null`. image_picker ile sistem
/// seçicisi (iOS PHPicker, Android fotoğraf seçici). Uzun kenar
/// [ImageUploadLimits.pickMaxSide]'a küçültülür; kare kırpma sayfası çıktıyı
/// 1024'e indirir. Meta veri istenmez (iOS'ta izin gerekmez).
typedef ImagePickerService = Future<PickedImage?> Function();

Future<PickedImage?> _pickFromGallery() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: ImageUploadLimits.pickMaxSide.toDouble(),
    maxHeight: ImageUploadLimits.pickMaxSide.toDouble(),
    imageQuality: 95,
    requestFullMetadata: false,
  );
  if (file == null) {
    return null;
  }

  return PickedImage(bytes: await file.readAsBytes(), name: file.name);
}

/// Görsel seçici (testte sahte).
final imagePickerProvider = Provider<ImagePickerService>(
  (ref) => _pickFromGallery,
);

/// Görsel biçimi (içerikten; sunucu da içerikten anlar).
enum ImageKind {
  /// PNG.
  png,

  /// JPG.
  jpeg,
}

/// Dosyanın imzasından biçim; PNG veya JPG değilse `null`.
ImageKind? imageKindOf(Uint8List bytes) {
  const png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  if (bytes.length >= png.length &&
      [
        for (var i = 0; i < png.length; i++) bytes[i] == png[i],
      ].every((b) => b)) {
    return ImageKind.png;
  }

  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return ImageKind.jpeg;
  }

  return null;
}

/// Yüklemeden önce istemcide denetim: `invalid_format` veya `too_large`
/// (sunucunun `errors.photo` / `errors.logo` kodları); uygunsa `null`.
String? localImageProblem(PickedImage image) {
  if (imageKindOf(image.bytes) == null) {
    return 'invalid_format';
  }

  return image.bytes.length > ImageUploadLimits.maxBytes ? 'too_large' : null;
}

/// Çok parçalı form alanı.
MultipartFile multipartImage(PickedImage image) {
  final kind = imageKindOf(image.bytes);
  final base = image.name.contains('.')
      ? image.name.substring(0, image.name.lastIndexOf('.'))
      : image.name;
  return MultipartFile.fromBytes(
    image.bytes,
    filename:
        '${base.isEmpty ? 'image' : base}'
        '.${kind == ImageKind.png ? 'png' : 'jpg'}',
    contentType: DioMediaType('image', kind == ImageKind.png ? 'png' : 'jpeg'),
  );
}

/// Yükleme hatasının metni; [subject] "Fotoğraf" veya "Logo".
String imageUploadMessage(String subject, String code) => switch (code) {
  'invalid_format' => '$subject PNG veya JPG olmalı.',
  'too_large' => '$subject en fazla 2 MB olabilir.',
  'too_small' => '$subject en az 400 × 400 piksel olmalı.',
  'required' => '$subject seçin.',
  _ => errorMessage(code),
};

/// 412: kayıt başka oturumda değişti.
const staleRecordMessage = 'Kayıt başka bir oturumda değişti. Tekrar deneyin.';

/// Sunucu hatasından metin: [field] alan hatası (`photo`, `logo`) varsa onun
/// metni, 412'de [staleRecordMessage], diğerlerinde kodun metni.
String imageProblemMessage(String subject, String field, ApiProblem e) {
  if (e.status == 412) {
    return staleRecordMessage;
  }

  final codes = e.errors[field];
  if (codes != null && codes.isNotEmpty) {
    return imageUploadMessage(subject, codes.first);
  }

  return errorMessage(e.code);
}
