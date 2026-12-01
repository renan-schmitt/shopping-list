import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/accent_text.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/components/back_to_list_button.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/flow_action.dart';
import 'package:lista_de_compras/ui/components/section_title.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/history/history_view_model.dart';
import 'package:lista_de_compras/ui/list/list_item_row.dart';
import 'package:lista_de_compras/ui/list/quantity_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _productIconSize = 48.0;
const _rowMinHeight = 72.0;

/// "O que já comprei" (#66, plano §1.5): abre por cima da lista, como o modo de mudar. Topo verde com
/// "Voltar"; embaixo, o título e as compras da mais recente para a mais antiga, cada uma com a data por
/// extenso na faixa ("Ontem, 8 produtos") e os produtos. Ao lado de cada produto, **Adicionar** o põe
/// de volta na lista (2026-11-29); o que já está na lista mostra "Na lista". Na versão grátis, com
/// compras de mais de 30 dias, termina com o recado e o botão "Conhecer a versão completa"
/// ([onFullVersion], #90).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({
    required this.onClose,
    required this.onFullVersion,
    super.key,
  });

  final VoidCallback onClose;
  final VoidCallback onFullVersion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState =
        ref.watch(historyUiStateProvider).value ?? const HistoryLoading();
    return BackHandler(
      onBack: onClose,
      child: HistoryContent(
        uiState: uiState,
        onClose: onClose,
        onFullVersion: onFullVersion,
        onAdd: ref.read(historyViewModelProvider).onAdd,
      ),
    );
  }
}

class HistoryContent extends StatelessWidget {
  const HistoryContent({
    required this.uiState,
    this.onClose,
    this.onFullVersion,
    this.onAdd,
    super.key,
  });

  final HistoryUiState uiState;
  final VoidCallback? onClose;
  final VoidCallback? onFullVersion;
  final void Function(String purchaseId, int position)? onAdd;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final strings = AppStrings.of(context);
    final state = uiState;
    final hasOlder = switch (state) {
      HistoryLoading() => false,
      HistoryEmpty(:final hasOlder) => hasOlder,
      HistoryPurchases(:final hasOlder) => hasOlder,
    };
    return ColoredBox(
      color: colors.surface,
      child: Column(
        children: [
          GreenTopBar(child: BackToListButton(onPressed: onClose ?? () {})),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                SizedBox(
                  width: double.infinity,
                  child: UppercaseText(
                    text: strings.historyTitle,
                    style: comic.text.headlineSmall,
                    color: colors.onSurface,
                  ),
                ),
                switch (state) {
                  HistoryLoading() => const SizedBox.shrink(),
                  // Só compras antigas: o recado já diz que elas estão guardadas.
                  HistoryEmpty() =>
                    hasOlder ? const SizedBox.shrink() : const _EmptyHistory(),
                  HistoryPurchases() => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final purchase in state.purchases) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 24, bottom: 6),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SectionTitle(
                              text: _purchaseTitle(strings, purchase),
                            ),
                          ),
                        ),
                        for (final (position, row) in purchase.rows.indexed)
                          _PurchasedRow(
                            row: row,
                            onAdd: () => onAdd?.call(purchase.id, position),
                          ),
                      ],
                    ],
                  ),
                },
                if (hasOlder)
                  _OlderPurchasesNote(onFullVersion: onFullVersion ?? () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Hoje, 3 produtos", "Ontem, 1 produto", "Há 12 dias, 8 produtos".
String _purchaseTitle(AppStrings strings, PurchaseUi purchase) =>
    strings.historyPurchaseTitle(
      _daysAgoText(strings, purchase.daysAgo),
      strings.historyProductCount(purchase.rows.length),
    );

/// Data por extenso (guia de linguagem, princípio 7).
String _daysAgoText(AppStrings strings, int daysAgo) => switch (daysAgo) {
  0 => strings.historyToday,
  1 => strings.historyYesterday,
  _ => strings.historyDaysAgo(daysAgo),
};

/// Versão grátis com compras de mais de 30 dias (#90): avisa que elas continuam guardadas e leva à
/// tela "Versão completa", sem pressão.
class _OlderPurchasesNote extends StatelessWidget {
  const _OlderPurchasesNote({required this.onFullVersion});

  final VoidCallback onFullVersion;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            strings.historyOlderNote,
            style: comic.text.bodyMedium.copyWith(
              color: comic.colors.onSurface,
            ),
          ),
          SecondaryButton(
            text: strings.historyFullVersion,
            onPressed: onFullVersion,
            icon: const StrokeIcon('ic_star'),
          ),
        ],
      ),
    );
  }
}

/// Produto comprado: nome (com a quantidade) → ícone → **Adicionar** ([onAdd]) ou "Na lista". Nome
/// longo quebra a linha; se o botão não cabe ao lado sem partir palavra, desce para baixo do nome.
class _PurchasedRow extends StatelessWidget {
  const _PurchasedRow({required this.row, required this.onAdd});

  final PurchasedRowUi row;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    final quantity = row.quantity == null
        ? null
        : formatQuantity(
            row.quantity!,
            strings,
            Localizations.localeOf(context).toLanguageTag(),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // O botão fica ao lado enquanto cabe sem partir palavra do nome; senão, desce para a linha de baixo.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _rowMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: FlowAction(
              content: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ItemName(text: row.name, checked: false),
                          if (quantity != null) QuantityBadge(text: quantity),
                        ],
                      ),
                    ),
                  ),
                  CatalogIconImage(row.icon, size: _productIconSize),
                ],
              ),
              action: _AddAction(onList: row.onList, onAdd: onAdd),
            ),
          ),
        ),
        Divider(height: 2, thickness: 2, color: comic.colors.outlineVariant),
      ],
    );
  }
}

/// **Adicionar** ao lado do produto; com o produto já na lista ([onList]), no lugar do botão, o
/// "Na lista" com o ✓, que não é botão (estado com ícone e texto, nunca só por cor).
class _AddAction extends StatelessWidget {
  const _AddAction({required this.onList, required this.onAdd});

  final bool onList;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    if (!onList) {
      return SecondaryButton(
        text: strings.historyAdd,
        onPressed: onAdd,
        icon: const StrokeIcon('ic_add'),
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: comic.tokens.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            AppIcon('ic_check', color: comic.colors.primary, size: 24),
            Flexible(
              child: UppercaseText(
                text: strings.historyOnList,
                style: comic.text.labelLarge,
                color: comic.colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Aqui aparecem as compras de quando você toca em **Terminei**.", com o destaque na cor verde.
class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: AccentText(
        html: AppStrings.of(context).historyEmpty,
        style: comic.text.bodyMedium.copyWith(color: comic.colors.onSurface),
        accent: comic.colors.primary,
      ),
    );
  }
}
