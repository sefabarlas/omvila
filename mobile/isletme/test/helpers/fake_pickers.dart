import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/pickers.dart';

/// Sırayla verilen saat ve tarihleri döner; kuyruk boşsa vazgeçilmiş sayılır.
class FakePickers implements Pickers {
  /// Seçilecek saatler ("10:00").
  final times = <String>[];

  /// Seçilecek tarihler ("2027-01-01").
  final dates = <String>[];

  /// Saat seçicinin başlıkları.
  final timeTitles = <String?>[];

  @override
  Future<String?> time(
    BuildContext context, {
    String? initial,
    String? title,
  }) async {
    timeTitles.add(title);
    return times.isEmpty ? null : times.removeAt(0);
  }

  @override
  Future<String?> date(
    BuildContext context, {
    required String initial,
    required String first,
  }) async => dates.isEmpty ? null : dates.removeAt(0);
}
