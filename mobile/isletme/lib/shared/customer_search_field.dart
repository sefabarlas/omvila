import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kayıtlı müşteri araması (ad veya telefon, en az 2 harf); sonuca
/// dokununca [onPicked] (BeklemeEkle, PaketSat).
class CustomerSearchField extends ConsumerStatefulWidget {
  /// Arama.
  const new({required this.onPicked, super.key});

  /// Seçilen müşteri.
  final ValueChanged<CustomerSummary> onPicked;

  @override
  ConsumerState<CustomerSearchField> createState() =>
      _CustomerSearchFieldState();
}

class _CustomerSearchFieldState extends ConsumerState<CustomerSearchField> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _query = text.trim());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final results = _query.length < 2
        ? null
        : ref.watch(customerSearchProvider(_query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: _onSearch,
          decoration: const InputDecoration(
            hintText: 'Ad veya telefonla arayın',
            prefixIcon: Icon(LucideIcons.search, size: 20),
          ),
        ),
        if (results != null)
          switch (results) {
            AsyncData(:final value) when value.isEmpty => Padding(
              padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk2),
              child: Text(
                'Bu aramayla müşteri bulunamadı.',
                style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
              ),
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final c in value)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: InitialsAvatar(name: c.fullName, size: 32),
                    title: Text(c.fullName),
                    onTap: () {
                      _search.clear();
                      setState(() => _query = '');
                      widget.onPicked(c);
                    },
                  ),
              ],
            ),
            AsyncError(:final error) => Padding(
              padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk2),
              child: Text(
                errorMessage(error is ApiProblem ? error.code : null),
                style: OmvilaYazi.ikincil.copyWith(color: r.hata),
              ),
            ),
            _ => const Loading(),
          },
      ],
    );
  }
}
