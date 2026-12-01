import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/ui/add/add_models.dart';
import 'package:lista_de_compras/ui/add/add_view_model.dart';
import 'package:lista_de_compras/ui/add/review_items.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/components/back_to_list_button.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_box.dart';
import 'package:lista_de_compras/ui/components/comic_card.dart';
import 'package:lista_de_compras/ui/components/labeled_text_field.dart';
import 'package:lista_de_compras/ui/components/undo_notice.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/edit/edit_screen.dart';
import 'package:lista_de_compras/ui/list/list_item_row.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:lista_de_compras/ui/list/quantity_text.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _plusSize = 36.0;
const _optionIconSize = 44.0;
const _addedDividerWidth = 2.0;

/// Tela de adicionar digitando (#53, plano §1.2) ou falando (#60): ocupa a tela toda, por cima da
/// lista. [onClose] volta para a lista, pelo botão "Voltar" ou pelo voltar do celular.
///
/// O pedido de microfone do sistema sai daqui, quando o [AddViewModel] pede ([VoiceAskingPermission]).
/// Se o app sai da tela durante a escuta, o microfone fecha.
///
/// **Colar a lista** (#68) só aparece com texto na área de transferência; o texto só é lido no toque.
/// Na conferência, o voltar do celular é o **Deixa pra lá**.
///
/// [receivedText] é a lista que chegou pelo "Compartilhar" do celular (#135): abre a conferência e
/// [onReceivedTextConsume] avisa que ela já foi lida, para não abrir de novo.
class AddScreen extends ConsumerStatefulWidget {
  const AddScreen({
    required this.onClose,
    this.receivedText,
    this.onReceivedTextConsume,
    super.key,
  });

  final VoidCallback onClose;
  final String? receivedText;
  final VoidCallback? onReceivedTextConsume;

