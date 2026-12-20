import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kişi bilgileri (PersonelBilgi, #489): ad soyad, cep telefonu ve takvim
/// rengi. Telefon değişince eski numaranın oturumları kapanır ve üyelik yeni
/// numaraya taşınır (T-182); davet SMS'i SMS açıksa seçilir. Kaydedince
/// sayfa kapanır ve gösterilecek mesajı döndürür; hata alanda veya
/// sayfa kapandıktan sonra gösterilir ([ApiProblem] fırlatılmaz).
class StaffInfoSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.staff, super.key});

  /// Personel (sürümüyle).
  final StaffDetail staff;

  @override
  ConsumerState<StaffInfoSheet> createState() => _StaffInfoState();
}

/// Kişi bilgileri sayfasının sonucu: kaydedildi mesajı veya API hatası.
typedef StaffInfoResult = ({String? done, ApiProblem? error});

class _StaffInfoState extends ConsumerState<StaffInfoSheet> {
  late final _name = TextEditingController(text: widget.staff.fullName);
  late final _phone = TextEditingController(
    text: switch (widget.staff.phone) {
      final p? => formatPhone(p),
      null => '',
    },
  );
  late String _color = widget.staff.calendarColor;
  bool _sendInvite = true;
  bool _submitted = false;
  bool _saving = false;
  String? _phoneTaken;

  bool get _owner => widget.staff.role == StaffDetailRoleEnum.owner;

  /// Değişen telefon (E.164); değişmediyse veya geçersizse null.
  String? get _newPhone {
    final text = _phone.text.trim();
    final e164 = text.isEmpty ? null : parseMobilePhone(text);
    return _owner || e164 == widget.staff.phone ? null : e164;
  }

  String? get _nameError =>
      _name.text.trim().length < 2 ? 'Ad soyadı girin.' : null;

  String? get _phoneError {
    final text = _phone.text.trim();
    if (_owner) {
      return null;
    }

    if (text.isEmpty) {
      return widget.staff.phone == null ? null : 'Cep telefonunu girin.';
    }

    return parseMobilePhone(text) == null
        ? 'Cep telefonu 10 haneli olmalı: 0538 274 19 05'
        : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _phoneTaken = null;
    });
    if (_nameError != null || _phoneError != null) {
      return;
    }

    final phone = _newPhone;
    final invite = phone != null && _sendInvite;
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(staffActionsProvider)
          .update(
            widget.staff,
            fullName: _name.text.trim(),
            calendarColor: _color,
            phone: phone,
            sendInvite: invite,
          );
      navigator.pop<StaffInfoResult>((
        done: invite
            ? "Kişi bilgileri kaydedildi. Davet SMS'i sıraya alındı."
            : 'Kişi bilgileri kaydedildi',
        error: null,
      ));
    } on ApiProblem catch (e) {
      if (!mounted) {
        return;
      }

      if (e.code == 'phone_already_exists' || e.errors.containsKey('phone')) {
        setState(() {
          _saving = false;
          _phoneTaken = e.code == 'phone_already_exists'
              ? errorMessage(e.code)
              : 'Cep telefonu 10 haneli olmalı: 0538 274 19 05';
        });
      } else {
        navigator.pop<StaffInfoResult>((done: null, error: e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final smsEnabled = ref.watch(channelsProvider).smsEnabled;
    final name = widget.staff.fullName.trim();
    final old = widget.staff.phone;
    final changing = _newPhone != null;
    Text hint(String text) =>
        Text(text, style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil));
    final invite = Row(
      spacing: OmvilaBosluk.bosluk2,
      children: [
        Checkbox(
          value: _sendInvite,
          semanticLabel: "Davet SMS'i gönder",
          onChanged: (v) => setState(() => _sendInvite = v ?? false),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Davet SMS'i gönder",
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
              hint('Yeni numaraya giriş bağlantısı gider'),
            ],
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          name.isEmpty ? 'Kişi bilgileri' : 'Kişi bilgileri · $name',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        LabeledField(
          label: 'Ad soyad',
          child: TextField(
            controller: _name,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              counterText: '',
              errorText: _submitted ? _nameError : null,
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        LabeledField(
          label: 'Cep telefonu',
          child: TextField(
            controller: _phone,
            enabled: !_owner,
            keyboardType: TextInputType.phone,
            onChanged: (_) => setState(() => _phoneTaken = null),
            decoration: InputDecoration(
              hintText: '05XX XXX XX XX',
              errorText: _phoneTaken ?? (_submitted ? _phoneError : null),
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk1),
        hint(
          _owner
              ? 'İşletme sahibinin numarası buradan değişmez.'
              : "OMVILA İşletme'ye bu numarayla girer",
        ),
        if (changing && old != null) ...[
          const SizedBox(height: OmvilaBosluk.bosluk4),
          Container(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            decoration: BoxDecoration(
              color: r.zeminIkincil,
              borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: OmvilaBosluk.bosluk1,
              children: [
                Text(
                  'Telefon değişiyor',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  '${formatPhone(old)} artık giriş yapamaz, açık oturumları '
                  'kapanır. $name yeni numarayla giriş yaptığında hesabı '
                  'açılır.',
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
                if (smsEnabled) ...[
                  const SizedBox(height: OmvilaBosluk.bosluk2),
                  invite,
                ],
              ],
            ),
          ),
        ] else if (changing && smsEnabled) ...[
          const SizedBox(height: OmvilaBosluk.bosluk3),
          invite,
        ],
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const SectionLabel('Takvim rengi'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        StaffColorPicker(
          value: _color,
          onChanged: (hex) => setState(() => _color = hex),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Kaydet',
          tamGenislik: true,
          yukleniyor: _saving,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}
