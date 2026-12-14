import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/setup/data/rules_repository.dart';
import 'package:omvila_isletme/features/setup/data/share_images.dart';
import 'package:omvila_isletme/features/setup/presentation/gallery_card.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Bağlantı adı kuralı metni.
const slugMessage = 'Küçük harf, rakam ve tire kullanın; 3–60 karakter.';

/// Rezervasyon sayfası (RezervasyonSayfasi): bağlantı (paylaş, kopyala),
/// görünüm ve müşteriye not.
class BookingPageScreen extends ConsumerWidget {
  /// Ekran.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookingPageProvider);
    final settings = async.value;
    if (settings != null) {
      return _PageForm(key: ValueKey(settings.version), settings: settings);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          children: [
            const ScreenTitle(title: 'Rezervasyon sayfası', showBack: true),
            if (async.hasError)
              LoadError(
                title: 'Ayarlar yüklenemedi',
                error: async.error,
                icon: LucideIcons.link,
                onRetry: () => ref.invalidate(bookingPageProvider),
              )
            else
              const Loading(),
          ],
        ),
      ),
    );
  }
}

class _PageForm extends ConsumerStatefulWidget {
  const new({required this.settings, super.key});

  final BookingPageSettings settings;

  @override
  ConsumerState<_PageForm> createState() => _PageFormState();
}

class _PageFormState extends ConsumerState<_PageForm> {
  late final BookingPageSettings s = widget.settings;
  late final _slug = TextEditingController(text: s.slug);
  late final _note = TextEditingController(text: s.preAppointmentNote ?? '');
  late String _cover = s.coverColor.value;
  late bool _reviews = s.showReviews;
  late bool _prices = s.showPrices;
  String? _slugError;
  bool _saving = false;
  bool _imageBusy = false;

  @override
  void dispose() {
    _slug.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    await SharePlus.instance.share(ShareParams(uri: Uri.parse(s.url)));
    await ref.read(onboardingActionsProvider).bookingLinkShared();
  }