  @override
  ConsumerState<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends ConsumerState<AddScreen> {
  late final AddViewModel _viewModel = ref.read(addViewModelProvider.notifier);
  final NoticeController _notices = NoticeController();
  late final AppLifecycleListener _lifecycle;
  bool _hasCopiedText = false;
  bool _shownRemoval = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: _viewModel.onSpeakRelease,
      onResume: _checkClipboard,
    );
    unawaited(_checkClipboard());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.onOpen();
      _consumeReceivedText();
    });
  }

  @override
  void didUpdateWidget(AddScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.receivedText != null &&
        widget.receivedText != oldWidget.receivedText) {
      _consumeReceivedText();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _notices.dispose();
    super.dispose();
  }

  /// Se a área de transferência tem texto, sem ler o conteúdo: o sistema não mostra o aviso de "colou".
  Future<void> _checkClipboard() async {
    final has = await Clipboard.hasStrings();
    if (mounted && has != _hasCopiedText) setState(() => _hasCopiedText = has);
  }

  void _consumeReceivedText() {
    final text = widget.receivedText;
    if (text == null) return;
    unawaited(_viewModel.paste.onShared(text));
    widget.onReceivedTextConsume?.call();
  }

  /// O texto copiado; lido só quando a pessoa toca em **Colar a lista**. Nunca vai para log.
  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null) await _viewModel.paste.onPaste(text);
  }

  void _close() {
    _viewModel.onClose();
    widget.onClose();
  }

  Future<void> _showRemoval(String name) async {
    final strings = AppStrings.of(context);
    final result = await _notices.showUndo(
      strings.listItemRemoved(_capitalized(name)),
    );
    await _viewModel.removal.onNoticeClosed(
      undo: result == NoticeResult.action,
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(addViewModelProvider);
    final added = ref.watch(addedProvider).value ?? const [];
    final usual = ref.watch(usualProductsProvider).value ?? const [];
    ref
      ..listen(addViewModelProvider.select((state) => state.voice), (
        previous,
        next,
      ) {
        if (next is VoiceAskingPermission) {
          unawaited(_viewModel.onMicrophonePermissionRequest());
        }
      })
      ..listen(removedProvider, (previous, next) {
        final name = next.value;
        if (name != null) {
          _shownRemoval = true;
          unawaited(_showRemoval(name));
        } else if (_shownRemoval) {
          _shownRemoval = false;
          _notices.dismissCurrent();
        }
      });
    final review = uiState.review;
    return BackHandler(
      onBack: _close,
      child: BackHandler(
        enabled: review != null,
        onBack: _viewModel.paste.onDismiss,
        child: BackHandler(
          enabled: review?.editing != null,
          onBack: _viewModel.paste.onEditClose,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AddContent(
                uiState: uiState,
                added: added,
                usual: usual,
                onAddUsual: _viewModel.usual.onAdd,
                canSpeak: _viewModel.canSpeak,
                onQueryChange: _viewModel.onQueryChange,
                onAdd: _viewModel.onAdd,
                onSubmit: _viewModel.onSubmit,
                onAddMore: _viewModel.onAddMore,
                onKeepAsIs: _viewModel.onKeepAsIs,
                onSpeakPress: _viewModel.onSpeakPress,
                onSpeakRelease: (short) =>
                    _viewModel.onSpeakRelease(short: short),
                onAcceptNotice: () => _viewModel.onNoticeAnswer(accepted: true),
                onDeclineNotice: () =>
                    _viewModel.onNoticeAnswer(accepted: false),
                onRemoveItem: _viewModel.removal.remove,
                canPaste: _hasCopiedText,
                onPaste: _paste,
                onReviewRemove: _viewModel.paste.onRemove,
                onReviewConfirm: _viewModel.paste.onConfirm,
                onReviewDismiss: _viewModel.paste.onDismiss,
                reviewEdit: ReviewEditActions(
                  onOpen: _viewModel.paste.onEdit,
                  onNameChange: _viewModel.paste.onEditName,
                  onDetailChange: _viewModel.paste.onEditDetail,
                  onIncrease: _viewModel.paste.onEditIncrease,
                  onDecrease: _viewModel.paste.onEditDecrease,
                  onClose: _viewModel.paste.onEditClose,
                ),
                onClose: _close,
              ),
              UndoNoticeHost(controller: _notices, avoidKeyboard: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mudar um produto da conferência (#136): [onOpen] abre a edição do produto tocado; as outras são
/// as da tela de edição, e [onClose] volta para a conferência.
class ReviewEditActions {
  const ReviewEditActions({
    this.onOpen,
    this.onNameChange,
    this.onDetailChange,
    this.onIncrease,
    this.onDecrease,
    this.onClose,
  });

  final ValueChanged<AddOptionUi>? onOpen;
  final ValueChanged<String>? onNameChange;
  final ValueChanged<String>? onDetailChange;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final VoidCallback? onClose;
}

/// Topo verde com "Voltar", o campo "Digite ou fale o que quer comprar." e, se o celular tem voz
/// ([canSpeak]), o botão **Falar**. Com busca, as opções aparecem embaixo, no mesmo verde do topo, cada
/// uma numa caixa de papel. Sem busca, no papel: o aviso do que entrou ("Adicionado: Leite."), **Você
/// costuma comprar** ([usual], #65, só com o campo vazio) e a lista **Adicionados** ([added], #122),
/// para a pessoa ver que o produto entrou. O campo abre com o teclado. Com o produto repetido (#54), a
/// pergunta toma o lugar do aviso e das opções até a pessoa responder; o mesmo vale para a explicação
/// do microfone e a escuta (#60), que escondem o teclado. Depois de um recado que sugere escrever, o
/// teclado volta.
class AddContent extends StatefulWidget {
  const AddContent({
    required this.uiState,
    this.added = const [],
    this.usual = const [],
    this.onAddUsual,
    this.canSpeak = false,
    this.onQueryChange,
    this.onAdd,
    this.onSubmit,
    this.onAddMore,
    this.onKeepAsIs,
    this.onSpeakPress,
    this.onSpeakRelease,
    this.onAcceptNotice,
    this.onDeclineNotice,
    this.onRemoveItem,
    this.canPaste = false,
    this.onPaste,
    this.onReviewRemove,
    this.onReviewConfirm,
    this.onReviewDismiss,
    this.reviewEdit = const ReviewEditActions(),
    this.onClose,
    super.key,
  });

  final AddUiState uiState;
  final List<ListRowUi> added;
  final List<UsualUi> usual;
  final ValueChanged<UsualUi>? onAddUsual;
  final bool canSpeak;
  final ValueChanged<String>? onQueryChange;
  final ValueChanged<AddOptionUi>? onAdd;
  final VoidCallback? onSubmit;
  final VoidCallback? onAddMore;
  final VoidCallback? onKeepAsIs;
  final VoidCallback? onSpeakPress;
  final void Function(bool short)? onSpeakRelease;
  final VoidCallback? onAcceptNotice;
  final VoidCallback? onDeclineNotice;
  final ValueChanged<ListRowUi>? onRemoveItem;
  final bool canPaste;
  final VoidCallback? onPaste;
  final ValueChanged<AddOptionUi>? onReviewRemove;
  final VoidCallback? onReviewConfirm;
  final VoidCallback? onReviewDismiss;
  final ReviewEditActions reviewEdit;
  final VoidCallback? onClose;

  @override
  State<AddContent> createState() => _AddContentState();
}

class _AddContentState extends State<AddContent> {
  final SyncedTextController _query = SyncedTextController('');
  final FocusNode _focus = FocusNode();
  VoiceUi? _lastVoice;
  bool _hadReview = false;

  @override
  void initState() {
    super.initState();
    _lastVoice = widget.uiState.voice;
    // O campo abre com o teclado, só na primeira vez que a tela aparece: voltar da edição de um
    // produto da conferência (#136) não pode abrir o teclado por cima dela.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(AddContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    final voice = widget.uiState.voice;
    if (voice != _lastVoice) {
      _lastVoice = voice;
      _moveFocusFor(voice);
    }
    // Conferindo, o teclado sai da frente.
    final hasReview = widget.uiState.review != null;
    if (hasReview && !_hadReview) _focus.unfocus();
    _hadReview = hasReview;
  }

  /// O teclado na voz: a explicação e a escuta o escondem; depois de um recado que sugere escrever, ele
  /// volta. "Não entendi" deixa como está.
  void _moveFocusFor(VoiceUi? voice) {
    switch (voice) {
      case null:
      case VoiceMessage(kind: VoiceMessageKind.notUnderstood):
        break;
      case VoiceMessage():
        _focus.requestFocus();
      default:
        _focus.unfocus();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final state = widget.uiState;
    final review = state.review;
    final editing = review?.editing;
    _query.sync(state.query);
    final searching = state.showsOptions;
    final media = MediaQuery.of(context);
    final ime = media.viewInsets.bottom;
    final nav = media.padding.bottom;
    final voice = state.voice;
    final repeated = state.repeated;

    final items = <Widget>[];
    if (voice is VoiceNotice) {
      items.add(
        _VoiceNotice(
          onAccept: widget.onAcceptNotice ?? () {},
          onDecline: widget.onDeclineNotice ?? () {},
        ),
      );
    } else if (voice is VoiceListening) {
      items.add(_Listening(listening: voice));
    } else if (review != null) {
      items.addAll(
        reviewItems(
          review: review,
          onRemove: widget.onReviewRemove ?? (_) {},
          onEdit: widget.reviewEdit.onOpen ?? (_) {},
        ),
      );
    } else if (repeated != null) {
      items.add(
        _RepeatedQuestion(
          name: repeated.name,
          onAddMore: widget.onAddMore ?? () {},
          onKeepAsIs: widget.onKeepAsIs ?? () {},
        ),
      );
    } else if (searching) {
      items.addAll(_options(state));
    } else {
      items.addAll(_idle(state));
    }
    items.add(SizedBox(height: (nav - ime).clamp(0, double.infinity)));

    final addColumn = Column(
      children: [
        _AddTopBar(
          controller: _query,
          focusNode: _focus,
          speak: _speakButton(voice),
          onQueryChange: widget.onQueryChange ?? (_) {},
          onSubmit: widget.onSubmit ?? () {},
          onSpeakPress: widget.onSpeakPress ?? () {},
          onSpeakRelease: widget.onSpeakRelease ?? (_) {},
          onClose: widget.onClose ?? () {},
        ),
        Expanded(
          child: ColoredBox(
            color: searching ? colors.primary : colors.surface,
            child: Padding(
              padding: EdgeInsets.only(bottom: ime),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) => items[index],
              ),
            ),
          ),
        ),
        if (review != null)
          ReviewButtons(
            count: review.items.length,
            onConfirm: widget.onReviewConfirm ?? () {},
            onDismiss: widget.onReviewDismiss ?? () {},
          ),
      ],
    );
    return ColoredBox(
      color: colors.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Fora do "if" da edição: ao voltar para a conferência, a rolagem continua onde estava e o
          // teclado não reabre.
          Offstage(
            offstage: editing != null,
            child: TickerMode(enabled: editing == null, child: addColumn),
          ),
          if (editing != null)
            EditContent(
              uiState: editing.draft,
              onNameChange: widget.reviewEdit.onNameChange,
              onDetailChange: widget.reviewEdit.onDetailChange,
              onIncrease: widget.reviewEdit.onIncrease,
              onDecrease: widget.reviewEdit.onDecrease,
              onClose: widget.reviewEdit.onClose,
              inReview: true,
            ),
        ],
      ),
    );
  }

  /// Sem voz no celular, ou com a explicação na tela, o botão some.
  _SpeakButton? _speakButton(VoiceUi? voice) {
    if (!widget.canSpeak || voice is VoiceNotice) return null;
    return voice is VoiceListening ? _SpeakButton.listening : _SpeakButton.idle;
  }

  /// Sem busca nem pergunta: o recado da voz ou do texto colado, o aviso do que entrou, **Colar a lista**
  /// (`null` sem texto copiado), "Você costuma comprar" e "Adicionados".
  List<Widget> _idle(AddUiState state) {
    final voice = state.voice;
    final usual = state.query.isEmpty ? widget.usual : const <UsualUi>[];
    final onPaste = widget.canPaste && state.query.isEmpty
        ? widget.onPaste
        : null;
    return [
      if (voice is VoiceMessage) _VoiceMessageText(message: voice),
      if (state.pastedNothing != null)
        _PastedNothing(source: state.pastedNothing!),
      _AddedNotice(added: state.lastAdded),
      if (onPaste != null) _PasteButton(onPaste: onPaste),
      ..._usualList(usual),
      ..._addedList(widget.added),
    ];
  }

  /// "Você costuma comprar" (#65): só o título e os produtos, sem número em cada um (plano §3.4), no
  /// mesmo cartão das opções da busca. Um toque põe o produto na lista.
  List<Widget> _usualList(List<UsualUi> usual) {
    if (usual.isEmpty) return const [];
    final comic = context.comic;
    return [
      _OptionsTitle(
        AppStrings.of(context).addUsualTitle,
        color: comic.colors.onSurface,
      ),
      for (final item in usual)
        _OptionCard(
          icon: item.icon,
          onTap: () => widget.onAddUsual?.call(item),
          children: [
            Text(
              item.name.toUpperCase(),
              style: comic.text.bodyLarge.copyWith(
                color: comic.colors.onSurface,
              ),
            ),
          ],
        ),
    ];
  }

  /// "Adicionados" (#122): o que entrou desde que a tela abriu, o mais recente no topo, sem seções. A
  /// lixeira de cada linha tira o produto da lista, com o aviso e **Desfazer** (2026-11-23); mudar o
  /// produto fica na lista.
  List<Widget> _addedList(List<ListRowUi> added) {
    if (added.isEmpty) return const [];
    return [
      _OptionsTitle(
        AppStrings.of(context).addAddedTitle,
        color: context.comic.colors.onSurface,
      ),
      for (final row in added)
        TrashRow(
          name: row.name,
          detail: row.detail,
          quantity: row.quantity,
          icon: row.icon,
          checked: row.checked,
          onRemove: () => widget.onRemoveItem?.call(row),
        ),
    ];
  }

  /// Os produtos achados e, depois, a opção de pôr o texto como está, no verde do topo.
  List<Widget> _options(AddUiState state) {
    final strings = AppStrings.of(context);
    final unknown = state.unknown;
    final onAdd = widget.onAdd ?? (_) {};
    return [
      if (state.found.isNotEmpty) ...[
        _OptionsTitle(strings.addFound, color: context.comic.colors.onPrimary),
        // Só batidas aproximadas ("nescau" → Nescafé): o texto como está vem primeiro (2026-11-23).
        if (unknown != null && state.unknownFirst)
          _OptionButton(
            option: unknown,
            unknown: true,
            onTap: () => onAdd(unknown),
          ),
        for (final option in state.found)
          _OptionButton(
            option: option,
            unknown: false,
            onTap: () => onAdd(option),
          ),
      ],
      if (unknown != null && (state.found.isEmpty || !state.unknownFirst)) ...[
        if (state.found.isEmpty) const _NothingFound(),
        _OptionButton(
          option: unknown,
          unknown: true,
          onTap: () => onAdd(unknown),
        ),
      ],
    ];
  }
}

/// Botão de voz no topo: parado ("Segure para falar.") ou com o microfone aberto ("Terminei").
enum _SpeakButton { idle, listening }

/// Topo verde: "Voltar", o campo e, se o celular tem voz ([speak]), o botão de segurar para falar
/// (#123). Ele fica no mesmo lugar durante a escuta, para o dedo não perder o botão.
class _AddTopBar extends StatelessWidget {
  const _AddTopBar({
    required this.controller,
    required this.focusNode,
    required this.speak,
    required this.onQueryChange,
    required this.onSubmit,
    required this.onSpeakPress,
    required this.onSpeakRelease,
    required this.onClose,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final _SpeakButton? speak;
  final ValueChanged<String> onQueryChange;
  final VoidCallback onSubmit;
  final VoidCallback onSpeakPress;
  final void Function(bool short) onSpeakRelease;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return ColoredBox(
      color: comic.colors.primary,
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: MediaQuery.paddingOf(context).top + 12,
          bottom: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BackToListButton(onPressed: onClose),
            ),
            LabeledTextField(
              label: strings.addSearchLabel,
              controller: controller,
              focusNode: focusNode,
              onChanged: onQueryChange,
              labelColor: comic.colors.onPrimary,
              uppercaseLabel: false,
              showCursorIcon: true,
              onSubmitted: onSubmit,
            ),
            if (speak != null) ...[
              Text(
                strings.addSpeakHint,
                style: comic.text.labelLarge.copyWith(
                  color: comic.colors.onPrimary,
                ),
              ),
              HoldButton(
                text: speak == _SpeakButton.listening
                    ? strings.addVoiceDone
                    : strings.addSpeak,
                onPress: onSpeakPress,
                onRelease: ({required short}) => onSpeakRelease(short),
                icon: const StrokeIcon('ic_mic'),
                held: speak == _SpeakButton.listening,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Copiou uma lista no WhatsApp?" e **Colar a lista** (#68), no papel, acima de "Adicionados".
class _PasteButton extends StatelessWidget {
  const _PasteButton({required this.onPaste});

  final VoidCallback onPaste;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            strings.addPasteHint,
            style: comic.text.bodyMedium.copyWith(
              color: comic.colors.onSurface,
            ),
          ),
          SecondaryButton(
            text: strings.addPaste,
            onPressed: onPaste,
            icon: const StrokeIcon('ic_paste'),
          ),
        ],
      ),
    );
  }
}

/// "Não achei produtos no texto copiado.".
class _PastedNothing extends StatelessWidget {
  const _PastedNothing({required this.source});

  final PasteSource source;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final comic = context.comic;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        source == PasteSource.copied
            ? strings.addPasteNothing
            : strings.addSharedNothing,
        style: comic.text.bodyLarge.copyWith(color: comic.colors.onSurface),
      ),
    );
  }
}

/// "Adicionado: Leite." (ou "Adicionado de novo: Leite.", depois do "Sim, mais um"). Some quando a
/// pessoa volta a digitar.
class _AddedNotice extends StatelessWidget {
  const _AddedNotice({required this.added});

  final AddedUi? added;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final comic = context.comic;
    final added = this.added;
    final text = added == null || added.count == 0
        ? null
        : added.count > 1
        ? strings.addAddedMany(added.count)
        : added.again
        ? strings.addAddedAgain(_capitalized(added.name))
        : strings.addAdded(_capitalized(added.name));
    final already = added?.alreadyOnList ?? const <String>[];
    final alreadyText = already.isEmpty
        ? null
        : already.length == 1
        ? strings.addAlreadyOnList(_capitalized(already.single))
        : strings.addAlreadyOnListMany(already.length);
    return Padding(
      padding: EdgeInsets.only(top: added == null ? 0 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          for (final line in [text, alreadyText].nonNulls)
            Text(
              line,
              style: comic.text.bodyMedium.copyWith(
                color: comic.colors.primary,
              ),
            ),
        ],
      ),
    );
  }
}

