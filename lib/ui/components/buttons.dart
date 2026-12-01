import 'package:flutter/material.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Tamanho dos ícones dentro dos botões (protótipo: 30px).
const _iconSize = 30.0;

/// Abaixo disso, apertar e soltar conta como um toque rápido, não como segurar.
const shortPressDuration = Duration(milliseconds: 500);

/// Botão desativado fica apagado, sem mudar de cor.
const _disabledAlpha = 0.4;

/// Ícone do botão: o nome do arquivo em `assets/icons/`, pintado com a cor do botão.
sealed class ButtonIcon {
  const ButtonIcon();
}

/// Ícone de traço de `assets/icons/`, pintado com a cor do botão.
class StrokeIcon extends ButtonIcon {
  const StrokeIcon(this.name);

  final String name;
}

Widget _buttonIcon(ButtonIcon icon, Color tint) => switch (icon) {
  StrokeIcon(:final name) => AppIcon(name, color: tint, size: _iconSize),
};

/// Botão principal: verde-folha, letra Bangers em caixa alta, ~88dp de altura (plano §4.8). Ex.:
/// "Terminei" com o texto de apoio "Faltam 5".
///
/// O ícone, se houver, fica ao lado do texto, nunca por cima (2026-11-29). Desativado ([enabled]
/// falso), fica apagado.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.text,
    required this.onPressed,
    this.icon,
    this.supportingText,
    this.enabled = true,
    super.key,
  });

  final String text;
  final VoidCallback onPressed;
  final ButtonIcon? icon;
  final String? supportingText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    return _ComicButton(
      onPressed: onPressed,
      enabled: enabled,
      background: colors.primary,
      shadow: comic.tokens.mediumShadow,
      minHeight: comic.tokens.primaryButtonHeight,
      children: [
        _IconBesideText(
          icon: icon,
          iconTint: colors.onPrimary,
          text: UppercaseText(
            text: text,
            style: comic.text.headlineMedium,
            color: colors.onPrimary,
            letterOutline: letterOutlineFor(colors.onPrimary, colors.outline),
          ),
        ),
        if (supportingText != null)
          UppercaseText(
            text: supportingText!,
            style: comic.text.labelMedium,
            color: colors.onPrimary,
          ),
      ],
    );
  }
}

/// Botão secundário: papel com contorno e letra verde em Lexend Deca. Ex.: "Adicionar" ao lado do
/// "Terminei", ou "Desfazer" no aviso.
///
/// Altura mínima de 64dp (área de toque, plano §1.7); [minHeight] permite igualar ao botão principal
/// quando os dois ficam lado a lado.
///
/// Com [prominent], usa a letra Bangers e a altura do botão principal, mas continua no papel: chama
/// atenção sem parecer a ação principal da tela (ex.: "Tirar da lista" na edição, #124).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.text,
    required this.onPressed,
    this.icon,
    this.prominent = false,
    this.minHeight,
    this.enabled = true,
    super.key,
  });

  final String text;
  final VoidCallback onPressed;
  final ButtonIcon? icon;
  final bool prominent;
  final double? minHeight;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    return _ComicButton(
      onPressed: onPressed,
      enabled: enabled,
      background: colors.surface,
      shadow: comic.tokens.mediumShadow,
      minHeight:
          minHeight ??
          (prominent
              ? comic.tokens.primaryButtonHeight
              : comic.tokens.minTouchTarget),
      children: [
        _IconBesideText(
          icon: icon,
          iconTint: colors.primary,
          text: UppercaseText(
            text: text,
            style: prominent
                ? comic.text.headlineMedium
                : comic.text.labelLarge,
            color: colors.primary,
          ),
        ),
      ],
    );
  }
}

