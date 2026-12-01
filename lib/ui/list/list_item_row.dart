import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/components/outlined.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:lista_de_compras/ui/list/quantity_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Altura mínima da linha (plano §1.7); cresce se o nome quebrar a linha.
const _rowMinHeight = 72.0;
const _markSize = 44.0;
const _iconSize = 48.0;
const _strikeWidth = 4.0;
const _dividerWidth = 2.0;
const _dividerDash = 8.0;

/// Área de toque da marca, maior que o desenho dela: só ela risca com um toque (2026-11-30).
const _markTouchSize = 64.0;

/// Passar o dedo vai riscando o nome, acompanhando o dedo, como o lápis no papel (2026-11-30): o traço
/// fica completo quando o dedo anda o comprimento do nome, mas nunca menos que isto…
const _swipeMinDistance = 72.0;

/// …nem mais que esta fração da largura da linha (nome longo, em várias linhas).
const _swipeMaxWidthFraction = 0.6;

/// Ícone de produto riscado fica mais apagado, como no protótipo.
const _checkedIconAlpha = 0.5;

/// Linha do produto (plano §1.1 e §4.8): marca de riscar → nome com detalhe e quantidade → ícone.
///
/// Riscado = marca verde com ✓ + traço grosso por cima do nome + texto cinza; o estado nunca fica só
/// na cor.
///
/// Riscar e tirar o risco (#51; 2026-11-30): tocando na marca redonda ou passando o dedo na linha,
/// para qualquer lado. Tocar no resto da linha não faz nada, para evitar riscos acidentais. Passar o
/// dedo vai riscando o nome junto com o dedo, como o lápis no papel; num produto riscado, vai apagando
/// o risco. Se o dedo para antes do fim, o traço volta. Ao riscar, o celular vibra e não aparece
/// mensagem (guia de linguagem). A edição fica no modo "Alterar a lista" (#121).
class ListItemRow extends StatefulWidget {
  const ListItemRow({
    required this.row,
    required this.onToggleCheck,
    super.key,
  });

  final ListRowUi row;
  final VoidCallback onToggleCheck;

  @override
  State<ListItemRow> createState() => _ListItemRowState();
}

