package br.com.mentealerta.listadecompras.ui.list

import android.content.res.Resources
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.wrapContentWidth
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalAccessibilityManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.fromHtml
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import br.com.mentealerta.listadecompras.R
import br.com.mentealerta.listadecompras.domain.ListItemId
import br.com.mentealerta.listadecompras.ui.add.AddScreen
import br.com.mentealerta.listadecompras.ui.components.ComicCard
import br.com.mentealerta.listadecompras.ui.components.NoticeResult
import br.com.mentealerta.listadecompras.ui.components.QuietButton
import br.com.mentealerta.listadecompras.ui.components.SectionTitle
import br.com.mentealerta.listadecompras.ui.components.TopBarButton
import br.com.mentealerta.listadecompras.ui.components.UndoNoticeHost
import br.com.mentealerta.listadecompras.ui.components.UppercaseText
import br.com.mentealerta.listadecompras.ui.components.comicStyle
import br.com.mentealerta.listadecompras.ui.components.halftone
import br.com.mentealerta.listadecompras.ui.components.showNotice
import br.com.mentealerta.listadecompras.ui.components.showUndoNotice
import br.com.mentealerta.listadecompras.ui.edit.EditOutcome
import br.com.mentealerta.listadecompras.ui.edit.EditScreen
import br.com.mentealerta.listadecompras.ui.fullversion.FullVersionScreen
import br.com.mentealerta.listadecompras.ui.history.HistoryScreen
import br.com.mentealerta.listadecompras.ui.settings.SettingsScreen
import br.com.mentealerta.listadecompras.ui.theme.ComicTheme
import org.koin.compose.viewmodel.koinViewModel

/**
 * Tela principal: a lista de compras numa folha de papel, agrupada por seção (#50), com os riscados
 * em "Já peguei", no fim (#121). "Adicionar" abre a tela de adicionar (#53); "Alterar a lista" abre o
 * modo de mudar (#121), onde tocar num produto abre a edição (#55) e fica o "Jogar a lista fora".
 * Tudo por cima da lista, sem biblioteca de navegação; continua aberto numa rotação de tela. Ao sair
 * da edição, a pessoa volta para o modo de mudar.
 *
 * Produto tirado da lista na edição mostra o aviso "Feijão saiu da lista." com **Desfazer** e **Certo**; o
 * "Terminei" (#57), "Pronto! 8 produtos comprados. Ficaram 3 na lista para a próxima vez.". "Jogar a
 * lista fora" (#58) pergunta antes, volta para a lista e mostra "A lista foi jogada fora.".
 * Os avisos aparecem no meio da tela (2026-11-23), ficam 15 s (#59) e um novo tira o anterior; abrir
 * outra tela fecha o aviso. Riscar não mostra aviso (guia).
 * "O que já comprei" (#66) fica no fim da folha e na lista vazia, só quando há compras no histórico.
 * "Enviar" (#67) abre a tela de compartilhar do Android com o que falta comprar; ele e o "Ajustes" (#89,
 * só na versão grátis) ficam no topo verde (2026-11-29). "Versão completa" (#88) fica no fim da folha
 * e na lista vazia, só na versão grátis. Ao abrir o app, pode aparecer o aviso do fim da primeira
 * semana, com **Conhecer a versão completa** (#89); os anúncios da versão grátis ficam com o
 * [ListViewModel].
 * Uma lista que chega pelo "Compartilhar" do Android ([receivedText], #135) fecha o que estiver aberto
 * e abre a tela de adicionar na conferência; [onReceivedTextConsume] avisa que ela já foi lida.
 * [addScreen], [editScreen], [historyScreen], [fullVersionScreen] e [settingsScreen] são as telas de
 * adicionar, de edição, do histórico, da versão completa e dos ajustes; os testes trocam por outras
 * com o ViewModel deles.
 */
