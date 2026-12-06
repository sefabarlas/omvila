import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/profile/data/profile_repository.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_crop_screen.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_isletme/shared/tema_tercihi_controller.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Ayarlar (Ayarlar): Profil'deki ayarlar ikonu açar. Bildirim ayarlarına
/// geçiş, işletme logosu (yalnız `settings.manage`; T-159, T-160) ve bu
/// telefondaki tema tercihi (Açık / Koyu / Sistem).
class SettingsScreen extends ConsumerWidget {
  /// Ayarlar.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final tema =
        ref.watch(temaTercihiProvider).value ?? OmvilaTemaTercihi.sistem;
    final session = ref.watch(authControllerProvider).value;
    return Scaffold(
      backgroundColor: r.zemin,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk8,
          ),
          children: [
            const ScreenTitle(title: 'Ayarlar', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Uygulama ve işletme ayarları.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(
                vertical: OmvilaBosluk.bosluk1,
              ),
              child: InkWell(
                onTap: () => context.push(Routes.notificationSettings),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OmvilaBosluk.bosluk4,
                    vertical: OmvilaBosluk.bosluk3,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: r.zeminIkincil,
                          borderRadius: BorderRadius.circular(
                            OmvilaKose.koseSm,
                          ),
                        ),
                        child: Icon(LucideIcons.bell, size: 18, color: r.metin),
                      ),
                      const SizedBox(width: OmvilaBosluk.bosluk3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bildirim ayarları',
                              style: OmvilaYazi.govdeGuclu.copyWith(
                                color: r.metin,
                              ),
                            ),
                            Text(
                              'Telefonunuza gelen bildirimler',
                              style: OmvilaYazi.aciklama.copyWith(
                                color: r.metinIkincil,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(LucideIcons.chevronRight, size: 18, color: r.metin),
                    ],
                  ),
                ),
              ),
            ),
            if (session != null && session.can('settings.manage')) ...[
              const SizedBox(height: OmvilaBosluk.bosluk5),
              const SectionHeader('İşletme'),
              const SizedBox(height: OmvilaBosluk.bosluk2),
              _BrandLogoCard(
                brandName: session.brand.name,
                logoUrl: session.brand.logoUrl,
              ),
            ],
            const SizedBox(height: OmvilaBosluk.bosluk5),
            const SectionHeader('Tema'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            SurfaceCard(
              child: OmvilaTemaSecici(
                secili: tema,
                onSecildi: (t) => ref.read(temaTercihiProvider.notifier).sec(t),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// İşletme logosu (Ayarlar › İşletme): önizleme (yoksa marka baş harfleri).
/// Logo yokken yalnız "Logo yükle"; varken "Logoyu değiştir" ve "Kaldır"
/// (T-159 (4); tasarımda onay diyaloğu yok). Seçilen dosya hemen yüklenir.
class _BrandLogoCard extends ConsumerStatefulWidget {
  const _BrandLogoCard({required this.brandName, required this.logoUrl});

  final String brandName;
  final String? logoUrl;

  @override
  ConsumerState<_BrandLogoCard> createState() => _BrandLogoCardState();
}

class _BrandLogoCardState extends ConsumerState<_BrandLogoCard> {
  bool _uploading = false;
  bool _removing = false;
  String? _error;

  /// Yükleme veya kaldırmadan dönen adres (oturum yenilenene dek); `null`
  /// ise oturumdaki adres geçerli.
  ({String? url})? _changed;

  @override
  void didUpdateWidget(_BrandLogoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Oturum yenilenince sunucudaki adres esas alınır.
    if (oldWidget.logoUrl != widget.logoUrl) {
      _changed = null;
    }
  }

  Future<void> _remove() async {
    setState(() {
      _error = null;
      _removing = true;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final brand = await ref.read(deleteBrandLogoProvider)();
      if (!mounted) {
        return;
      }

      setState(() => _changed = (url: brand.logoUrl));
      messenger.showSnackBar(const SnackBar(content: Text('Logo kaldırıldı')));
      await ref.read(authControllerProvider.notifier).reloadSession();
    } on ApiProblem catch (e) {
      if (mounted) {
        setState(() => _error = imageProblemMessage('Logo', 'logo', e));
      }
    } finally {
      if (mounted) {
        setState(() => _removing = false);
      }
    }
  }

  Future<void> _upload() async {
    final picked = await pickAndCropImage(context, ref, CropTarget.logo);
    if (!mounted) {
      return;
    }

    final local = picked.problem;
    if (local != null) {
      setState(() => _error = imageUploadMessage('Logo', local));
      return;
    }

    final image = picked.image;
    if (image == null) {
      return;
    }

    setState(() {
      _error = null;
      _uploading = true;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final brand = await ref.read(uploadBrandLogoProvider)(image);
      if (!mounted) {
        return;
      }

      setState(() => _changed = (url: brand.logoUrl));
      messenger.showSnackBar(const SnackBar(content: Text('Logo kaydedildi')));
      await ref.read(authControllerProvider.notifier).reloadSession();
    } on ApiProblem catch (e) {
      if (mounted) {
        setState(() => _error = imageProblemMessage('Logo', 'logo', e));
      }
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final changed = _changed;
    final url = changed == null ? widget.logoUrl : changed.url;
    final hasLogo = url != null && url.isNotEmpty;
    final busy = _uploading || _removing;
    final error = _error;
    final initialsText = Center(
      child: Text(
        initials(widget.brandName),
        maxLines: 1,
        style: OmvilaYazi.baslik3.copyWith(
          color: r.metinMarka,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 52,
                  height: 52,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: r.zeminIkincil,
                    borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
                    border: Border.all(color: r.cizgi),
                  ),
                  child: !hasLogo
                      ? initialsText
                      : Image.network(
                          url,
                          fit: BoxFit.cover,
                          frameBuilder: (context, child, frame, sync) =>
                              frame == null && !sync ? initialsText : child,
                          errorBuilder: (context, error, stack) => initialsText,
                        ),
                ),
              ),
              const SizedBox(width: OmvilaBosluk.bosluk3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'İşletme logosu',
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    Text(
                      'Rezervasyon sayfasında ve müşteri uygulamasında görünür',
                      style: OmvilaYazi.aciklama.copyWith(
                        color: r.metinIkincil,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          if (hasLogo)
            Row(
              children: [
                Expanded(
                  child: OmvilaButon(
                    etiket: 'Logoyu değiştir',
                    ikon: LucideIcons.upload,
                    tur: OmvilaButonTuru.ikincil,
                    tamGenislik: true,
                    yukleniyor: _uploading,
                    onPressed: busy ? null : _upload,
                  ),
                ),
                const SizedBox(width: OmvilaBosluk.bosluk2),
                OmvilaButon(
                  etiket: 'Kaldır',
                  ikon: LucideIcons.trash2,
                  tur: OmvilaButonTuru.hayalet,
                  yukleniyor: _removing,
                  onPressed: busy ? null : _remove,
                ),
              ],
            )
          else
            OmvilaButon(
              etiket: 'Logo yükle',
              tur: OmvilaButonTuru.ikincil,
              tamGenislik: true,
              yukleniyor: _uploading,
              onPressed: busy ? null : _upload,
            ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          Text(
            hasLogo
                ? 'PNG veya JPG · en az 400 × 400 piksel · en fazla 2 MB. '
                      'Logo yokken baş harfler ve yalnız Logo yükle görünür.'
                : 'PNG veya JPG · en az 400 × 400 piksel · en fazla 2 MB.',
            style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
          ),
          if (error != null) ...[
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: OmvilaYazi.aciklama.copyWith(color: r.hata),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