class _ListItemRowState extends State<ListItemRow>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _dragOffset = ValueNotifier(0);
  late final AnimationController _return =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 250),
      )..addListener(
        () => _dragOffset.value =
            _returnFrom * (1 - Curves.easeOut.transform(_return.value)),
      );
  double _returnFrom = 0;
  double _width = 0;
  double _strikeLength = 0;

  @override
  void didUpdateWidget(ListItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // O traço completo fica até a lista trocar o estado; aí recomeça do zero.
    if (oldWidget.row.checked != widget.row.checked) {
      _return.stop();
      _dragOffset.value = 0;
    }
  }

  @override
  void dispose() {
    _return.dispose();
    _dragOffset.dispose();
    super.dispose();
  }

  /// Quanto do traço o dedo já fez, de -1 (para a esquerda) a 1 (para a direita).
  double _strikeProgress() {
    final distance = _strikeLength.clamp(
      _swipeMinDistance,
      math.max(_swipeMinDistance, _width * _swipeMaxWidthFraction),
    );
    return (_dragOffset.value / distance).clamp(-1.0, 1.0);
  }

  void _toggle() {
    unawaited(
      widget.row.checked
          ? HapticFeedback.lightImpact()
          : HapticFeedback.mediumImpact(),
    );
    widget.onToggleCheck();
  }

  void _onDragStart(DragStartDetails details) => _return.stop();

  void _onDragUpdate(DragUpdateDetails details) {
    _dragOffset.value = (_dragOffset.value + details.delta.dx).clamp(
      -_width,
      _width,
    );
  }

  void _onDragEnd(DragEndDetails details) {
    if (_strikeProgress().abs() >= 1) {
      _toggle();
    } else {
      _returnFrom = _dragOffset.value;
      _return.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final comic = context.comic;
    final strings = AppStrings.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final name = row.detail == null
        ? row.name
        : strings.listItemNameWithDetail(row.name, row.detail!);
    final quantity = row.quantity == null
        ? null
        : formatQuantity(row.quantity!, strings, locale);
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: CustomPaint(
            painter: _DashedDividerPainter(comic.colors.outlineVariant),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _rowMinHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  spacing: 8,
                  children: [
                    _CheckMark(checked: row.checked, onTap: _toggle),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ItemName(
                            text: name,
                            checked: row.checked,
                            strikeProgress: _dragOffset.map(_progressOf),
                            onStrikeLength: (length) => _strikeLength = length,
                          ),
                          if (quantity != null)
                            QuantityBadge(text: quantity, checked: row.checked),
                        ],
                      ),
                    ),
                    CatalogIconImage(
                      row.icon,
                      size: _iconSize,
                      opacity: row.checked ? _checkedIconAlpha : 1,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _progressOf(double offset) {
    final distance = _strikeLength.clamp(
      _swipeMinDistance,
      math.max(_swipeMinDistance, _width * _swipeMaxWidthFraction),
    );
    return (offset / distance).clamp(-1.0, 1.0);
  }
}

extension on ValueNotifier<double> {
  /// Uma visão deste valor transformada por [convert], que avisa quando ele muda.
  ValueListenable<double> map(double Function(double) convert) =>
      _MappedListenable(this, convert);
}

class _MappedListenable extends ValueListenable<double> {
  _MappedListenable(this._source, this._convert);

  final ValueListenable<double> _source;
  final double Function(double) _convert;

  @override
  double get value => _convert(_source.value);

  @override
  void addListener(VoidCallback listener) => _source.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _source.removeListener(listener);
}

/// Linha tracejada discreta embaixo da linha do produto.
class _DashedDividerPainter extends CustomPainter {
  const _DashedDividerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - _dividerWidth / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = _dividerWidth;
    const gap = _dividerDash / 2;
    for (var x = 0.0; x < size.width; x += _dividerDash + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + _dividerDash, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedDividerPainter old) => old.color != color;
}

/// Marca redonda: vazia antes de riscar; verde com ✓ e sombra depois. Tocar nela risca ou tira o risco
/// ([onTap]); a área de toque é maior que o desenho.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tokens = comic.tokens;
    final shadow = checked ? tokens.smallShadow : 0.0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: _markTouchSize,
          minHeight: _markTouchSize,
        ),
        child: Center(
          widthFactor: 1,
          // A sombra ocupa espaço no layout; a marca sem sombra reserva o mesmo, para não pular.
          child: Padding(
            padding: EdgeInsets.only(
              right: tokens.smallShadow - shadow,
              bottom: tokens.smallShadow - shadow,
            ),
            child: ComicBox(
              shape: const CircleBorder(),
              background: checked ? colors.primary : colors.checkMarkBackground,
              outline: colors.outline,
              outlineWidth: tokens.thinOutline,
              shadow: shadow,
              shadowColor: colors.shadow,
              child: SizedBox(
                width: _markSize,
                height: _markSize,
                child: checked
                    ? Center(
                        child: AppIcon(
                          'ic_check',
                          color: colors.onPrimary,
                          size: 26,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nome em caixa alta (plano §4.8). Nome longo quebra a linha, sem reticências. Riscado: traço grosso
/// na cor da tinta por cima de cada linha do texto.
///
/// Passando o dedo ([strikeProgress], de -1 a 1, lido na hora de desenhar), o traço vai sendo feito no
/// sentido do dedo, linha por linha; num nome riscado, vai sendo apagado. [onStrikeLength] informa o
/// comprimento do traço completo (a soma das linhas).
class ItemName extends StatelessWidget {
  const ItemName({
    required this.text,
    required this.checked,
    this.strikeProgress,
    this.onStrikeLength,
    super.key,
  });

  final String text;
  final bool checked;
  final ValueListenable<double>? strikeProgress;
  final ValueChanged<double>? onStrikeLength;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final style = comic.text.bodyLarge.copyWith(
      color: checked ? colors.onSurfaceVariant : colors.onSurface,
    );
    final visible = text.toUpperCase();
    return CustomPaint(
      foregroundPainter: _StrikePainter(
        text: visible,
        style: style,
        scaler: MediaQuery.textScalerOf(context),
        direction: Directionality.of(context),
        checked: checked,
        progress: strikeProgress,
        color: colors.outline,
        onStrikeLength: onStrikeLength,
      ),
      child: Text(visible, style: style),
    );
  }
}

/// Traço sobre as linhas do texto. Sem dedo, cobre tudo se [checked] e nada se não. Com o dedo para a
/// direita, um nome sem risco ganha o traço da esquerda para a direita; um riscado perde o traço da
/// esquerda, como uma borracha; para a esquerda, o contrário. Lê o progresso na hora de desenhar, sem
/// reconstruir a cada movimento. As linhas vêm de uma medida do mesmo texto na largura que ele ocupou.
class _StrikePainter extends CustomPainter {
  _StrikePainter({
    required this.text,
    required this.style,
    required this.scaler,
    required this.direction,
    required this.checked,
    required this.progress,
    required this.color,
    required this.onStrikeLength,
  }) : super(repaint: progress);

  final String text;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;
  final bool checked;
  final ValueListenable<double>? progress;
  final Color color;
  final ValueChanged<double>? onStrikeLength;

  List<ui.LineMetrics> _lines(double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: scaler,
    )..layout(maxWidth: width);
    final lines = painter.computeLineMetrics();
    painter.dispose();
    return lines;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lines = _lines(size.width + 0.5);
    onStrikeLength?.call(lines.fold(0.0, (sum, line) => sum + line.width));
    final swipe = progress?.value ?? 0;
    final fraction = checked ? 1 - swipe.abs() : swipe.abs();
    if (fraction <= 0) return;
    // Riscando, o traço nasce de onde o dedo saiu; apagando, sobra do lado para onde o dedo vai.
    final fromStart = checked ? swipe <= 0 : swipe >= 0;
    final ordered = fromStart ? lines : lines.reversed.toList();
    var remaining = fraction * lines.fold(0.0, (sum, line) => sum + line.width);
    final paint = Paint()
      ..color = color
      ..strokeWidth = _strikeWidth;
    for (final line in ordered) {
      if (remaining <= 0) break;
      final left = line.left;
      final right = line.left + line.width;
      final length = math.min(remaining, right - left);
      remaining -= length;
      final y = line.baseline + (line.descent - line.ascent) / 2;
      canvas.drawLine(
        Offset(fromStart ? left : right - length, y),
        Offset(fromStart ? left + length : right, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StrikePainter old) =>
      old.checked != checked ||
      old.color != color ||
      old.text != text ||
      old.style != style ||
      old.progress != progress;
}

/// Quantidade em letra menor, num selo com contorno, só quando a pessoa informou.
class QuantityBadge extends StatelessWidget {
  const QuantityBadge({required this.text, this.checked = false, super.key});

  final String text;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final color = checked
        ? comic.colors.onSurfaceVariant
        : comic.colors.onSurface;
    return Outlined(
      color: color,
      width: 2,
      radius: 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(text, style: comic.text.labelMedium.copyWith(color: color)),
      ),
    );
  }
}
