import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/gift_vouchers/data/gift_voucher_repository.dart';
import 'package:omvila_isletme/features/gift_vouchers/presentation/gift_voucher_sell_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Hediye çekleri (HediyeCekleri, Dilim 10): aktif çek ve bakiye, süresi
/// yaklaşan, kod araması, durum süzgeci ve liste. İzin: `payment.collect`.
class GiftVouchersScreen extends ConsumerStatefulWidget {
  /// Hediye çekleri.
  const new({super.key});

  @override
  ConsumerState<GiftVouchersScreen> createState() => _GiftVouchersState();
}

class _GiftVouchersState extends ConsumerState<GiftVouchersScreen> {
  GiftVoucherFilter _filter = GiftVoucherFilter.active;
  String _q = '';
  String _text = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _text = text.trim();
          _q = codeQuery(text);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).value;
    final branch = ref.watch(currentBranchProvider);
    if (session == null || branch == null) {
      return const SizedBox.shrink();
    }

    final query = (filter: _filter, q: _q);
    final async = ref.watch(giftVouchersProvider(query));
    final page = async.value;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(giftVouchersProvider(query).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              ScreenTitle(
                title: 'Hediye çekleri',
                eyebrow: '${branch.name} · bütün şubelerde geçerli',
                showBack: true,
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (page != null)
                ..._content(context, page)
              else if (async.hasError)
                LoadError(
                  title: 'Hediye çekleri yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.gift,
                  onRetry: () => ref.invalidate(giftVouchersProvider(query)),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4,
          ),
          child: OmvilaButon(
            etiket: 'Hediye çeki sat',
            ikon: LucideIcons.plus,
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GiftVoucherSellScreen(branch: branch),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, GiftVoucherPage page) {
    final r = context.omvilaRenkler;
    final s = page.summary;
    final never =
        page.items.isEmpty &&
        _q.isEmpty &&
        _filter == GiftVoucherFilter.active &&
        s.activeCount == 0 &&
        s.soldThisMonthCount == 0;
    if (never) {
      return [
        const SurfaceCard(
          padding: EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.gift,
            baslik: 'Henüz hediye çeki yok',
            aciklama:
                'Hediye çekini salonda satarsınız, tahsilat bugünkü kasaya '
                'yazılır. Müşteri kodu randevusunun ödemesinde verir; çek '
                'online satılmaz ve kullanılmaz.',
          ),
        ),
      ];
    }

    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.marka,
                ustEtiket: 'Aktif çek',
                deger: '${s.activeCount}',
                aciklama: 'bakiye ${formatMoney(s.activeBalance.amountMinor)}',
              ),
            ),
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.kum,
                ustEtiket: 'Süresi yaklaşan',
                deger: '${s.expiringSoonCount}',
                aciklama: '$giftVoucherExpiringSoonDays gün içinde bitiyor',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      TextField(
        onChanged: _onSearch,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(
          hintText: 'Kod ara',
          prefixIcon: Icon(LucideIcons.search, size: 20),
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: OmvilaBosluk.bosluk2,
          children: [
            for (final f in GiftVoucherFilter.values)
              SelectChip(
                label: f.label,
                selected: _filter == f,
                onTap: () => setState(() => _filter = f),
              ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      if (page.items.isEmpty)
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.gift,
            ikonTonu: BosDurumIkonTonu.notr,
            baslik: _q.isEmpty
                ? 'Bu süzgeçte çek yok'
                : '"$_text" koduyla çek yok',
            aciklama:
                'Satılan çekler, kalan bakiye ve son günleriyle burada '
                'görünür.',
          ),
        )
      else
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, v) in page.items.indexed) ...[
                if (i > 0) Divider(height: 1, color: r.cizgi),
                _VoucherRow(voucher: v, today: today),
              ],
            ],
          ),
        ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      Text(
        'Çek salonda satılır ve yalnız randevu ödemesinde kullanılır; online '
        'satılmaz.',
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
    ];
  }
}

String _statusLabel(GiftVoucherStatus s) => switch (s) {
  GiftVoucherStatus.redeemed => 'Kullanıldı',
  GiftVoucherStatus.expired => 'Süresi doldu',
  GiftVoucherStatus.cancelled => 'İptal',
  _ => 'Aktif',
};

class _VoucherRow extends StatelessWidget {
  const new({required this.voucher, required this.today});

  final GiftVoucherSummary voucher;
  final String today;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final v = voucher;
    final soon = isExpiringSoon(v, today);
    final secondary = OmvilaYazi.ikincil.copyWith(color: r.metinIkincil);
    final end = v.status == GiftVoucherStatus.active
        ? 'son gün ${shortDateWithYear(localDateOf(v.expiresOn))}'
        : _statusLabel(v.status);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.displayCode,
                  style: OmvilaYazi.govdeGuclu.copyWith(
                    color: r.metin,
                    letterSpacing: 1,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${v.purchaser?.fullName ?? 'Alıcı yok'} · ',
                      ),
                      TextSpan(
                        text: end,
                        style: soon
                            ? OmvilaYazi.ikincil.copyWith(
                                color: r.uyari,
                                fontWeight: FontWeight.w700,
                              )
                            : null,
                      ),
                    ],
                  ),
                  style: secondary,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(v.balance.amountMinor),
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
              Text(
                '${formatMoney(v.amount.amountMinor)} üzerinden',
                style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