@Composable
fun ListScreen(
    modifier: Modifier = Modifier,
    receivedText: String? = null,
    onReceivedTextConsume: () -> Unit = {},
    viewModel: ListViewModel = koinViewModel(),
    addScreen: @Composable (receivedText: String?, onReceivedTextConsume: () -> Unit, onClose: () -> Unit) -> Unit =
        { text, onHandled, onClose ->
            AddScreen(onClose = onClose, receivedText = text, onReceivedTextConsume = onHandled)
        },
    editScreen: @Composable (id: ListItemId, onClose: (EditOutcome) -> Unit) -> Unit = { id, onClose ->
        EditScreen(id = id, onClose = onClose)
    },
    historyScreen: @Composable (onClose: () -> Unit, onFullVersion: () -> Unit) -> Unit = { onClose, onFullVersion ->
        HistoryScreen(onClose = onClose, onFullVersion = onFullVersion)
    },
    fullVersionScreen: @Composable (onClose: () -> Unit) -> Unit = { onClose -> FullVersionScreen(onClose = onClose) },
    settingsScreen: @Composable (onClose: () -> Unit) -> Unit = { onClose -> SettingsScreen(onClose = onClose) },
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    var adding by rememberSaveable { mutableStateOf(false) }
    var changing by rememberSaveable { mutableStateOf(false) }
    var viewing by rememberSaveable { mutableStateOf<ExtraScreen?>(null) }
    val hasHistory by viewModel.hasHistory.collectAsStateWithLifecycle()
    val canBuyFullVersion by viewModel.canBuyFullVersion.collectAsStateWithLifecycle()
    val hasSettings by viewModel.hasSettings.collectAsStateWithLifecycle()
    val suggestion by viewModel.suggestion.collectAsStateWithLifecycle()
    var editingId by rememberSaveable { mutableStateOf<String?>(null) }
    var askingToClear by rememberSaveable { mutableStateOf(false) }
    val snackbarHostState = remember { SnackbarHostState() }
    val notice by viewModel.notice.collectAsStateWithLifecycle()
    LifecycleEventEffect(Lifecycle.Event.ON_START) { viewModel.onAppOpened() }
    ListNotices(
        state = snackbarHostState,
        notice = notice,
        onNoticeEnd = viewModel::onNoticeClosed,
        onFullVersion = { viewing = ExtraScreen.FullVersion },
    )

    // Chegou uma lista pelo "Compartilhar" (#135): o que estiver aberto fecha e a de adicionar abre.
    LaunchedEffect(receivedText) {
        if (receivedText == null) return@LaunchedEffect
        snackbarHostState.currentSnackbarData?.dismiss()
        editingId = null
        viewing = null
        changing = false
        askingToClear = false
        adding = true
    }

    // Sem produtos, não há o que mudar: volta para a lista vazia.
    LaunchedEffect(uiState) { if (uiState == ListUiState.Empty) changing = false }

    // Abrir outra tela fecha o aviso: ele não volta a aparecer quando a pessoa retorna.
    val dismissNotice = { snackbarHostState.currentSnackbarData?.dismiss() }
    val openEdit = { id: ListItemId ->
        dismissNotice()
        editingId = id.value
    }
    val editing = editingId
    val extra = viewing
    val context = LocalContext.current
    Box(modifier) {
        when {
            adding -> addScreen(receivedText, onReceivedTextConsume) {
                adding = false
                viewModel.onBackFromAdd()
            }
            extra != null -> extra.Content(
                historyScreen = historyScreen,
                fullVersionScreen = fullVersionScreen,
                settingsScreen = settingsScreen,
                onOpen = { viewing = it },
                onClose = { viewing = null },
            )
            editing != null -> editScreen(ListItemId(editing)) { outcome ->
                editingId = null
                viewModel.onEditClosed(outcome)
            }
            changing -> {
                BackHandler { changing = false }
                ChangeListContent(
                    uiState = uiState,
                    onEdit = openEdit,
                    onClear = {
                        dismissNotice()
                        askingToClear = true
                    },
                    onClose = { changing = false },
                )
            }
            else -> ListContent(
                uiState = uiState,
                onToggleCheck = viewModel::onToggleCheck,
                onEdit = openEdit,
                onRemove = viewModel::onRemove,
                onAdd = {
                    dismissNotice()
                    adding = true
                },
                onFinish = viewModel::onFinish,
                onChange = {
                    dismissNotice()
                    changing = true
                },
                onShare = {
                    dismissNotice()
                    context.shareList(uiState)
                },
                hasHistory = hasHistory,
                onHistory = {
                    dismissNotice()
                    viewing = ExtraScreen.History
                },
                canBuyFullVersion = canBuyFullVersion,
                onFullVersion = {
                    dismissNotice()
                    viewing = ExtraScreen.FullVersion
                },
                hasSettings = hasSettings,
                onSettings = {
                    dismissNotice()
                    viewing = ExtraScreen.Settings
                },
                suggestion = suggestion,
                onAcceptSuggestion = viewModel::onAcceptSuggestion,
                onDismissSuggestion = viewModel::onDismissSuggestion,
            )
        }
        if (!adding && viewing == null && editing == null) UndoNoticeHost(snackbarHostState)
    }

    // Se a lista esvaziar com a pergunta aberta, ela some sozinha.
    val total = (uiState as? ListUiState.Content)?.total ?: 0
    if (askingToClear && total > 0) {
        ClearListDialog(
            total = total,
            onConfirm = {
                askingToClear = false
                changing = false
                viewModel.onClearList()
            },
            onDismiss = { askingToClear = false },
        )
    }
}