  /// QR kartı veya hikâye görselini çizip sistem paylaşımıyla gönderir
  /// (panelde indirilir; olay aynı).
  Future<void> _shareImage({required bool story}) async {
    final session = ref.read(authControllerProvider).value;
    if (session == null || _imageBusy) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final url = s.url;
    final brand = session.brand.name;
    setState(() => _imageBusy = true);
    try {
      final png = story
          ? await renderStoryImage(
              url,
              brand,
              branch: session.branches.length == 1
                  ? session.branches.single.name
                  : null,
            )
          : await renderQrCard(url, brand);
      await ref.read(shareImageProvider)(
        png,
        story ? storyFileName(url) : qrCardFileName(url),
      );
      await ref
          .read(onboardingActionsProvider)
          .record(
            story
                ? ManageRecordOnboardingEventRequestEventEnum
                      .storyImageDownloaded
                : ManageRecordOnboardingEventRequestEventEnum.qrDownloaded,
          );
    } on Object {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            story ? 'Hikâye görseli hazırlanamadı' : 'QR kartı hazırlanamadı',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _imageBusy = false);
      }
    }
  }

  Future<void> _copy() async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: s.url));
    messenger.showSnackBar(
      const SnackBar(content: Text('Bağlantı kopyalandı')),
    );
    await ref.read(onboardingActionsProvider).bookingLinkShared();
  }

  Future<void> _save() async {
    final slug = _slug.text.trim();
    if (!slugPattern.hasMatch(slug)) {
      setState(() => _slugError = slugMessage);
      return;
    }

    final note = _note.text.trim();
    setState(() {
      _slugError = null;
      _saving = true;
    });
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(rulesActionsProvider)
          .saveBookingPage(
            s,
            BookingPageSettingsUpdate(
              slug: slug,
              coverColor: BookingPageSettingsUpdateCoverColorEnum.values
                  .firstWhere((c) => c.value == _cover),
              showReviews: _reviews,
              showPrices: _prices,
              preAppointmentNote: note.isEmpty ? null : note,
            ),
          );
      router.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Kaydedildi')));
    } on ApiProblem catch (e) {
      if (e.code == 'slug_unavailable' || e.errors.containsKey('slug')) {
        if (mounted) {
          setState(
            () => _slugError = e.code == 'slug_unavailable'
                ? errorMessage(e.code)
                : slugMessage,
          );
        }
      } else {
        if (e.status == 412) {
          ref.invalidate(bookingPageProvider);
        }

        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e.status == 412 ? staleRecordMessage : errorMessage(e.code),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            const ScreenTitle(title: 'Rezervasyon sayfası', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Müşteriniz bu bağlantıdan üye olmadan randevu alır.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            _LinkCard(
              url: s.url,
              onShare: _share,
              onCopy: _copy,
              onQr: _imageBusy ? null : () => _shareImage(story: false),
              onStory: _imageBusy ? null : () => _shareImage(story: true),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Galeri'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            const GalleryCard(),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Görünüm'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            RowsCard(
              rows: [
                Padding(
                  padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
                  child: LabeledField(
                    label: 'Bağlantı adı',
                    child: TextField(
                      controller: _slug,
                      maxLength: 60,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType: TextInputType.url,
                      inputFormatters: [_LowerCase()],
                      decoration: InputDecoration(
                        counterText: '',
                        helperText:
                            'Değiştirirseniz eski bağlantı 30 gün '
                            'yönlendirilir',
                        helperMaxLines: 2,
                        errorText: _slugError,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                ),
                _CoverRow(
                  value: _cover,
                  onChanged: (v) => setState(() => _cover = v),
                ),
                SwitchRow(
                  title: 'Değerlendirmeleri göster',
                  subtitle: 'Ortalama puan ve son yorumlar',
                  value: _reviews,
                  onChanged: (v) => setState(() => _reviews = v),
                ),
                SwitchRow(
                  title: 'Fiyatları göster',
                  subtitle: 'Kapalıysa "fiyat salonda" yazar',
                  value: _prices,
                  onChanged: (v) => setState(() => _prices = v),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Randevu öncesi bilgi'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            SurfaceCard(
              child: LabeledField(
                label: 'Müşteriye not',
                child: TextField(
                  controller: _note,
                  maxLength: 200,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText:
                        'Randevunuzdan 10 dakika önce gelmenizi rica ederiz.',
                    helperText: ref.watch(channelsProvider).smsEnabled
                        ? "Onay ekranında ve onay SMS'inde gösterilir"
                        : 'Onay ekranında gösterilir',
                    helperMaxLines: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            Text(
              'Sitenize randevu butonu salon panelinden eklenir.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
          ],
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
            etiket: 'Kaydet',
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }
}

/// Bağlantı kartı: adres, ipucu, Paylaş ve Kopyala.
class _LinkCard extends StatelessWidget {
  const new({
    required this.url,
    required this.onShare,
    required this.onCopy,
    required this.onQr,
    required this.onStory,
  });

  final String url;
  final VoidCallback onShare;
  final VoidCallback onCopy;
  final VoidCallback? onQr;
  final VoidCallback? onStory;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    Widget action(String label, IconData icon, VoidCallback? onTap) => Expanded(
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: r.zeminIkincil,
          foregroundColor: r.metin,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: OmvilaBosluk.bosluk3),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
      decoration: BoxDecoration(
        color: r.blokMarka,
        borderRadius: BorderRadius.circular(OmvilaKose.koseXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk4,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: OmvilaBosluk.bosluk3,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: r.metinTers.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
                ),
                child: Icon(LucideIcons.link, size: 20, color: r.metinTers),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayUrl(url),
                      style: OmvilaYazi.baslik3.copyWith(color: r.metinTers),
                    ),
                    Text(
                      'Instagram profilinize ve Google İşletme kaydınıza '
                      'ekleyin',
                      style: OmvilaYazi.ikincil.copyWith(
                        color: r.metinTers.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              action('Paylaş', LucideIcons.share2, onShare),
              action('Kopyala', LucideIcons.copy, onCopy),
            ],
          ),
          Row(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              action('QR kartı', LucideIcons.qrCode, onQr),
              action('Hikâye görseli', LucideIcons.smartphone, onStory),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kapak rengi seçimi (petrol, mercan, kum).
class _CoverRow extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final colors = [
      ('petrol', 'Petrol', r.kapakPetrol),
      ('mercan', 'Mercan', r.kapakMercan),
      ('kum', 'Kum', r.kapakKum),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kapak rengi',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  'Salon başlığının zemini',
                  style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          for (final (key, label, color) in colors)
            Semantics(
              button: true,
              selected: key == value,
              label: '$label kapak',
              excludeSemantics: true,
              child: InkResponse(
                onTap: () => onChanged(key),
                radius: 24,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: key == value ? r.metin : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bağlantı adını küçük harfe çevirir (Türkçe büyük harfler dahil değil;
/// sözleşme yalnız a–z kabul eder).
class _LowerCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toLowerCase());
}