/// "Leite já está na lista. Quer mais um?" com **Sim, mais um** e **Não** lado a lado, da mesma altura
/// (#54, protótipo navegável). Com fonte grande, o texto dos botões quebra a linha.
class _RepeatedQuestion extends StatelessWidget {
  const _RepeatedQuestion({
    required this.name,
    required this.onAddMore,
    required this.onKeepAsIs,
  });

  final String name;
  final VoidCallback onAddMore;
  final VoidCallback onKeepAsIs;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: comic.tokens.largeShadow),
      child: ComicCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                strings.addAlreadyThere(_capitalized(name)),
                style: comic.text.bodyLarge.copyWith(
                  color: comic.colors.onSurface,
                ),
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        text: strings.addMoreOne,
                        onPressed: onAddMore,
                      ),
                    ),
                    // Mesma letra do "Sim, mais um" (#122), no papel para não parecer a ação principal.
                    Expanded(
                      child: SecondaryButton(
                        text: strings.addKeepAsIs,
                        onPressed: onKeepAsIs,
                        prominent: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Explicação antes do pedido de microfone, só na primeira vez (#60, #123, plano §3.3): **Usar o
/// microfone** e **Escrever**, um embaixo do outro, em largura total.
class _VoiceNotice extends StatelessWidget {
  const _VoiceNotice({required this.onAccept, required this.onDecline});

  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: comic.tokens.largeShadow),
      child: ComicCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                strings.addVoiceNotice,
                style: comic.text.bodyLarge.copyWith(
                  color: comic.colors.onSurface,
                ),
              ),
              PrimaryButton(
                text: strings.addVoiceNoticeYes,
                onPressed: onAccept,
                icon: const StrokeIcon('ic_mic'),
              ),
              SecondaryButton(
                text: strings.addVoiceNoticeNo,
                onPressed: onDecline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Microfone aberto: "Estou ouvindo. Pode falar.", cada trecho entendido numa linha e, por último, o
/// texto que está aparecendo. Soltar o botão fecha o microfone (#123).
class _Listening extends StatelessWidget {
  const _Listening({required this.listening});

  final VoiceListening listening;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final strings = AppStrings.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: comic.tokens.largeShadow),
      child: ComicCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                strings.addVoiceListening,
                style: comic.text.bodyLarge.copyWith(color: colors.primary),
              ),
              for (final heard in listening.heard)
                Text(
                  heard,
                  style: comic.text.bodyLarge.copyWith(color: colors.onSurface),
                ),
              if (listening.partial.isNotEmpty)
                Text(
                  listening.partial,
                  style: comic.text.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Recado depois da escuta.
class _VoiceMessageText extends StatelessWidget {
  const _VoiceMessageText({required this.message});

  final VoiceMessage message;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final comic = context.comic;
    final text = switch (message.kind) {
      VoiceMessageKind.notUnderstood => strings.addVoiceNotUnderstood,
      VoiceMessageKind.noInternet => strings.addVoiceNoInternet,
      VoiceMessageKind.noMicrophone => strings.addVoiceNoMicrophone,
      VoiceMessageKind.unavailable => strings.addVoiceUnavailable,
      VoiceMessageKind.holdToSpeak => strings.addVoiceHold,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text,
        style: comic.text.bodyLarge.copyWith(color: comic.colors.onSurface),
      ),
    );
  }
}

class _OptionsTitle extends StatelessWidget {
  const _OptionsTitle(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: UppercaseText(
        text: text,
        style: context.comic.text.labelLarge,
        color: color,
      ),
    ),
  );
}