/** Telas só de ver que abrem por cima da lista a partir de um botão no fim da folha. */
private enum class ExtraScreen {
    History,
    FullVersion,
    Settings,
    ;

    @Composable
    fun Content(
        historyScreen: @Composable (onClose: () -> Unit, onFullVersion: () -> Unit) -> Unit,
        fullVersionScreen: @Composable (onClose: () -> Unit) -> Unit,
        settingsScreen: @Composable (onClose: () -> Unit) -> Unit,
        onOpen: (ExtraScreen) -> Unit,
        onClose: () -> Unit,
    ) = when (this) {
        // "Conhecer a versão completa" no fim do histórico (#90); voltar de lá leva à lista.
        History -> historyScreen(onClose) { onOpen(FullVersion) }
        FullVersion -> fullVersionScreen(onClose)
        Settings -> settingsScreen(onClose)
    }
}

/**
 * Mostra o [notice] do ViewModel no [state] (tirar da lista, "Terminei", jogar a lista fora, fim da
 * primeira semana) e, quando ele sai da tela, chama [onNoticeEnd] dizendo como saiu. O do fim da
 * primeira semana fica até a pessoa tocar num botão; **Conhecer a versão completa** chama
 * [onFullVersion].
 */
@Composable
private fun ListNotices(
    state: SnackbarHostState,
    notice: ListNotice?,
    onNoticeEnd: (ListNotice, NoticeResult) -> Unit,
    onFullVersion: () -> Unit,
) {
    val resources = LocalContext.current.resources
    val accessibilityManager = LocalAccessibilityManager.current
    val currentOnNoticeEnd by rememberUpdatedState(onNoticeEnd)
    val currentOnFullVersion by rememberUpdatedState(onFullVersion)
    LaunchedEffect(notice) {
        val current = notice ?: return@LaunchedEffect
        val result = if (current == ListNotice.WeekEnding) {
            state.showNotice(
                message = resources.getString(R.string.week_notice),
                actionText = resources.getString(R.string.week_notice_full_version),
            )
        } else {
            state.showUndoNotice(
                message = noticeMessage(resources, current),
                accessibilityManager = accessibilityManager,
            )
        }
        currentOnNoticeEnd(current, result)
        if (current == ListNotice.WeekEnding && result == NoticeResult.Action) currentOnFullVersion()
    }
}

/**
 * "Pronto! 8 produtos comprados. Ficaram 3 na lista para a próxima vez." (guia de linguagem); sem nada
 * na lista, só a primeira frase.
 */
private fun noticeMessage(resources: Resources, notice: ListNotice): String = when (notice) {
    ListNotice.Cleared -> resources.getString(R.string.list_cleared)
    ListNotice.WeekEnding -> resources.getString(R.string.week_notice)
    is ListNotice.Removed -> resources.getString(
        R.string.list_item_removed,
        notice.name.replaceFirstChar {
            it.titlecase()
        },
    )
    is ListNotice.Finished -> {
        val bought = resources.getQuantityString(R.plurals.list_finished_bought, notice.bought, notice.bought)
        if (notice.remaining == 0) {
            bought
        } else {
            val remaining = resources.getQuantityString(
                R.plurals.list_finished_remaining,
                notice.remaining,
                notice.remaining,
            )
            resources.getString(R.string.list_finished, bought, remaining)
        }
    }
}

