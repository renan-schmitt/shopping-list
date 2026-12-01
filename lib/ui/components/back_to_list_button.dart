import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// "Voltar", no topo das telas que abrem por cima da lista (adicionar, editar, alterar a lista), com o
/// "<" verde ao lado do texto (2026-11-29). Na edição de um produto da conferência, o [text] é
/// "Voltar para a lista recebida" (#136).
class BackToListButton extends StatelessWidget {
  const BackToListButton({required this.onPressed, this.text, super.key});

  final VoidCallback onPressed;
  final String? text;

  @override
  Widget build(BuildContext context) => SecondaryButton(
    text: text ?? AppStrings.of(context).backToList,
    onPressed: onPressed,
    icon: const StrokeIcon('ic_back'),
  );
}

/// Topo verde das telas que abrem por cima da lista: o "Voltar" sobre o verde, abaixo da barra de status.
class GreenTopBar extends StatelessWidget {
  const GreenTopBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ColoredBox(
      color: context.comic.colors.primary,
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: MediaQuery.paddingOf(context).top + 12,
          bottom: 16,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: child,
        ),
      ),
    ),
  );
}
