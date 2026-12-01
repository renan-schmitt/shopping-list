import 'package:flutter/material.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/ui/components/accent_text.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/components/comic_card.dart';
import 'package:lista_de_compras/ui/components/halftone.dart';
import 'package:lista_de_compras/ui/components/section_title.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/list/change_list_content.dart';
import 'package:lista_de_compras/ui/list/list_footer.dart';
import 'package:lista_de_compras/ui/list/list_item_row.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:lista_de_compras/ui/list/suggestion_card.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _logoSize = 136.0;

/// Largura máxima da folha e do rodapé em tela larga (2026-11-29).
const maxSheetWidth = 640.0;

/// Fundo com retícula, a folha da lista (plano §4.8) e o rodapé que se adapta (#52). [onToggleCheck]
/// recebe o produto e o estado atual dele, para riscar ou tirar o risco. [onChange] é o "Mudar a
/// lista", no fim da folha. [onShare] é o "Enviar" (#67), no topo verde quando há o que comprar. Com
/// [hasHistory], o botão "O que já comprei" ([onHistory], #66) aparece no fim da folha ou na lista
/// vazia; com [canBuyFullVersion], o "Versão completa" ([onFullVersion], #88) também, depois dele; com
/// [hasSettings], o "Ajustes" ([onSettings], #89), no topo verde. Com [suggestion], o "Está faltando?"
/// (#64) fica no topo da folha, também na lista vazia. Comprando, a tela não apaga.
class ListContent extends StatelessWidget {
  const ListContent({
    required this.uiState,
    this.onToggleCheck,
    this.onAdd,
    this.onFinish,
    this.onChange,
    this.onShare,
    this.hasHistory = false,
    this.onHistory,
    this.canBuyFullVersion = false,
    this.onFullVersion,
    this.hasSettings = false,
    this.onSettings,
    this.suggestion,
    this.onAcceptSuggestion,
    this.onDismissSuggestion,
    super.key,
  });

  final ListUiState uiState;
  final void Function(ListItemId id, {required bool checked})? onToggleCheck;
  final VoidCallback? onAdd;
  final VoidCallback? onFinish;
  final VoidCallback? onChange;
  final VoidCallback? onShare;
  final bool hasHistory;
  final VoidCallback? onHistory;
  final bool canBuyFullVersion;
  final VoidCallback? onFullVersion;
  final bool hasSettings;
  final VoidCallback? onSettings;
  final SuggestionUi? suggestion;
  final ValueChanged<SuggestionUi>? onAcceptSuggestion;
  final ValueChanged<SuggestionUi>? onDismissSuggestion;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tokens = comic.tokens;
    final padding = MediaQuery.paddingOf(context);
    final state = uiState;
    final content = state is ListContentState ? state : null;
    final isShopping = content?.isShopping ?? false;
    final loading = state is ListLoading;

    final card = suggestion;
    Widget Function(EdgeInsets)? suggestionCard;
    if (card != null) {
      suggestionCard = (spacing) => Padding(
        padding: spacing,
        child: SuggestionCard(
          suggestion: card,
          onAccept: () => onAcceptSuggestion?.call(card),
          onDismiss: () => onDismissSuggestion?.call(card),
        ),
      );
    }
    final history = hasHistory ? onHistory : null;
    final fullVersion = canBuyFullVersion ? onFullVersion : null;
    final settings = hasSettings ? onSettings : null;
    final share = content?.canShare ?? false ? onShare : null;
    final hasTopBar = !loading && (share != null || settings != null);