/**
 * Fundo com retícula, a folha da lista (plano §4.8) e o rodapé que se adapta (#52). [onToggleCheck]
 * recebe o produto e o estado atual dele, para riscar ou tirar o risco. [onChange] é o "Mudar a
 * lista", no fim da folha. [onEdit] e [onRemove] são as ações "Mudar" e "Tirar da lista" do TalkBack
 * na linha (#71); [onRemove] recebe o produto e o nome dele, para o aviso. [onShare] é o "Enviar"
 * (#67), no topo verde quando há o que comprar. Com [hasHistory], o botão
 * "O que já comprei" ([onHistory], #66) aparece no fim da folha ou na lista vazia; com
 * [canBuyFullVersion], o "Versão completa" ([onFullVersion], #88) também, depois dele; com
 * [hasSettings], o "Ajustes" ([onSettings], #89), no topo verde. Com [suggestion], o "Está faltando?"
 * (#64) fica no topo da folha, também na lista vazia. Comprando, a tela não apaga.
 */
@Composable
fun ListContent(
    uiState: ListUiState,
    modifier: Modifier = Modifier,
    onToggleCheck: (ListItemId, Boolean) -> Unit = { _, _ -> },
    onEdit: (ListItemId) -> Unit = {},
    onRemove: (ListItemId, String) -> Unit = { _, _ -> },
    onAdd: () -> Unit = {},
    onFinish: () -> Unit = {},
    onChange: () -> Unit = {},
    onShare: () -> Unit = {},
    hasHistory: Boolean = false,
    onHistory: () -> Unit = {},
    canBuyFullVersion: Boolean = false,
    onFullVersion: () -> Unit = {},
    hasSettings: Boolean = false,
    onSettings: () -> Unit = {},
    suggestion: SuggestionUi? = null,
    onAcceptSuggestion: (SuggestionUi) -> Unit = {},
    onDismissSuggestion: (SuggestionUi) -> Unit = {},
) {
    val suggestionCard: (@Composable (Modifier) -> Unit)? = suggestion?.let {
        { cardModifier ->
            SuggestionCard(
                suggestion = it,
                onAccept = { onAcceptSuggestion(it) },
                onDismiss = { onDismissSuggestion(it) },
                modifier = cardModifier,
            )
        }
    }
    val history = onHistory.takeIf { hasHistory }
    val fullVersion = onFullVersion.takeIf { canBuyFullVersion }
    val settings = onSettings.takeIf { hasSettings }
    val colors = MaterialTheme.colorScheme
    val content = uiState as? ListUiState.Content
    val isShopping = content?.isShopping == true
    if (isShopping) KeepScreenOn()
    Scaffold(
        // A retícula cobre a tela toda, por trás da folha e do rodapé.
        modifier = modifier
            .background(colors.background)
            .halftone(ComicTheme.colors.halftoneDot, ComicTheme.tokens.halftoneSpacing),
        containerColor = Color.Transparent,
        topBar = {
            if (uiState != ListUiState.Loading) {
                ListTopBar(onShare = onShare.takeIf { content?.canShare == true }, onSettings = settings)
            }
        },
        bottomBar = {
            if (uiState != ListUiState.Loading) {
                ListFooter(
                    isShopping = isShopping,
                    remaining = content?.remaining ?: 0,
                    onAdd = onAdd,
                    onFinish = onFinish,
                    modifier = Modifier.fillMaxWidth().wrapContentWidth().widthIn(max = MaxSheetWidth),
                )
            }
        },
    ) { padding ->
        // Tela larga (tablet, celular deitado): a folha fica no meio, sem virar faixa (2026-11-29).
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .wrapContentWidth()
                .widthIn(max = MaxSheetWidth)
                .padding(horizontal = 8.dp, vertical = 12.dp),
        ) {
            ComicCard(modifier = Modifier.fillMaxSize()) {
                Box(Modifier.weight(1f).fillMaxWidth()) {
                    when (uiState) {
                        ListUiState.Loading -> Unit
                        ListUiState.Empty -> EmptyList(
                            suggestion = suggestionCard,
                            onHistory = history,
                            onFullVersion = fullVersion,
                        )
                        is ListUiState.Content -> Sheet(
                            uiState.sections,
                            SheetActions(
                                onToggleCheck = onToggleCheck,
                                onEdit = onEdit,
                                onRemove = onRemove,
                                onChange = onChange,
                                onHistory = history,
                                onFullVersion = fullVersion,
                            ),
                            suggestion = suggestionCard,
                        )
                    }
                }
            }
        }
    }
}

/**
 * O que a folha faz com os produtos, o "Alterar a lista", o "O que já comprei" (`null`: sem
 * histórico) e o "Versão completa" (`null`: já tem).
 */
