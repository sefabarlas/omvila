import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/theme/omvila_theme.dart';

/// Doğrulama kodu girişi (components/OtpInput): tek gizli metin alanı ve hane
/// kutuları. SMS'le gelen kod iOS'ta `AutofillHints.oneTimeCode` ile otomatik
/// doldurulur; WhatsApp'tan gelen kod alana uzun basıp yapıştırılır. Kod
/// tamamlanınca [onTamamlandi] çağrılır. Hata metni ve yeniden gönderme
/// ekranındır; [hatali] yalnız kutuları hata rengine boyar.
class OtpGirisi extends StatefulWidget {
  /// Kod girişi.
  const new({
    this.uzunluk = 6,
    this.onTamamlandi,
    this.onDegisti,
    this.hatali = false,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.semanticsLabel = 'Doğrulama kodu',
    super.key,
  });

  /// Hane sayısı.
  final int uzunluk;

  /// Bütün haneler girildi.
  final ValueChanged<String>? onTamamlandi;

  /// Her değişiklikte.
  final ValueChanged<String>? onDegisti;

  /// Kod hatalı: kutular `hata` rengiyle çizilir.
  final bool hatali;

  /// Dışarıdan değer okuma/temizleme için.
  final TextEditingController? controller;

  /// Odak (ör. hata sonrası yeniden odaklama).
  final FocusNode? focusNode;

  /// Ekran açılınca klavye açılsın.
  final bool autofocus;

  /// Ekran okuyucu etiketi.
  final String semanticsLabel;

  @override
  State<OtpGirisi> createState() => _OtpGirisiState();
}

class _OtpGirisiState extends State<OtpGirisi> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _focusNode.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(OtpGirisi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(
        _onControllerChanged,
      );
      _controller.addListener(_onControllerChanged);
    }

    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _focusNode.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  /// Metin görünmediği için imleç hep sondadır: dokunma ve uzun basma, sonraki
  /// hanenin araya girmesine veya yazılanın silinmesine yol açmaz.
  void _onControllerChanged() {
    final end = TextSelection.collapsed(offset: _controller.text.length);
    final selection = _controller.selection;
    if (selection.isValid &&
        (!selection.isCollapsed || selection.baseOffset != end.baseOffset)) {
      _controller.selection = end;
    }

    _rebuild();
  }

  void _onChanged(String value) {
    widget.onDegisti?.call(value);
    if (value.length == widget.uzunluk) {
      widget.onTamamlandi?.call(value);
    }
  }

  /// Sistemin düzenleme menüsü, yalnız yapıştırma ile. iOS 16+ kendi menüsünü
  /// çizer (pano izni sorulmaz); pano, kullanıcı seçmeden okunmaz.
  Widget _contextMenu(BuildContext context, EditableTextState field) {
    final paste = [
      for (final item in field.contextMenuButtonItems)
        if (item.type == ContextMenuButtonType.paste) item,
    ];
    if (paste.isEmpty) {
      return const SizedBox.shrink();
    }

    if (SystemContextMenu.isSupportedByField(field)) {
      return SystemContextMenu.editableText(
        editableTextState: field,
        items: const [IOSSystemContextMenuItemPaste()],
      );
    }

    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: field.contextMenuAnchors,
      buttonItems: paste,
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final code = _controller.text;
    final focused = _focusNode.hasFocus;
    return Stack(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < widget.uzunluk; i++) ...[
                if (i > 0) const SizedBox(width: OmvilaBosluk.bosluk2),
                Expanded(
                  child: _Hane(
                    rakam: i < code.length ? code[i] : '',
                    aktif:
                        focused &&
                        (i == code.length ||
                            (code.length == widget.uzunluk &&
                                i == widget.uzunluk - 1)),
                    hatali: widget.hatali,
                    renkler: r,
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned.fill(
          child: Semantics(
            label: widget.semanticsLabel,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [_KodBicimlendirici(widget.uzunluk)],
              onChanged: _onChanged,
              showCursor: false,
              selectionControls: _tutamacsiz,
              contextMenuBuilder: _contextMenu,
              magnifierConfiguration: TextMagnifierConfiguration.disabled,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

final _tutamacsiz = _TutamacsizSecim();

/// Seçim tutamacı çizmez: metin gizli, görünen yalnız hane kutularıdır.
class _TutamacsizSecim extends EmptyTextSelectionControls
    with TextSelectionHandleControls;

/// Yalnız rakam, en çok [uzunluk] hane. Yazılanın sonuna tam bir kod
/// yapıştırılırsa (ör. hatalı kodun ardından yenisi) eskisinin yerine geçer.
class _KodBicimlendirici extends TextInputFormatter {
  new(this.uzunluk);

  final int uzunluk;

  static final _rakamDisi = RegExp('[^0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(_rakamDisi, '');
    if (newValue.text.startsWith(oldValue.text)) {
      final added = newValue.text
          .substring(oldValue.text.length)
          .replaceAll(_rakamDisi, '');
      if (added.length >= uzunluk) {
        digits = added;
      }
    }

    if (digits.length > uzunluk) {
      digits = digits.substring(0, uzunluk);
    }

    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}

class _Hane extends StatelessWidget {
  const new({
    required this.rakam,
    required this.aktif,
    required this.hatali,
    required this.renkler,
  });

  final String rakam;
  final bool aktif;
  final bool hatali;
  final OmvilaRenkler renkler;

  @override
  Widget build(BuildContext context) {
    final r = renkler;
    final border = hatali ? r.hata : (aktif ? r.odak : r.cizgiGuclu);
    return Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: r.zeminYukseltilmis,
        borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
        border: Border.all(color: border, width: aktif || hatali ? 2 : 1),
      ),
      child: Text(rakam, style: OmvilaYazi.baslik2.copyWith(color: r.metin)),
    );
  }
}
