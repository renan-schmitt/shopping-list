import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/back_to_list_button.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/components/section_title.dart';
import 'package:lista_de_compras/ui/list/list_item_row.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:lista_de_compras/ui/list/quantity_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _pencilSize = 30.0;
const _productIconSize = 48.0;

/// Nome da seção; a dos riscados é "Já peguei".
String sectionTitle(AppStrings strings, SectionUi section) =>
    section.bought ? strings.listBoughtSection : section.name;

/// Modo "Alterar a lista" (#121, plano §1.1): por cima da lista, como as telas de adicionar e editar.
/// Topo verde com "Voltar"; embaixo, "Toque no produto que quer mudar.", os produtos por
/// seção (com "Já peguei" no fim), cada um numa caixa com lápis, e por último **Jogar a lista fora**
/// (#58). Tocar num produto abre a edição ([onEdit]); aqui tocar nunca risca, para não haver dois
/// comportamentos no mesmo toque.
class ChangeListContent extends StatelessWidget {
  const ChangeListContent({
    required this.uiState,
    required this.onEdit,
    required this.onClear,
    required this.onClose,
    super.key,
  });

  final ListUiState uiState;
  final ValueChanged<ListItemId> onEdit;
  final VoidCallback onClear;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final strings = AppStrings.of(context);
    final sections = uiState is ListContentState
        ? (uiState as ListContentState).sections
        : const <SectionUi>[];
    final padding = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: colors.surface,
      child: Column(
        children: [
          GreenTopBar(child: BackToListButton(onPressed: onClose)),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + padding.bottom),
              children: [
                Text(
                  strings.listChangeHint,
                  style: comic.text.bodyMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                for (final section in sections) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: SectionTitle(text: sectionTitle(strings, section)),
                  ),
                  for (final row in section.rows)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _ChangeRow(row: row, onTap: () => onEdit(row.id)),
                    ),
                ],
                Padding(
                  padding: const EdgeInsets.only(top: 12 + 24),
                  // O mesmo cesto de lixo do produto "Lixeira" do catálogo, colorido.
                  child: PrimaryButton(
                    text: strings.listClear,
                    onPressed: onClear,
                    icon: wastebasketIcon,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Produto no modo de mudar: lápis → nome (com detalhe e quantidade) → ícone, numa caixa com
/// contorno, como as opções da busca. Riscado continua riscado.
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.row, required this.onTap});

  final ListRowUi row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tokens = comic.tokens;
    final strings = AppStrings.of(context);
    final name = row.detail == null
        ? row.name
        : strings.listItemNameWithDetail(row.name, row.detail!);
    final quantity = row.quantity == null
        ? null
        : formatQuantity(
            row.quantity!,
            strings,
            Localizations.localeOf(context).toLanguageTag(),
          );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ComicBox(
        shape: ComicShapes.mediumShape,
        background: colors.surface,
        outline: colors.outline,
        outlineWidth: tokens.thinOutline,
        shadow: tokens.smallShadow,
        shadowColor: colors.shadow,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tokens.minRowHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              spacing: 12,
              children: [
                AppIcon('ic_edit', color: colors.primary, size: _pencilSize),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ItemName(text: name, checked: row.checked),
                      if (quantity != null)
                        QuantityBadge(text: quantity, checked: row.checked),
                    ],
                  ),
                ),
                CatalogIconImage(row.icon, size: _productIconSize),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
