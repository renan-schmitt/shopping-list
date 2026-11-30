package br.com.mentealerta.listadecompras.ui.list

import androidx.compose.animation.core.animate
import androidx.compose.foundation.Image
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.Orientation
import androidx.compose.foundation.gestures.draggable
import androidx.compose.foundation.gestures.rememberDraggableState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.CustomAccessibilityAction
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.customActions
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.semantics.text
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.text.intl.LocaleList
import androidx.compose.ui.text.toUpperCase
import androidx.compose.ui.unit.dp
import br.com.mentealerta.listadecompras.R
import br.com.mentealerta.listadecompras.ui.components.comicStyle
import br.com.mentealerta.listadecompras.ui.theme.ComicTheme
import kotlin.math.abs

/** Altura mínima da linha (plano §1.7); cresce se o nome quebrar a linha. */
private val RowMinHeight = 72.dp
private val MarkSize = 44.dp
private val IconSize = 48.dp
private val StrikeWidth = 4.dp
private val DividerWidth = 2.dp
private val DividerDash = 8.dp

/** Área de toque da marca, maior que o desenho dela: só ela risca com um toque (2026-11-30). */
private val MarkTouchSize = 64.dp

/**
 * Passar o dedo vai riscando o nome, acompanhando o dedo, como o lápis no papel (2026-11-30): o traço
 * fica completo quando o dedo anda o comprimento do nome, mas nunca menos que isto…
 */
private val SwipeMinDistance = 72.dp

/** …nem mais que esta fração da largura da linha (nome longo, em várias linhas). */
private const val SWIPE_MAX_WIDTH_FRACTION = 0.6f

/** Ícone de produto riscado fica mais apagado, como no protótipo. */
private const val CHECKED_ICON_ALPHA = 0.5f

/**
 * Linha do produto (plano §1.1 e §4.8): marca de riscar → nome com detalhe e quantidade → ícone.
 *
 * Riscado = marca verde com ✓ + traço grosso por cima do nome + texto cinza; o estado nunca fica só
 * na cor. Para o TalkBack a linha é um item só, lido em caixa normal ("Leite desnatado, 2 litros"),
 * com o estado "Comprado" quando riscada.
 *
 * Riscar e tirar o risco (#51; 2026-11-30): tocando na marca redonda ou passando o dedo na linha,
 * para qualquer lado. Tocar no resto da linha não faz nada, para evitar riscos acidentais. Passar o
 * dedo vai riscando o nome junto com o dedo, como o lápis no papel; num produto riscado, vai apagando
 * o risco. Se o dedo para antes do fim, o traço volta. Ao riscar, o celular vibra e não aparece
 * mensagem (guia de linguagem). No TalkBack, tocar duas vezes na linha faz o mesmo ("Marcar como
 * comprado" / "Tirar o risco"). A edição fica no modo "Alterar a lista" (#121).
 *
 * No TalkBack, as ações da linha também trazem "Mudar" ([onEdit], abre a edição) e "Tirar da
 * lista" ([onRemove]), sem passar pelo modo de mudar (#71). Ficam num menu, sem toque acidental.
 */