private class SheetActions(
    val onToggleCheck: (ListItemId, Boolean) -> Unit,
    val onEdit: (ListItemId) -> Unit,
    val onRemove: (ListItemId, String) -> Unit,
    val onChange: () -> Unit,
    val onHistory: (() -> Unit)?,
    val onFullVersion: (() -> Unit)?,
)

/**
 * Topo verde da lista (2026-11-29), como o das outras telas: **Ajustes** à esquerda ([onSettings],
 * `null`: nada a ajustar) e **Enviar** à direita ([onShare], `null`: nada a comprar), botões
 * compactos ([TopBarButton], 2026-11-30) na cor de cima do verde. Sem nenhum dos dois, o topo não
 * aparece. Se os dois não cabem numa linha (letra grande, tela estreita), o **Enviar** desce.
 */
@Composable
private fun ListTopBar(onShare: (() -> Unit)?, onSettings: (() -> Unit)?) {
    if (onShare == null && onSettings == null) return
    val colors = MaterialTheme.colorScheme
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .background(colors.primary)
            .statusBarsPadding()
            .padding(horizontal = 8.dp),
        contentAlignment = Alignment.Center,
    ) {
        // Sem espaço para os dois numa linha, o segundo desce, sem partir palavra.
        FlowRow(
            modifier = Modifier.widthIn(max = MaxSheetWidth).fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
        ) {
            if (onSettings != null) {
                TopBarButton(
                    text = stringResource(R.string.list_settings),
                    onClick = onSettings,
                    icon = painterResource(R.drawable.ic_settings),
                )
            } else {
                // Só o "Enviar": continua à direita.
                Spacer(Modifier)
            }
            onShare?.let {
                TopBarButton(
                    text = stringResource(R.string.list_share),
                    onClick = it,
                    icon = painterResource(R.drawable.ic_send),
                )
            }
        }
    }
}

/**
 * A folha: o "Está faltando?" ([suggestion], #64) no topo, seções com o que falta e "Já peguei" no
 * fim. Riscar move o produto de seção com animação, para a pessoa ver para onde ele foi.
 */
@Composable
private fun Sheet(sections: List<SectionUi>, actions: SheetActions, suggestion: (@Composable (Modifier) -> Unit)?) {
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(start = 12.dp, end = 8.dp, top = 8.dp, bottom = 16.dp),
    ) {
        // "Está faltando?" (#64) antes da primeira seção; a chave muda com o produto, que entra animado.
        suggestion?.let { card ->
            item(key = "suggestion", contentType = "suggestion") {
                card(Modifier.animateItem().fillMaxWidth().padding(top = 8.dp, end = 4.dp, bottom = 8.dp))
            }
        }
        sections.forEach { section ->
            item(key = "section-${section.id}", contentType = "section") {
                SectionTitle(
                    text = section.title(),
                    modifier = Modifier.animateItem().padding(top = 16.dp, bottom = 6.dp),
                )
            }
            items(section.rows, key = { it.id.value }, contentType = { "row" }) { row ->
                ListItemRow(
                    row = row,
                    onToggleCheck = { actions.onToggleCheck(row.id, row.checked) },
                    onEdit = { actions.onEdit(row.id) },
                    onRemove = { actions.onRemove(row.id, row.name) },
                    modifier = Modifier.animateItem(),
                )
            }
        }
        // Longe do polegar, no fim da folha: mudar a lista é raro. Botões leves, com contorno fino e
        // sem sombra, para não competir com o "Adicionar" e o "Terminei" (2026-11-29).
        item(key = "change", contentType = "change") {
            QuietButton(
                text = stringResource(R.string.list_change),
                onClick = actions.onChange,
                icon = painterResource(R.drawable.ic_edit),
                modifier = Modifier.animateItem().fillMaxWidth().padding(top = 28.dp, end = 4.dp),
            )
        }
        actions.onHistory?.let { onHistory ->
            item(key = "history", contentType = "history") {
                HistoryButton(
                    onClick = onHistory,
                    modifier = Modifier.animateItem().fillMaxWidth().padding(top = 12.dp, end = 4.dp),
                )
            }
        }
        actions.onFullVersion?.let { onFullVersion ->
            item(key = "full-version", contentType = "full-version") {
                FullVersionButton(
                    onClick = onFullVersion,
                    modifier = Modifier.animateItem().fillMaxWidth().padding(top = 12.dp, end = 4.dp),
                )
            }
        }
    }
}