class _NothingFound extends StatelessWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        AppStrings.of(context).addNothingFound,
        style: comic.text.bodyMedium.copyWith(color: comic.colors.onPrimary),
      ),
    );
  }
}

/// Opção da busca: "+" → nome (com detalhe e quantidade) → ícone do produto, num cartão de no mínimo
/// 72dp. Nome longo quebra a linha. O produto desconhecido aparece como frase, em caixa normal: "Pôr
/// “bergamota” na lista".
class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.option,
    required this.unknown,
    required this.onTap,
  });

  final AddOptionUi option;
  final bool unknown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    final named = option.detail == null
        ? option.name
        : strings.listItemNameWithDetail(option.name, option.detail!);
    final name = unknown ? strings.addUnknown(named) : named;
    final quantity = option.quantity == null
        ? null
        : formatQuantity(
            option.quantity!,
            strings,
            Localizations.localeOf(context).toLanguageTag(),
          );
    return _OptionCard(
      icon: option.icon,
      onTap: onTap,
      children: [
        Text(
          unknown ? name : name.toUpperCase(),
          style: (unknown ? comic.text.bodyMedium : comic.text.bodyLarge)
              .copyWith(color: comic.colors.onSurface),
        ),
        if (quantity != null) QuantityBadge(text: quantity),
      ],
    );
  }
}