@Composable
fun ListItemRow(
    row: ListRowUi,
    onToggleCheck: () -> Unit,
    modifier: Modifier = Modifier,
    onEdit: () -> Unit = {},
    onRemove: () -> Unit = {},
) {
    val colors = MaterialTheme.colorScheme
    val name = row.detail?.let { stringResource(R.string.list_item_name_with_detail, row.name, it) } ?: row.name
    val quantity = row.quantity?.format(LocalContext.current.resources)
    val label = quantity?.let { stringResource(R.string.list_item_with_quantity, name, it.spoken) } ?: name
    val checkedDescription = stringResource(R.string.list_item_checked)
    val toggleLabel = stringResource(if (row.checked) R.string.list_item_unmark else R.string.list_item_mark_bought)
    val editLabel = stringResource(R.string.list_item_change)
    val removeLabel = stringResource(R.string.list_item_remove)
    val currentOnEdit by rememberUpdatedState(onEdit)
    val currentOnRemove by rememberUpdatedState(onRemove)
    val dividerColor = colors.outlineVariant

    val haptic = LocalHapticFeedback.current
    val toggle by rememberUpdatedState {
        haptic.performHapticFeedback(if (row.checked) HapticFeedbackType.ToggleOff else HapticFeedbackType.ToggleOn)
        onToggleCheck()
    }
    var width by remember { mutableIntStateOf(0) }
    var dragOffset by remember { mutableFloatStateOf(0f) }
    var strikeLength by remember { mutableFloatStateOf(0f) }
    val swipeMinDistance = with(LocalDensity.current) { SwipeMinDistance.toPx() }
    val dragState = rememberDraggableState { delta ->
        dragOffset = (dragOffset + delta).coerceIn(-width.toFloat(), width.toFloat())
    }
    // Quanto do traço o dedo já fez, de -1 (para a esquerda) a 1 (para a direita).
    val strikeProgress = {
        val distance = strikeLength.coerceIn(
            swipeMinDistance,
            maxOf(swipeMinDistance, width * SWIPE_MAX_WIDTH_FRACTION),
        )
        (dragOffset / distance).coerceIn(-1f, 1f)
    }
    // O traço completo fica até a lista trocar o estado; aí recomeça do zero.
    LaunchedEffect(row.checked) { dragOffset = 0f }

    Row(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = RowMinHeight)
            .drawBehind {
                val y = size.height - DividerWidth.toPx() / 2
                val dash = DividerDash.toPx()
                drawLine(
                    color = dividerColor,
                    start = Offset(0f, y),
                    end = Offset(size.width, y),
                    strokeWidth = DividerWidth.toPx(),
                    pathEffect = PathEffect.dashPathEffect(floatArrayOf(dash, dash / 2)),
                )
            }
            .onSizeChanged { width = it.width }
            .draggable(
                state = dragState,
                orientation = Orientation.Horizontal,
                onDragStopped = {
                    if (abs(strikeProgress()) >= 1f) {
                        toggle()
                    } else {
                        animate(dragOffset, 0f) { value, _ -> dragOffset = value }
                    }
                },
            )
            .clearAndSetSemantics {
                text = AnnotatedString(label)
                if (row.checked) stateDescription = checkedDescription
                onClick(label = toggleLabel) {
                    toggle()
                    true
                }
                customActions = listOf(
                    CustomAccessibilityAction(editLabel) {
                        currentOnEdit()
                        true
                    },
                    CustomAccessibilityAction(removeLabel) {
                        currentOnRemove()
                        true
                    },
                )
            }
            .padding(vertical = 8.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        CheckMark(checked = row.checked, onClick = { toggle() })
        FlowRow(
            modifier = Modifier.weight(1f),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp),
            itemVerticalAlignment = Alignment.CenterVertically,
        ) {
            ItemName(
                text = name,
                checked = row.checked,
                strikeProgress = strikeProgress,
                onStrikeLength = { strikeLength = it },
            )
            if (quantity != null) QuantityBadge(text = quantity.visible, checked = row.checked)
        }
        Image(
            painter = painterResource(row.icon),
            contentDescription = null,
            modifier = Modifier
                .size(IconSize)
                .alpha(if (row.checked) CHECKED_ICON_ALPHA else 1f),
        )
    }
}

/**
 * Marca redonda: vazia antes de riscar; verde com ✓ e sombra depois. Tocar nela risca ou tira o risco
 * ([onClick]); a área de toque é maior que o desenho. Para o TalkBack, a ação é da linha.
 */
@Composable
private fun CheckMark(checked: Boolean, onClick: () -> Unit) {
    Box(
        modifier = Modifier
            .sizeIn(minWidth = MarkTouchSize, minHeight = MarkTouchSize)
            .clip(CircleShape)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        CheckMarkShape(checked)
    }
}

@Composable
private fun CheckMarkShape(checked: Boolean) {
    val colors = MaterialTheme.colorScheme
    val tokens = ComicTheme.tokens
    val shadow = if (checked) tokens.smallShadow else 0.dp
    Box(
        // A sombra ocupa espaço no layout; a marca sem sombra reserva o mesmo, para não pular.
        modifier = Modifier
            .padding(end = tokens.smallShadow - shadow, bottom = tokens.smallShadow - shadow)
            .comicStyle(
                shape = CircleShape,
                background = if (checked) colors.primary else ComicTheme.colors.checkMarkBackground,
                outline = colors.outline,
                outlineWidth = tokens.thinOutline,
                shadow = shadow,
                shadowColor = ComicTheme.colors.shadow,
            )
            .size(MarkSize),
        contentAlignment = Alignment.Center,
    ) {
        if (checked) {
            Icon(painter = painterResource(R.drawable.ic_check), contentDescription = null, tint = colors.onPrimary)
        }
    }
}

