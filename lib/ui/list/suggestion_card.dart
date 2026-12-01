import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _suggestionIconSize = 48.0;

/// "Está faltando?" no topo da folha (#64, plano §3.4): o ícone do produto ao lado de "Faz 12 dias que
/// você comprou café. Está faltando?" e, embaixo, um sobre o outro para caber com letra grande,
/// **Sim, pôr na lista** ([onAccept]) e **Não** ([onDismiss]). O fundo mais escuro que a folha separa
/// o cartão dos produtos da lista.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    required this.suggestion,
    required this.onAccept,
    required this.onDismiss,
    super.key,
  });

  final SuggestionUi suggestion;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final strings = AppStrings.of(context);
    return ComicBox(
      shape: ComicShapes.mediumShape,
      background: colors.background,
      outline: colors.outline,
      outlineWidth: comic.tokens.thinOutline,
      shadow: comic.tokens.smallShadow,
      shadowColor: colors.shadow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                CatalogIconImage(suggestion.icon, size: _suggestionIconSize),
                Expanded(
                  child: Text(
                    strings.suggestionQuestion(
                      suggestion.days,
                      inSentence(suggestion.name),
                    ),
                    style: comic.text.bodyMedium.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            PrimaryButton(text: strings.suggestionAccept, onPressed: onAccept),
            SecondaryButton(
              text: strings.suggestionDismiss,
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
  }
}

/// Nome no meio da frase: "comprou café", mesmo gravado como "Café". Sigla em maiúsculas ("OMO") fica
/// como está.
String inSentence(String name) {
  if (name.length > 1 && name[1] != name[1].toLowerCase()) return name;
  return name.isEmpty ? name : name[0].toLowerCase() + name.substring(1);
}
