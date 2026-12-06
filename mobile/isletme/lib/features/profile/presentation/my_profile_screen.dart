import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/profile/data/profile_repository.dart';
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_crop_screen.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Profilim (isletme-uygulamasi/Profilim, T-160): kişinin kendi fotoğrafı,
/// adı, giriş telefonu (salt okunur) ve unvanı (yalnız `canEditTitle`).
/// Fotoğraf seçilince hemen yüklenir; ad ve unvan "Kaydet" ile If-Match.
class MyProfileScreen extends ConsumerStatefulWidget {
  /// Profilim.
  const MyProfileScreen({super.key});

  @override
  ConsumerState<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends ConsumerState<MyProfileScreen> {
  final _name = TextEditingController();
  final _title = TextEditingController();
  final _phone = TextEditingController();
  bool _filled = false;

  /// Kaydetme veya yüklemeden dönen güncel kayıt (sağlayıcı yenilenene dek).
  MyProfile? _latest;
  String? _nameError;
  String? _photoError;
  bool _saving = false;
  bool _uploading = false;

  @override
  void dispose() {
    _name.dispose();
    _title.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _fill(MyProfile profile) {
    if (_filled) {
      return;
    }

    _filled = true;
    _name.text = profile.fullName;
    _title.text = profile.title ?? '';
    _phone.text = formatPhone(profile.phone);
  }

  Future<void> _afterChange() async {
    ref.invalidate(myProfileProvider);
    await ref.read(authControllerProvider.notifier).reloadSession();
  }

  Future<void> _save(MyProfile profile) async {
    final error = personNameError(_name.text);
    if (error != null) {
      setState(() => _nameError = personNameMessage(error));
      return;
    }

    final title = _title.text.trim();
    final update = MyProfileUpdate(
      fullName: normalizePersonName(_name.text),
      // Üretilmiş istemci title'ı her istekte yazar (T-113 (3)): izin yoksa
      // güncel değer gider, unvan değişmez.
      title: profile.canEditTitle
          ? (title.isEmpty ? null : title)
          : profile.title,
    );
    setState(() {
      _nameError = null;
      _saving = true;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await ref.read(saveMyProfileProvider)(profile, update);
      if (!mounted) {
        return;
      }

      setState(() => _latest = saved);
      _name.text = saved.fullName;
      _title.text = saved.title ?? '';
      messenger.showSnackBar(const SnackBar(content: Text('Kaydedildi')));
      await _afterChange();
    } on ApiProblem catch (e) {
      if (!mounted) {
        return;
      }

      final nameCodes = e.errors['fullName'];
      final nameError = nameCodes == null || nameCodes.isEmpty
          ? null
          : PersonNameError.fromCode(nameCodes.first);
      if (nameError != null) {
        setState(() => _nameError = personNameMessage(nameError));
        return;
      }

      if (e.status == 412) {
        // Başka oturumda değişti: güncel sürüm okunur, yazılan değerler kalır.
        setState(() => _latest = null);
        ref.invalidate(myProfileProvider);
        messenger.showSnackBar(
          const SnackBar(content: Text(staleRecordMessage)),
        );
        return;
      }

      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _pickPhoto(MyProfile profile) async {
    final picked = await pickAndCropImage(context, ref, CropTarget.photo);
    if (!mounted) {
      return;
    }

    final local = picked.problem;
    if (local != null) {
      setState(() => _photoError = imageUploadMessage('Fotoğraf', local));
      return;
    }

    final image = picked.image;
    if (image == null) {
      return;
    }

    setState(() {
      _photoError = null;
      _uploading = true;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final staff = await ref.read(uploadMyPhotoProvider)(profile, image);
      if (!mounted) {
        return;
      }

      setState(
        () => _latest = profile.copyWith(
          photoUrl: staff.photoUrl,
          version: staff.version,
        ),
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Fotoğraf kaydedildi')),
      );
      await _afterChange();
    } on ApiProblem catch (e) {
      if (!mounted) {
        return;
      }

      if (e.status == 412) {
        setState(() => _latest = null);
        ref.invalidate(myProfileProvider);
      }

      setState(
        () => _photoError = imageProblemMessage('Fotoğraf', 'photo', e),
      );
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    // Sağlayıcı yenilenince sunucudaki kayıt esas alınır.
    ref.listen(myProfileProvider, (previous, next) {
      if (next.hasValue && !next.isLoading && _latest != null) {
        setState(() => _latest = null);
      }
    });
    final loaded = ref.watch(myProfileProvider);
    final profile = _latest ?? loaded.value;
    if (profile != null) {
      _fill(profile);
    }

    final List<Widget> body;
    if (profile != null) {
      body = _form(context, profile);
    } else if (loaded.hasError) {
      body = [
        LoadError(
          title: 'Profiliniz yüklenemedi',
          error: loaded.error,
          icon: LucideIcons.user,
          onRetry: () => ref.invalidate(myProfileProvider),
        ),
      ];
    } else if (loaded.isLoading) {
      body = const [Loading()];
    } else {
      // Personel kaydı yok (404): Profil başlığı buraya götürmez.
      body = [
        Text(
          'Bu hesapta personel kaydı yok.',
          style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
        ),
      ];
    }

    return Scaffold(
      backgroundColor: r.zemin,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            const ScreenTitle(title: 'Profilim', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Yalnız size ait bilgiler.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            ...body,
          ],
        ),
      ),
      bottomNavigationBar: profile == null
          ? null
          : SafeArea(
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
                  onPressed: _saving || _uploading
                      ? null
                      : () => _save(profile),
                ),
              ),
            ),
    );
  }

  List<Widget> _form(BuildContext context, MyProfile profile) {
    final r = context.omvilaRenkler;
    final photoError = _photoError;
    final nameError = _nameError;
    Widget helper(String text) => Padding(
      padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk2),
      child: Text(
        text,
        style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
      ),
    );

    return [
      Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PhotoAvatar(
              name: profile.fullName,
              photoUrl: profile.photoUrl,
              size: 104,
            ),
            const Positioned(
              right: -2,
              bottom: -2,
              child: CameraBadge(size: 38),
            ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      Center(
        child: OmvilaButon(
          etiket: 'Fotoğraf yükle',
          ikon: LucideIcons.camera,
          tur: OmvilaButonTuru.ikincil,
          yukleniyor: _uploading,
          onPressed: _uploading || _saving ? null : () => _pickPhoto(profile),
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      Text(
        'PNG veya JPG · en az 400 × 400 piksel · en fazla 2 MB. Takvimde, '
        'rezervasyon sayfasında ve uygulamada görünür.',
        textAlign: TextAlign.center,
        style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
      ),
      if (photoError != null) ...[
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Semantics(
          liveRegion: true,
          child: Text(
            photoError,
            textAlign: TextAlign.center,
            style: OmvilaYazi.aciklama.copyWith(color: r.hata),
          ),
        ),
      ],
      const SizedBox(height: OmvilaBosluk.bosluk5),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              label: 'Adınız soyadınız',
              child: TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                maxLength: personNameMaxLength,
                buildCounter: _noCounter,
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  }
                },
                decoration: InputDecoration(
                  errorText: nameError,
                  errorMaxLines: 3,
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Cep telefonu',
              child: TextField(
                controller: _phone,
                readOnly: true,
                enableInteractiveSelection: false,
              ),
            ),
            helper('Giriş numaranız; buradan değişmez'),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Unvan',
              child: TextField(
                controller: _title,
                readOnly: !profile.canEditTitle,
                enableInteractiveSelection: profile.canEditTitle,
                maxLength: 60,
                buildCounter: _noCounter,
              ),
            ),
            if (!profile.canEditTitle) helper('Personel rolünde salt okunur'),
          ],
        ),
      ),
    ];
  }
}