/**
 * Nome em caixa alta (plano §4.8; o TalkBack recebe o texto original pela linha). Nome longo quebra
 * a linha, sem reticências. Riscado: traço grosso na cor da tinta por cima de cada linha do texto.
 *
 * Passando o dedo ([strikeProgress], de -1 a 1, lido na hora de desenhar), o traço vai sendo feito no
 * sentido do dedo, linha por linha; num nome riscado, vai sendo apagado. [onStrikeLength] informa o
 * comprimento do traço completo (a soma das linhas).
 */
@Composable
internal fun ItemName(
    text: String,
    checked: Boolean,
    strikeProgress: () -> Float = { 0f },
    onStrikeLength: (Float) -> Unit = {},
) {
    val colors = MaterialTheme.colorScheme
    var layout by remember { mutableStateOf<TextLayoutResult?>(null) }
    val strikeColor = colors.outline
    Text(
        text = text.toUpperCase(LocaleList.current),
        style = MaterialTheme.typography.bodyLarge,
        color = if (checked) colors.onSurfaceVariant else colors.onSurface,
        onTextLayout = { result ->
            layout = result
            onStrikeLength((0 until result.lineCount).sumOf { result.lineWidth(it).toDouble() }.toFloat())
        },
        modifier = Modifier.strikeThrough({ layout }, checked, strikeProgress, strikeColor),
    )
}

private fun TextLayoutResult.lineWidth(line: Int) = getLineRight(line) - getLineLeft(line)

/**
 * Traço sobre as linhas do texto. Sem dedo, cobre tudo se [checked] e nada se não. Com o dedo para a
 * direita, um nome sem risco ganha o traço da esquerda para a direita; um riscado perde o traço da
 * esquerda, como uma borracha; para a esquerda, o contrário. Lê o layout e o progresso na hora de
 * desenhar, sem recompor a cada movimento.
 */
private fun Modifier.strikeThrough(
    layout: () -> TextLayoutResult?,
    checked: Boolean,
    progress: () -> Float,
    color: Color,
): Modifier = drawWithContent {
    drawContent()
    val result = layout() ?: return@drawWithContent
    val swipe = progress()
    val fraction = if (checked) 1f - abs(swipe) else abs(swipe)
    if (fraction <= 0f) return@drawWithContent
    // Riscando, o traço nasce de onde o dedo saiu; apagando, sobra do lado para onde o dedo vai.
    val fromStart = if (checked) swipe <= 0f else swipe >= 0f
    val lines = (0 until result.lineCount).let { if (fromStart) it else it.reversed() }
    var remaining = fraction * lines.sumOf { result.lineWidth(it).toDouble() }.toFloat()
    for (line in lines) {
        if (remaining <= 0f) break
        val left = result.getLineLeft(line)
        val right = result.getLineRight(line)
        val length = minOf(remaining, right - left)
        remaining -= length
        val y = (result.getLineTop(line) + result.getLineBottom(line)) / 2
        drawLine(
            color = color,
            start = Offset(if (fromStart) left else right - length, y),
            end = Offset(if (fromStart) left + length else right, y),
            strokeWidth = StrikeWidth.toPx(),
        )
    }
}

/** Quantidade em letra menor, num selo com contorno, só quando a pessoa informou. */
@Composable
internal fun QuantityBadge(text: String, checked: Boolean) {
    val colors = MaterialTheme.colorScheme
    val color = if (checked) colors.onSurfaceVariant else colors.onSurface
    Text(
        text = text,
        style = MaterialTheme.typography.labelMedium,
        color = color,
        modifier = Modifier
            .border(2.dp, color, RoundedCornerShape(10.dp))
            .padding(horizontal = 8.dp, vertical = 2.dp),
    )
}