    Widget body = ColoredBox(
      color: colors.background,
      child: Halftone(
        color: colors.halftoneDot,
        spacing: tokens.halftoneSpacing,
        child: Column(
          children: [
            if (hasTopBar) _ListTopBar(onShare: share, onSettings: settings),
            Expanded(
              child: Padding(
                // Sem a barra de cima, a folha começa abaixo da barra de status; sem o rodapé, acima da
                // barra de navegação.
                padding: EdgeInsets.only(
                  top: hasTopBar ? 0 : padding.top,
                  bottom: loading ? padding.bottom : 0,
                  left: padding.left,
                  right: padding.right,
                ),
                // Tela larga (tablet, celular deitado): a folha fica no meio, sem virar faixa (2026-11-29).
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: maxSheetWidth),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: SizedBox.expand(
                        child: ComicCard(
                          child: switch (state) {
                            ListLoading() => const SizedBox.expand(),
                            ListEmpty() => _EmptyList(
                              suggestion: suggestionCard,
                              onHistory: history,
                              onFullVersion: fullVersion,
                            ),
                            ListContentState() => _Sheet(
                              sections: state.sections,
                              onToggleCheck: onToggleCheck,
                              onChange: onChange,
                              onHistory: history,
                              onFullVersion: fullVersion,
                              suggestion: suggestionCard,
                            ),
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!loading)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxSheetWidth),
                  child: ListFooter(
                    isShopping: isShopping,
                    remaining: content?.remaining ?? 0,
                    onAdd: onAdd ?? () {},
                    onFinish: onFinish ?? () {},
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (isShopping) body = KeepScreenOn(child: body);
    return body;
  }
}

/// Topo verde da lista (2026-11-29), como o das outras telas: **Ajustes** à esquerda ([onSettings],
/// `null`: nada a ajustar) e **Enviar** à direita ([onShare], `null`: nada a comprar), botões
/// compactos ([TopBarButton], 2026-11-30) na cor de cima do verde. Sem nenhum dos dois, o topo não
/// aparece. Se os dois não cabem numa linha (letra grande, tela estreita), o **Enviar** desce.
class _ListTopBar extends StatelessWidget {
  const _ListTopBar({required this.onShare, required this.onSettings});

  final VoidCallback? onShare;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ColoredBox(
      color: context.comic.colors.primary,
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top,
          left: 8,
          right: 8,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxSheetWidth),
            // Sem espaço para os dois numa linha, o segundo desce, sem partir palavra.
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (onSettings != null)
                    TopBarButton(
                      text: strings.listSettings,
                      onPressed: onSettings!,
                      icon: const StrokeIcon('ic_settings'),
                    )
                  else
                    // Só o "Enviar": continua à direita.
                    const SizedBox.shrink(),
                  if (onShare != null)
                    TopBarButton(
                      text: strings.listShare,
                      onPressed: onShare!,
                      icon: const StrokeIcon('ic_send'),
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

/// A folha: o "Está faltando?" ([suggestion], #64) no topo, seções com o que falta e "Já peguei" no
/// fim. Riscar move o produto de seção.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.sections,
    required this.onToggleCheck,
    required this.onChange,
    required this.onHistory,
    required this.onFullVersion,
    required this.suggestion,
  });

  final List<SectionUi> sections;
  final void Function(ListItemId id, {required bool checked})? onToggleCheck;
  final VoidCallback? onChange;
  final VoidCallback? onHistory;
  final VoidCallback? onFullVersion;
  final Widget Function(EdgeInsets)? suggestion;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 16),
      children: [
        // "Está faltando?" (#64) antes da primeira seção.
        if (suggestion != null)
          suggestion!(const EdgeInsets.only(top: 8, right: 4, bottom: 8)),
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Title(section: section, strings: strings),
            ),
          ),
          for (final row in section.rows)
            ListItemRow(
              key: ValueKey(row.id.value),
              row: row,
              onToggleCheck: () =>
                  onToggleCheck?.call(row.id, checked: row.checked),
            ),
        ],
        // Longe do polegar, no fim da folha: mudar a lista é raro. Botões leves, com contorno fino e
        // sem sombra, para não competir com o "Adicionar" e o "Terminei" (2026-11-29).
        Padding(
          padding: const EdgeInsets.only(top: 28, right: 4),
          child: QuietButton(
            text: strings.listChange,
            onPressed: onChange ?? () {},
            icon: const StrokeIcon('ic_edit'),
          ),
        ),
        if (onHistory != null)
          Padding(
            padding: const EdgeInsets.only(top: 12, right: 4),
            child: _HistoryButton(onPressed: onHistory!),
          ),
        if (onFullVersion != null)
          Padding(
            padding: const EdgeInsets.only(top: 12, right: 4),
            child: _FullVersionButton(onPressed: onFullVersion!),
          ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.section, required this.strings});

  final SectionUi section;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) =>
      SectionTitle(text: sectionTitle(strings, section));
}

