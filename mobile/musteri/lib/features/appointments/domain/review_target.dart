import 'package:flutter/foundation.dart';

/// Değerlendirilecek randevu (Degerlendir): uygulama içinden randevu
/// kimliğiyle (`meCreateReview`) veya değerlendirme bağlantısından
/// (`/d/{code}`, `publicCreateReview`) açılır.
@immutable
class ReviewTarget {
  /// Hedef; [appointmentId] veya [accessCode] dolu.
  const ReviewTarget({
    required this.brandName,
    required this.serviceNames,
    required this.startUtc,
    required this.timeZone,
    this.brandLogoUrl,
    this.appointmentId,
    this.accessCode,
    this.staffName,
    this.staffPhotoUrl,
    this.displayName,
    this.existingRating,
    this.existingComment,
  });

  /// Randevu kimliği (uygulama içi).
  final String? appointmentId;

  /// Değerlendirme bağlantısının kodu.
  final String? accessCode;

  /// "Kuaför Defne".
  final String brandName;

  /// Salon logosu (T-159); yoksa baş harfler.
  final String? brandLogoUrl;

  /// "Boya ve fön".
  final List<String> serviceNames;

  /// "Defne Kaya"; personelsiz randevuda null.
  final String? staffName;

  /// Personel fotoğrafı (T-160); yalnız değerlendirme bağlantısında gelir.
  final String? staffPhotoUrl;

  /// Randevu başlangıcı.
  final DateTime startUtc;

  /// Şubenin saat dilimi.
  final String timeZone;

  /// Yorumda görünen ad ("Merve Y.").
  final String? displayName;

  /// Gönderilmiş puan; değerlendirilmemişse null.
  final int? existingRating;

  /// Gönderilmiş yorum.
  final String? existingComment;

  /// Daha önce değerlendirilmiş.
  bool get alreadyReviewed => existingRating != null;
}
