import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Um conteúdo e uma ação que ficam lado a lado, a ação à direita, enquanto cabem sem partir palavra
/// do conteúdo; senão, a ação desce para a linha de baixo, à direita. Como um `FlowRow` do Compose com
/// um filho de peso 1 e um botão: o filho de peso mede pela menor largura possível para decidir a
/// quebra de linha, e depois ocupa o que sobra.
class FlowAction extends MultiChildRenderObjectWidget {
  FlowAction({
    required Widget content,
    required Widget action,
    this.spacing = 8,
    this.runSpacing = 8,
    super.key,
  }) : super(children: [content, action]);

  final double spacing;
  final double runSpacing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFlowAction(spacing, runSpacing);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderFlowAction)
      ..spacing = spacing
      ..runSpacing = runSpacing;
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFlowAction extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderFlowAction(this._spacing, this._runSpacing);

  double _spacing;
  double _runSpacing;

  set spacing(double value) {
    if (_spacing == value) return;
    _spacing = value;
    markNeedsLayout();
  }

  set runSpacing(double value) {
    if (_runSpacing == value) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  RenderBox get _content => firstChild!;
  RenderBox get _action => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _content.getMinIntrinsicWidth(height),
    _action.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _content.getMaxIntrinsicWidth(height) +
      _spacing +
      _action.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  double _heightFor(double width) {
    final actionWidth = _action.getMaxIntrinsicWidth(double.infinity);
    final contentMin = _content.getMinIntrinsicWidth(double.infinity);
    if (contentMin + _spacing + actionWidth <= width) {
      return math.max(
        _content.getMinIntrinsicHeight(width - actionWidth - _spacing),
        _action.getMinIntrinsicHeight(actionWidth),
      );
    }
    return _content.getMinIntrinsicHeight(width) +
        _runSpacing +
        _action.getMinIntrinsicHeight(width);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final maxWidth = constraints.maxWidth;
    final actionSize = dry
        ? _action.getDryLayout(BoxConstraints(maxWidth: maxWidth))
        : (_action..layout(
                BoxConstraints(maxWidth: maxWidth),
                parentUsesSize: true,
              ))
              .size;
    final contentMin = _content.getMinIntrinsicWidth(double.infinity);
    final sideBySide = contentMin + _spacing + actionSize.width <= maxWidth;
    final contentWidth = sideBySide
        ? maxWidth - actionSize.width - _spacing
        : maxWidth;
    final contentConstraints = BoxConstraints.tightFor(width: contentWidth);
    final contentSize = dry
        ? _content.getDryLayout(contentConstraints)
        : (_content..layout(contentConstraints, parentUsesSize: true)).size;
    final double height;
    if (sideBySide) {
      height = math.max(contentSize.height, actionSize.height);
      if (!dry) {
        (_content.parentData! as _ParentData).offset = Offset(
          0,
          (height - contentSize.height) / 2,
        );
        (_action.parentData! as _ParentData).offset = Offset(
          maxWidth - actionSize.width,
          (height - actionSize.height) / 2,
        );
      }
    } else {
      height = contentSize.height + _runSpacing + actionSize.height;
      if (!dry) {
        (_content.parentData! as _ParentData).offset = Offset.zero;
        (_action.parentData! as _ParentData).offset = Offset(
          maxWidth - actionSize.width,
          contentSize.height + _runSpacing,
        );
      }
    }
    return constraints.constrain(Size(maxWidth, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