/// "Versão completa" (#88): abre a tela que explica e vende a versão completa.
class _FullVersionButton extends StatelessWidget {
  const _FullVersionButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => QuietButton(
    text: AppStrings.of(context).listFullVersion,
    onPressed: onPressed,
    icon: const StrokeIcon('ic_star'),
  );
}

/// "O que já comprei" (#66): abre o histórico.
class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => QuietButton(
    text: AppStrings.of(context).listHistory,
    onPressed: onPressed,
    icon: const StrokeIcon('ic_history'),
  );
}

/// Arte do ícone do app e "Mente Alerta" acima do título **Lista de Compras** (logo do plano §4.8),
/// e, por último, perto do botão do rodapé, "Toque em **Adicionar** para começar sua lista." (guia de
/// linguagem, 2026-11-29). O texto todo já é Lexend negrito, então o trecho em `<b>` ganha a cor de
/// destaque para se distinguir. Com histórico, embaixo, "O que já comprei" ([onHistory], #66): depois do
/// "Terminei", a lista costuma ficar vazia. Com letra grande, a folha rola em vez de cortar o texto. Com
/// [suggestion], o "Está faltando?" (#64) fica acima do logo. Na versão grátis, depois, "Versão
/// completa" ([onFullVersion], #88); o "Ajustes" fica no topo verde.
class _EmptyList extends StatelessWidget {
  const _EmptyList({
    required this.suggestion,
    required this.onHistory,
    required this.onFullVersion,
  });

  final Widget Function(EdgeInsets)? suggestion;
  final VoidCallback? onHistory;
  final VoidCallback? onFullVersion;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tokens = comic.tokens;
    final strings = AppStrings.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                // Depois do "Terminei" a lista costuma ficar vazia: a hora de perguntar o que está faltando.
                if (suggestion != null) suggestion!(EdgeInsets.zero),
                // Decorativa: o nome logo abaixo já diz o que é.
                Center(
                  child: SizedBox(
                    width: _logoSize,
                    height: _logoSize,
                    child: ComicBox(
                      shape: ComicShapes.largeShape,
                      background: colors.surface,
                      outline: colors.outline,
                      outlineWidth: tokens.thickOutline,
                      shadow: tokens.mediumShadow,
                      shadowColor: colors.shadow,
                      child: Image.asset(
                        'assets/images/logo_app.webp',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                // Nome da família pequeno, colado acima do título, como no logo.
                Column(
                  children: [
                    UppercaseText(
                      text: strings.appFamilyName,
                      style: comic.text.titleLarge,
                      color: colors.primary,
                    ),
                    UppercaseText(
                      text: strings.listTitle,
                      style: comic.text.displaySmall,
                      color: colors.onSurface,
                    ),
                  ],
                ),
                if (onHistory != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _HistoryButton(onPressed: onHistory!),
                  ),
                if (onFullVersion != null)
                  _FullVersionButton(onPressed: onFullVersion!),
                // Por último, perto do "Adicionar" do rodapé, que ele aponta (2026-11-29).
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: AccentText(
                    html: strings.listEmpty,
                    style: comic.text.bodyMedium.copyWith(
                      color: colors.onSurface,
                    ),
                    accent: colors.primary,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
