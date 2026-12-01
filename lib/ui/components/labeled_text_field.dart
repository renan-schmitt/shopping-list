import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _fieldMinHeight = 68.0;

/// Campo grande com o rótulo em cima, em caixa alta (protótipo navegável); rótulo que é frase fica em
/// caixa normal ([uppercaseLabel] falso). [placeholder] aparece com o campo vazio (ex.: "Ex.:
/// desnatado"). A tecla do teclado ([textInputAction]) chama [onSubmitted]; [focusNode] permite abrir
/// a tela com o teclado.
///
/// O texto vive no [controller], que quem usa pode limpar por código (depois de pôr o produto na
/// lista): o teclado acompanha a mudança.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    required this.label,
    required this.controller,
    this.onChanged,
    this.labelColor,
    this.uppercaseLabel = true,
    this.placeholder,
    this.showCursorIcon = false,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.focusNode,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final Color? labelColor;
  final bool uppercaseLabel;
  final String? placeholder;

  /// Com o campo vazio, mostra um cursor piscando como ícone, para a pessoa ver onde digitar (2026-12-01).
  final bool showCursorIcon;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          uppercaseLabel ? label.toUpperCase() : label,
          style: comic.text.labelLarge.copyWith(
            color: labelColor ?? colors.onSurface,
          ),
        ),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: ComicShapes.mediumShape.copyWith(
              side: BorderSide(
                color: colors.outline,
                width: comic.tokens.thickOutline,
              ),
            ),
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.surface,
              shape: ComicShapes.mediumShape,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _fieldMinHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      // O exemplo aparece com o campo vazio e, se for longo, quebra a linha.
                      if (placeholder != null)
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: controller,
                          builder: (context, value, _) => value.text.isEmpty
                              ? IgnorePointer(
                                  child: Text(
                                    placeholder!,
                                    style: comic.text.bodyMedium.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      if (showCursorIcon)
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: controller,
                          builder: (context, value, _) => value.text.isEmpty
                              ? const IgnorePointer(child: _BlinkingCursor())
                              : const SizedBox.shrink(),
                        ),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: controller,
                        builder: (context, value, _) => TextField(
                          controller: controller,
                          focusNode: focusNode,
                          onChanged: onChanged,
                          onSubmitted: (_) => onSubmitted?.call(),
                          style: comic.text.bodyLarge.copyWith(
                            color: colors.onSurface,
                          ),
                          cursorColor: colors.onSurface,
                          // Vazio, o cursor é o ícone; o do sistema aparece quando há texto.
                          showCursor: !showCursorIcon || value.text.isNotEmpty,
                          textCapitalization: TextCapitalization.sentences,
                          autocorrect: false,
                          enableSuggestions: false,
                          textInputAction: textInputAction,
                          minLines: 1,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny('\n'),
                          ],
                          decoration: const InputDecoration.collapsed(
                            hintText: null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Um [TextEditingController] que acompanha um texto que vem de fora (estado da tela): quando o
/// texto novo é diferente do que está no campo, o campo troca e o cursor vai para o fim.
class SyncedTextController extends TextEditingController {
  SyncedTextController(String text) : super(text: text);

  /// Põe [text] no campo, se for diferente do que já está.
  void sync(String text) {
    if (this.text == text) return;
    value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Cursor de texto piscando (uma barra), no começo do campo vazio.
class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor();

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) =>
          Opacity(opacity: _controller.value < 0.5 ? 1 : 0, child: child),
      child: Container(
        width: 3,
        height: comic.text.bodyLarge.fontSize! * 1.3,
        color: comic.colors.onSurface,
      ),
    );
  }
}