/// Opção de uma escolha (2026-12-01), como "Ligado" e "Desligado" ou os tamanhos de letra: a escolhida
/// fica cheia na cor de destaque e ganha o ✓ ao lado do nome, então o estado nunca fica só na cor. A
/// opção pode ter um [leading] (ex.: a bolinha da cor). O nome quebra a linha com letra grande.
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    required this.text,
    required this.selected,
    required this.onPressed,
    this.leading,
    super.key,
  });

  final String text;
  final bool selected;
  final VoidCallback onPressed;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tint = selected ? colors.onPrimary : colors.onSurface;
    return _ComicButton(
      onPressed: onPressed,
      background: selected ? colors.primary : colors.surface,
      shadow: selected ? comic.tokens.smallShadow : comic.tokens.mediumShadow,
      minHeight: comic.tokens.minTouchTarget,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            ?leading,
            Flexible(
              child: Text(
                text,
                style: comic.text.labelLarge.copyWith(color: tint),
              ),
            ),
            if (selected) AppIcon('ic_check', color: tint, size: _iconSize),
          ],
        ),
      ],
    );
  }
}

/// Botão leve (2026-11-29): contorno fino, sem sombra, ícone ao lado do nome. Para o que se usa pouco
/// (ex.: "Alterar a lista", "O que já comprei"): parece botão, mas não compete com o "Adicionar" e o
/// "Terminei". Compacto (2026-12-01): pouco espaço dentro e o nome em letra minúscula (caixa normal);
/// a área de toque continua com o mínimo de 64dp, em volta do contorno. [color] pinta o contorno, o
/// ícone e o nome (verde no papel). O nome quebra a linha com letra grande.
class QuietButton extends StatelessWidget {
  const QuietButton({
    required this.text,
    required this.onPressed,
    required this.icon,
    this.color,
    super.key,
  });

