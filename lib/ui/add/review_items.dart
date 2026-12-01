import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/add/add_models.dart';
import 'package:lista_de_compras/ui/add/add_screen.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Conferência da lista colada (#68), no papel: título **Lista recebida**, "Toque no produto para
/// mudar. Toque na lixeira para tirar o que não quer.", um produto por linha com a lixeira
/// ([TrashRow]) e, embaixo, quantos já estão na lista ("Leite já está na lista."), que não entram.
/// Tocar no produto abre a edição ([onEdit], #136). Os botões ficam fora da rolagem
/// ([ReviewButtons]), para a pessoa não precisar descer até o fim de uma lista comprida.
List<Widget> reviewItems({
  required ReviewUi review,
  required ValueChanged<AddOptionUi> onRemove,
  required ValueChanged<AddOptionUi> onEdit,
}) => [
  Builder(
    builder: (context) {
      final comic = context.comic;
      final strings = AppStrings.of(context);
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            UppercaseText(
              text: strings.reviewTitle,
              style: comic.text.labelLarge,
              color: comic.colors.onSurface,
            ),
            Text(
              strings.reviewHint,
              style: comic.text.bodyMedium.copyWith(
                color: comic.colors.onSurface,
              ),
            ),
          ],
        ),
      );
    },
  ),
  for (final option in review.items)
    TrashRow(
      name: option.name,
      detail: option.detail,
      quantity: option.quantity,
      icon: option.icon,
      onRemove: () => onRemove(option),
      onClick: () => onEdit(option),
    ),
  if (review.alreadyOnList.isNotEmpty)
    Builder(
      builder: (context) {
        final comic = context.comic;
        final strings = AppStrings.of(context);
        final already = review.alreadyOnList;
        final text = already.length == 1
            ? strings.reviewAlreadyOnList(_capitalized(already.single))
            : strings.reviewAlreadyOnListMany(already.length);
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            text,
            style: comic.text.bodyMedium.copyWith(color: comic.colors.primary),
          ),
        );
      },
    ),
];

/// **Pôr 5 produtos na lista** e **Deixa pra lá**, um embaixo do outro, presos no pé da tela durante
/// a conferência. A contagem acompanha o que a pessoa tira.
class ReviewButtons extends StatelessWidget {
  const ReviewButtons({
    required this.count,
    required this.onConfirm,
    required this.onDismiss,
    super.key,
  });

  final int count;
  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.comic.colors;
    final strings = AppStrings.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outline, width: 2)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            PrimaryButton(
              text: strings.reviewConfirm(count),
              onPressed: onConfirm,
              icon: const StrokeIcon('ic_add'),
            ),
            SecondaryButton(text: strings.reviewDismiss, onPressed: onDismiss),
          ],
        ),
      ),
    );
  }
}

String _capitalized(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