Widget? _noCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) => null;

/// Fotoğraflı avatar (Profilim): fotoğraf yoksa veya yüklenemezse nötr
/// zeminde marka renginde baş harfler.
class PhotoAvatar extends StatelessWidget {
  /// Avatar.
  const PhotoAvatar({
    required this.name,
    required this.photoUrl,
    required this.size,
    super.key,
  });

  /// Ad.
  final String name;

  /// `photoUrl`.
  final String? photoUrl;

  /// Çap.
  final double size;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final url = photoUrl;
    final initialsText = Center(
      child: Text(
        initials(name),
        maxLines: 1,
        style: OmvilaYazi.buyukBaslik.copyWith(color: r.metinMarka),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: r.zeminIkincil,
          shape: BoxShape.circle,
        ),
        child: url == null || url.isEmpty
            ? initialsText
            : Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, sync) =>
                    frame == null && !sync ? initialsText : child,
                errorBuilder: (context, error, stack) => initialsText,
              ),
      ),
    );
  }
}

/// Avatarın sağ altındaki kamera rozeti (Profil, Profilim).
class CameraBadge extends StatelessWidget {
  /// Rozet.
  const CameraBadge({this.size = 22, super.key});

  /// Çap.
  final double size;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: r.zeminYukseltilmis,
          shape: BoxShape.circle,
          border: Border.all(color: r.cizgi),
          boxShadow: context.omvilaGolgeler.golgeSm,
        ),
        child: Icon(LucideIcons.camera, size: size * 0.48, color: r.metin),
      ),
    );
  }
}
