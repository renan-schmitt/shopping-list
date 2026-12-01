import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/components/back_to_list_button.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/components/labeled_text_field.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/edit/edit_view_model.dart';
import 'package:lista_de_compras/ui/list/quantity_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _productIconSize = 64.0;
const _sectionIconSize = 40.0;

/// Edição do produto [id] (#55, plano §1.1): ocupa a tela toda, por cima da lista, como a de
/// adicionar. [onClose] volta para a lista e diz como a edição acabou: mudou, não mudou ou o produto
/// saiu da lista (com o nome, para o aviso "Feijão saiu da lista."). O rascunho é gravado ao sair,
/// quando o app vai para segundo plano e quando a tela é fechada por fora.
class EditScreen extends ConsumerStatefulWidget {
  const EditScreen({required this.id, required this.onClose, super.key});

  final ListItemId id;
  final ValueChanged<EditOutcome> onClose;

  @override
  ConsumerState<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends ConsumerState<EditScreen> {
  late final EditViewModel _viewModel = ref.read(
    editViewModelProvider.notifier,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _viewModel.onSave);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _viewModel.open(widget.id),
    );
  }

  @override
  void didUpdateWidget(EditScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _viewModel.open(widget.id);
  }

  @override
  void dispose() {
    // Fechada por fora (uma lista chegou pelo "Compartilhar", #135): o rascunho também é gravado.
    _viewModel.onSave();
    _lifecycle.dispose();
    super.dispose();
  }

  void _close() => widget.onClose(_viewModel.onClose());

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(editViewModelProvider);
    ref.listen(editViewModelProvider, (previous, next) {
      if (next is EditClosed) {
        // Consome o fechamento: o próximo produto aberto não pode herdar o aviso deste.
        _viewModel.onClosedHandled();
        final name = next.removedName;
        widget.onClose(
          name == null ? const EditUnchanged() : EditRemoved(name),
        );
      }
    });
    final choosing = uiState is EditEditing && uiState.choosingSection;
    return BackHandler(
      // Na escolha da seção, o voltar do celular volta para a edição, não para a lista.
      onBack: () => choosing
          ? _viewModel.onChoosingSectionChange(choosing: false)
          : _close(),
      child: EditContent(
        uiState: uiState,
        onNameChange: _viewModel.onNameChange,
        onDetailChange: _viewModel.onDetailChange,
        onIncrease: _viewModel.onIncrease,
        onDecrease: _viewModel.onDecrease,
        onChooseSection: () =>
            _viewModel.onChoosingSectionChange(choosing: true),
        onSectionSelect: _viewModel.onSectionSelect,
        onChooseSectionDismiss: () =>
            _viewModel.onChoosingSectionChange(choosing: false),
        onRemove: _viewModel.onRemove,
        onClose: _close,
      ),
    );
  }
}

/// Topo verde com "Voltar"; embaixo, no papel: nome com o ícone do produto, quantidade com **Menos** /
/// **Mais** em verde, detalhe, a seção com **Mudar de seção** (#56) e, por último, **Tirar da lista** em
/// destaque, com o cesto de lixo do "Jogar a lista fora" (#124). Não existe "Salvar". O teclado só abre
/// quando a pessoa toca num campo, para não cobrir os botões.
///
/// Escolhendo a seção (`EditEditing.choosingSection`), a tela troca para a lista das seções, com
/// **Voltar para o produto** no topo.
///
/// [inReview]: produto da conferência **Lista recebida** (#136), que ainda não está na lista. O topo
/// diz "Voltar para a lista recebida" e não há **Tirar da lista**: a lixeira fica na conferência.
class EditContent extends StatefulWidget {
  const EditContent({
    required this.uiState,
    this.onNameChange,
    this.onDetailChange,
    this.onIncrease,
    this.onDecrease,
    this.onChooseSection,
    this.onSectionSelect,
    this.onChooseSectionDismiss,
    this.onRemove,
    this.onClose,
    this.inReview = false,
    super.key,
  });

  final EditUiState uiState;
  final ValueChanged<String>? onNameChange;
  final ValueChanged<String>? onDetailChange;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final VoidCallback? onChooseSection;
  final ValueChanged<String>? onSectionSelect;
  final VoidCallback? onChooseSectionDismiss;
  final VoidCallback? onRemove;
  final VoidCallback? onClose;
  final bool inReview;

  @override
  State<EditContent> createState() => _EditContentState();
}

class _EditContentState extends State<EditContent> {
  late final SyncedTextController _name = SyncedTextController('');
  late final SyncedTextController _detail = SyncedTextController('');

