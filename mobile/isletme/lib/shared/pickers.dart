import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Saat ve tarih seçici (sistem diyalogları; testte sahte).
abstract interface class Pickers {
  /// "10:00" döner; vazgeçilirse null.
  Future<String?> time(BuildContext context, {String? initial, String? title});

  /// "2027-01-01" döner; vazgeçilirse null.
  Future<String?> date(
    BuildContext context, {
    required String initial,
    required String first,
  });
}

/// Seçiciler.
final pickersProvider = Provider<Pickers>((ref) => const MaterialPickers());

/// Material saat (24 saat) ve tarih diyalogları.
class MaterialPickers implements Pickers {
  /// Seçiciler.
  const new();

  @override
  Future<String?> time(
    BuildContext context, {
    String? initial,
    String? title,
  }) async {
    final minutes = initial == null ? 10 * 60 : parseClock(initial);
    final picked = await showTimePicker(
      context: context,
      helpText: title,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    return picked == null
        ? null
        : formatClock((picked.hour * 60 + picked.minute) % (24 * 60));
  }

  @override
  Future<String?> date(
    BuildContext context, {
    required String initial,
    required String first,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: parseLocalDate(initial),
      firstDate: parseLocalDate(first),
      lastDate: parseLocalDate(addDays(first, 730)),
    );
    return picked == null ? null : localDateOf(picked);
  }
}