/** "Versão completa" (#88): abre a tela que explica e vende a versão completa. */
@Composable
private fun FullVersionButton(onClick: () -> Unit, modifier: Modifier = Modifier) {
    QuietButton(
        text = stringResource(R.string.list_full_version),
        onClick = onClick,
        icon = painterResource(R.drawable.ic_star),
        modifier = modifier,
    )
}

/** "O que já comprei" (#66): abre o histórico. */
@Composable
private fun HistoryButton(onClick: () -> Unit, modifier: Modifier = Modifier) {
    QuietButton(
        text = stringResource(R.string.list_history),
        onClick = onClick,
        icon = painterResource(R.drawable.ic_history),
        modifier = modifier,
    )
}

/** Nome da seção; a dos riscados é "Já peguei". */
@Composable
internal fun SectionUi.title(): String = if (bought) stringResource(R.string.list_bought_section) else name

/**
 * Arte do ícone do app e "Mente Alerta" acima do título **Lista de Compras** (logo do plano §4.8),
 * e, por último, perto do botão do rodapé, "Toque em **Adicionar** para começar sua lista." (guia de
 * linguagem, 2026-11-29). O texto todo já é Lexend
 * negrito, então o trecho em `<b>` ganha a cor de destaque para se distinguir. Com histórico, embaixo,
 * "O que já comprei" ([onHistory], #66): depois do "Terminei", a lista costuma ficar vazia. Com letra
 * grande, a folha rola em vez de cortar o texto. Com [suggestion], o "Está faltando?" (#64) fica
 * acima do logo. Na versão grátis, depois, "Versão completa" ([onFullVersion], #88); o "Ajustes" fica
 * no topo verde ([ListTopBar]).
 */
@Composable
private fun EmptyList(
    suggestion: (@Composable (Modifier) -> Unit)?,
    onHistory: (() -> Unit)?,
    onFullVersion: (() -> Unit)?,
) {
    val html = AnnotatedString.fromHtml(stringResource(R.string.list_empty))
    val accent = SpanStyle(color = MaterialTheme.colorScheme.primary)
    val text = buildAnnotatedString {
        append(html.text)
        html.spanStyles.forEach { addStyle(accent, it.start, it.end) }
    }
    val tokens = ComicTheme.tokens
    BoxWithConstraints(Modifier.fillMaxSize()) {
        Column(
            modifier = Modifier
                .verticalScroll(rememberScrollState())
                .fillMaxWidth()
                .heightIn(min = maxHeight)
                .padding(24.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp, Alignment.CenterVertically),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            // Depois do "Terminei" a lista costuma ficar vazia: a hora de perguntar o que está faltando.
            suggestion?.invoke(Modifier.fillMaxWidth())
            // Decorativa: o nome logo abaixo já diz o que é.
            Image(
                painter = painterResource(R.drawable.logo_app),
                contentDescription = null,
                modifier = Modifier
                    .size(LOGO_SIZE)
                    .comicStyle(
                        shape = LogoShape,
                        background = MaterialTheme.colorScheme.surface,
                        outline = MaterialTheme.colorScheme.outline,
                        outlineWidth = tokens.thickOutline,
                        shadow = tokens.mediumShadow,
                        shadowColor = ComicTheme.colors.shadow,
                    ),
            )
            // Nome da família pequeno, colado acima do título, como no logo.
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                UppercaseText(
                    text = stringResource(R.string.app_family_name),
                    style = MaterialTheme.typography.titleLarge,
                    color = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth(),
                )
                UppercaseText(
                    text = stringResource(R.string.list_title),
                    style = MaterialTheme.typography.displaySmall,
                    color = MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.fillMaxWidth().semantics { heading() },
                )
            }
            if (onHistory != null) {
                HistoryButton(onClick = onHistory, modifier = Modifier.fillMaxWidth().padding(top = 8.dp))
            }
            if (onFullVersion != null) {
                FullVersionButton(onClick = onFullVersion, modifier = Modifier.fillMaxWidth())
            }
            // Por último, perto do "Adicionar" do rodapé, que ele aponta (2026-11-29).
            Text(
                text = text,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth().padding(top = 8.dp),
            )
        }
    }
}

private val LOGO_SIZE = 136.dp

/** Largura máxima da folha e do rodapé em tela larga (2026-11-29). */
private val MaxSheetWidth = 640.dp
private val LogoShape = RoundedCornerShape(28.dp)