/// Cartão de pôr na lista: "+" → [children] (o nome, que quebra a linha) → [icon], com no mínimo 72dp.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.onTap,
    required this.children,
  });

  final CatalogIcon icon;
  final VoidCallback onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final tokens = comic.tokens;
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
          constraints: BoxConstraints(
            minHeight: tokens.minRowHeight,
            minWidth: double.infinity,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              spacing: 12,
              children: [
                AppIcon('ic_add', color: colors.primary, size: _plusSize),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: children,
                  ),
                ),
                CatalogIconImage(icon, size: _optionIconSize),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Linha com nome (com [detail] e [quantity]) → ícone → lixeira, de "Adicionados" e da conferência
/// (#68). Com [checked], o nome aparece riscado, como na lista.
///
/// Com [onClick] (conferência, #136), tocar no nome ou no ícone abre a edição. A lixeira continua à parte.
class TrashRow extends StatelessWidget {
  const TrashRow({
    required this.name,
    required this.detail,
    required this.quantity,
    required this.icon,
    required this.onRemove,
    this.checked = false,
    this.onClick,
    super.key,
  });

  final String name;
  final String? detail;
  final Quantity? quantity;
  final CatalogIcon icon;
  final VoidCallback onRemove;
  final bool checked;
  final VoidCallback? onClick;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final tokens = comic.tokens;
    final strings = AppStrings.of(context);
    final fullName = detail == null
        ? name
        : strings.listItemNameWithDetail(name, detail!);
    final formatted = quantity == null
        ? null
        : formatQuantity(
            quantity!,
            strings,
            Localizations.localeOf(context).toLanguageTag(),
          );
    final nameArea = ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.minRowHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ItemName(text: fullName, checked: checked),
                  if (formatted != null)
                    QuantityBadge(text: formatted, checked: checked),
                ],
              ),
            ),
            CatalogIconImage(icon, size: _optionIconSize),
          ],
        ),
      ),
    );
    return CustomPaint(
      painter: _SolidDividerPainter(comic.colors.outlineVariant),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.minRowHeight),
        child: Row(
          spacing: 12,
          children: [
            // A área de toque do nome ocupa a altura toda da linha; o respiro fica dentro dela.
            Expanded(
              child: onClick == null
                  ? nameArea
                  : GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onClick,
                      child: nameArea,
                    ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 4, bottom: 4 + tokens.smallShadow),
              child: IconOnlyButton(
                icon: const StrokeIcon('ic_trash'),
                onPressed: onRemove,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SolidDividerPainter extends CustomPainter {
  const _SolidDividerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - _addedDividerWidth / 2;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..color = color
        ..strokeWidth = _addedDividerWidth,
    );
  }

  @override
  bool shouldRepaint(_SolidDividerPainter old) => old.color != color;
}

/// "xyzzy" → "Xyzzy", para o aviso começar com maiúscula como frase.
String _capitalized(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