  @override
  void dispose() {
    _name.dispose();
    _detail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    final state = widget.uiState;
    final choosing = state is EditEditing && state.choosingSection;
    if (state is EditEditing) {
      _name.sync(state.name);
      _detail.sync(state.detail);
    }
    final media = MediaQuery.of(context);
    final ime = media.viewInsets.bottom;
    return ColoredBox(
      color: comic.colors.surface,
      child: Column(
        children: [
          GreenTopBar(
            child: BackToListButton(
              onPressed:
                  (choosing ? widget.onChooseSectionDismiss : widget.onClose) ??
                  () {},
              text: choosing
                  ? strings.editSectionBack
                  : widget.inReview
                  ? strings.reviewEditBack
                  : strings.backToList,
            ),
          ),
          if (state is EditEditing && choosing)
            Expanded(
              child: _ScrollingBody(
                imeInset: 0,
                children: [
                  _SectionChoice(
                    state: state,
                    onSectionSelect: widget.onSectionSelect ?? (_) {},
                  ),
                ],
              ),
            )
          else if (state is EditEditing)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: ime),
                child: _ScrollingBody(
                  imeInset: ime,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: LabeledTextField(
                            label: strings.editNameLabel,
                            controller: _name,
                            onChanged: widget.onNameChange,
                          ),
                        ),
                        CatalogIconImage(state.icon, size: _productIconSize),
                      ],
                    ),
                    _QuantityStepper(
                      quantity: state.quantity,
                      canDecrease: state.canDecrease,
                      onIncrease: widget.onIncrease ?? () {},
                      onDecrease: widget.onDecrease ?? () {},
                    ),
                    LabeledTextField(
                      label: strings.editDetailLabel,
                      controller: _detail,
                      onChanged: widget.onDetailChange,
                      placeholder: strings.editDetailHint,
                    ),
                    if (state.section != null)
                      _CurrentSection(
                        section: state.section!,
                        onChooseSection: widget.onChooseSection ?? () {},
                      ),
                    if (!widget.inReview)
                      SecondaryButton(
                        text: strings.editRemove,
                        onPressed: widget.onRemove ?? () {},
                        icon: const StrokeIcon('ic_trash'),
                        prominent: true,
                      ),
                  ],
                ),
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// Corpo da tela, abaixo do topo verde, com rolagem.
class _ScrollingBody extends StatelessWidget {
  const _ScrollingBody({required this.children, required this.imeInset});

  final List<Widget> children;

  /// Quanto do teclado já foi tirado de baixo: a barra de navegação só soma o que sobra dele.
  final double imeInset;

  @override
  Widget build(BuildContext context) {
    final nav = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        24 + (nav - imeInset).clamp(0, double.infinity),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: children,
      ),
    );
  }
}

/// "Seção" (#56): a seção onde o produto fica na lista, com o ícone ao lado do nome, e embaixo o
/// **Mudar de seção**.
class _CurrentSection extends StatelessWidget {
  const _CurrentSection({required this.section, required this.onChooseSection});

  final EditSectionUi section;
  final VoidCallback onChooseSection;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        UppercaseText(
          text: strings.editSectionLabel,
          style: comic.text.labelLarge,
          color: comic.colors.onSurface,
          textAlign: TextAlign.start,
        ),
        Row(
          spacing: 12,
          children: [
            CatalogIconImage(section.icon, size: _sectionIconSize),
            Expanded(
              child: Text(
                section.name,
                style: comic.text.bodyLarge.copyWith(
                  color: comic.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
        SecondaryButton(
          text: strings.editSectionChange,
          onPressed: onChooseSection,
        ),
      ],
    );
  }
}

/// Escolha da seção (#56): "Em qual seção fica?" e as seções do mercado, na ordem, uma por linha,
/// com o ícone ao lado do nome. A seção atual tem o ✓ e "Está aqui" — o estado nunca fica só na cor.
class _SectionChoice extends StatelessWidget {
  const _SectionChoice({required this.state, required this.onSectionSelect});

  final EditEditing state;
  final ValueChanged<String> onSectionSelect;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          strings.editSectionTitle,
          style: comic.text.headlineSmall.copyWith(
            color: comic.colors.onSurface,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            for (final section in state.sections)
              _SectionOption(
                section: section,
                selected: section.id == state.section?.id,
                onTap: () => onSectionSelect(section.id),
              ),
          ],
        ),
      ],
    );
  }
}

class _SectionOption extends StatelessWidget {
  const _SectionOption({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final EditSectionUi section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tokens = comic.tokens;
    final strings = AppStrings.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ComicBox(
        shape: ComicShapes.mediumShape,
        background: colors.surface,
        outline: colors.outline,
        outlineWidth: selected ? tokens.thickOutline : tokens.thinOutline,
        shadow: 0,
        shadowColor: colors.shadow,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tokens.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              spacing: 12,
              children: [
                CatalogIconImage(section.icon, size: _sectionIconSize),
                // "Está aqui" fica embaixo do nome: ao lado, a fonte em 200% partiria as palavras.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        section.name,
                        style: comic.text.bodyLarge.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      if (selected)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            AppIcon(
                              'ic_check',
                              color: colors.primary,
                              size: _sectionIconSize / 2,
                            ),
                            Flexible(
                              child: Text(
                                strings.editSectionCurrent,
                                style: comic.text.bodyMedium.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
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

/// "Quantidade": a quantidade numa linha ("2 litros"; sem quantidade, 1) e, embaixo, **Menos** e
/// **Mais** lado a lado, verdes como o botão principal (#124) e da mesma altura — com três colunas,
/// a fonte em 200% cortaria as palavras.
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.canDecrease,
    required this.onIncrease,
    required this.onDecrease,
  });

  final Quantity? quantity;
  final bool canDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tokens = comic.tokens;
    final strings = AppStrings.of(context);
    final text = formatQuantity(
      quantity ?? Quantity(1),
      strings,
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        UppercaseText(
          text: strings.editQuantityLabel,
          style: comic.text.labelLarge,
          color: colors.onSurface,
          textAlign: TextAlign.start,
        ),
        ComicBox(
          shape: ComicShapes.mediumShape,
          background: colors.surface,
          outline: colors.outline,
          outlineWidth: tokens.thinOutline,
          shadow: 0,
          shadowColor: colors.shadow,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tokens.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Center(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: comic.text.bodyLarge.copyWith(color: colors.onSurface),
                ),
              ),
            ),
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(
                child: PrimaryButton(
                  text: strings.editLess,
                  onPressed: onDecrease,
                  icon: const StrokeIcon('ic_remove'),
                  enabled: canDecrease,
                ),
              ),
              Expanded(
                child: PrimaryButton(
                  text: strings.editMore,
                  onPressed: onIncrease,
                  icon: const StrokeIcon('ic_add'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