  final String text;
  final VoidCallback onPressed;
  final StrokeIcon icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final tint = color ?? comic.colors.primary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: comic.tokens.minTouchTarget,
          minWidth: comic.tokens.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: ComicShapes.mediumShape.copyWith(
                side: BorderSide(color: tint, width: _quietOutline),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  AppIcon(icon.name, color: tint, size: _quietIconSize),
                  Flexible(
                    child: Text(
                      text,
                      style: comic.text.labelLarge.copyWith(color: tint),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Contorno e ícone do [QuietButton].
const _quietOutline = 2.0;
const _quietIconSize = 26.0;

/// Contorno e ícone do [TopBarButton], menores que os dos outros botões.
const _topBarOutline = 2.0;
const _topBarIconSize = 24.0;

/// Botão do topo verde (2026-11-30), ex.: "Enviar" e "Ajustes": contorno fino, pouco espaço dentro,
/// ícone ao lado do nome e o nome em letra menor, em caixa normal. O desenho é compacto, mas a área
/// de toque continua com o mínimo de 64dp (fica em volta do contorno). [color] pinta o contorno, o
/// ícone e o nome; o nome quebra a linha com letra grande.
class TopBarButton extends StatelessWidget {
  const TopBarButton({
    required this.text,
    required this.onPressed,
    required this.icon,
    this.color,
    super.key,
  });

  final String text;
  final VoidCallback onPressed;
  final StrokeIcon icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final tint = color ?? comic.colors.onPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: comic.tokens.minTouchTarget,
          minWidth: comic.tokens.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: ComicShapes.smallShape.copyWith(
                side: BorderSide(color: tint, width: _topBarOutline),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  AppIcon(icon.name, color: tint, size: _topBarIconSize),
                  Flexible(
                    child: Text(
                      text,
                      style: comic.text.labelMedium.copyWith(color: tint),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão só com o ícone, no papel, com 64dp nos dois sentidos. Exceção à regra do ícone com nome,
/// decidida em 2026-11-23 só para a lixeira de "Adicionados", que se repete em cada linha, e estendida
/// em 2026-12-01 ao **+** de "O que já comprei".
class IconOnlyButton extends StatelessWidget {
  const IconOnlyButton({
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final StrokeIcon icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    return _ComicButton(
      onPressed: onPressed,
      background: comic.colors.surface,
      shadow: comic.tokens.smallShadow,
      minHeight: comic.tokens.minTouchTarget,
      children: [
        AppIcon(icon.name, color: comic.colors.primary, size: _iconSize),
      ],
    );
  }
}

/// Botão de segurar (#123), com a cara do secundário: apertar chama [onPress] e soltar chama
/// [onRelease], com `short` quando foi só um toque rápido. O dedo pode escorregar para fora do botão
/// sem soltar. Com [held], fica afundado mesmo sem o dedo.
class HoldButton extends StatefulWidget {
  const HoldButton({
    required this.text,
    required this.onPress,
    required this.onRelease,
    this.icon,
    this.held = false,
    super.key,
  });

  final String text;
  final VoidCallback onPress;
  final void Function({required bool short}) onRelease;
  final ButtonIcon? icon;
  final bool held;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> {
  bool _down = false;
  int? _pointer;
  Duration? _downAt;

  void _onDown(PointerDownEvent event) {
    if (_pointer != null) return;
    _pointer = event.pointer;
    _downAt = event.timeStamp;
    setState(() => _down = true);
    widget.onPress();
  }

  void _onUp(PointerEvent event) {
    if (event.pointer != _pointer) return;
    final held = event.timeStamp - (_downAt ?? event.timeStamp);
    _pointer = null;
    _downAt = null;
    setState(() => _down = false);
    widget.onRelease(short: held < shortPressDuration);
  }

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: _ComicButton(
        background: colors.surface,
        shadow: comic.tokens.mediumShadow,
        minHeight: comic.tokens.minTouchTarget,
        held: _down || widget.held,
        children: [
          _IconBesideText(
            icon: widget.icon,
            iconTint: colors.primary,
            text: UppercaseText(
              text: widget.text,
              style: comic.text.labelLarge,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ícone (se houver) à esquerda do texto, centralizados no botão (2026-11-29). O texto fica com o
/// espaço que sobra e quebra a linha com letra grande, sem empurrar o ícone para fora.
class _IconBesideText extends StatelessWidget {
  const _IconBesideText({
    required this.icon,
    required this.iconTint,
    required this.text,
  });

  final ButtonIcon? icon;
  final Color iconTint;
  final Widget text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      if (icon != null) _buttonIcon(icon!, iconTint),
      Flexible(child: text),
    ],
  );
}

/// Base dos botões: contorno, sombra sólida e o "afundar" ao tocar no lugar da onda do Material. A
/// área de toque inclui a sombra e tem no mínimo 64dp nos dois sentidos; a altura cresce se o texto
/// quebrar a linha.
class _ComicButton extends StatefulWidget {
  const _ComicButton({
    required this.background,
    required this.shadow,
    required this.minHeight,
    required this.children,
    this.onPressed,
    this.enabled = true,
    this.held = false,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final bool held;
  final Color background;
  final double shadow;
  final double minHeight;
  final List<Widget> children;

  @override
  State<_ComicButton> createState() => _ComicButtonState();
}

class _ComicButtonState extends State<_ComicButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final tokens = comic.tokens;
    final sunk = _pressed || widget.held;
    final onPressed = widget.onPressed;
    Widget button = TweenAnimationBuilder<double>(
      tween: Tween(end: sunk ? tokens.pressedOffset : 0),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      builder: (context, offset, child) => ComicBox(
        shape: ComicShapes.mediumShape,
        background: widget.background,
        outline: comic.colors.outline,
        outlineWidth: tokens.thickOutline,
        shadow: widget.shadow,
        shadowColor: comic.colors.shadow,
        pressOffset: offset,
        child: child!,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: widget.minHeight,
          minWidth: tokens.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Center(
            widthFactor: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: widget.children,
            ),
          ),
        ),
      ),
    );
    if (!widget.enabled) {
      button = Opacity(opacity: _disabledAlpha, child: button);
    }
    if (onPressed == null || !widget.enabled) return button;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: onPressed,
      child: button,
    );
  }
}
