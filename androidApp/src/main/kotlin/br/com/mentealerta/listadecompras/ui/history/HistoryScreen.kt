package br.com.mentealerta.listadecompras.ui.history

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.text
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.fromHtml
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import br.com.mentealerta.listadecompras.R
import br.com.mentealerta.listadecompras.ui.components.BackToListButton
import br.com.mentealerta.listadecompras.ui.components.SecondaryButton
import br.com.mentealerta.listadecompras.ui.components.SectionTitle
import br.com.mentealerta.listadecompras.ui.components.UppercaseText
import br.com.mentealerta.listadecompras.ui.list.ItemName
import br.com.mentealerta.listadecompras.ui.list.QuantityBadge
import br.com.mentealerta.listadecompras.ui.list.format
import br.com.mentealerta.listadecompras.ui.theme.ComicTheme
import org.koin.compose.viewmodel.koinViewModel

private val ProductIconSize = 48.dp
private val RowMinHeight = 72.dp

/**
 * "O que já comprei" (#66, plano §1.5): abre por cima da lista, como o modo de mudar. Topo verde com
 * "Voltar"; embaixo, o título e as compras da mais recente para a mais antiga, cada
 * uma com a data por extenso na faixa ("Ontem, 8 produtos") e os produtos. Ao lado de cada produto,
 * **Adicionar** o põe de volta na lista (2026-11-29); o que já está na lista mostra "Na lista". Na
 * versão grátis, com compras de mais de 30 dias, termina com o recado e o botão "Conhecer a versão
 * completa" ([onFullVersion], #90).
 */
@Composable
fun HistoryScreen(
    onClose: () -> Unit,
    modifier: Modifier = Modifier,
    onFullVersion: () -> Unit = {},
    viewModel: HistoryViewModel = koinViewModel(),
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    BackHandler(onBack = onClose)
    HistoryContent(
        uiState = uiState,
        onClose = onClose,
        onFullVersion = onFullVersion,
        onAdd = viewModel::onAdd,
        modifier = modifier,
    )
}

@Composable
fun HistoryContent(
    uiState: HistoryUiState,
    modifier: Modifier = Modifier,
    onClose: () -> Unit = {},
    onFullVersion: () -> Unit = {},
    onAdd: (purchaseId: String, position: Int) -> Unit = { _, _ -> },
) {
    val colors = MaterialTheme.colorScheme
    Scaffold(
        modifier = modifier,
        containerColor = colors.surface,
        topBar = {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(colors.primary)
                    .statusBarsPadding()
                    .padding(start = 16.dp, end = 16.dp, top = 12.dp, bottom = 16.dp),
            ) {
                BackToListButton(onClick = onClose)
            }
        },
    ) { padding ->
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 16.dp, bottom = 24.dp),
        ) {
            item(key = "title", contentType = "title") {
                UppercaseText(
                    text = stringResource(R.string.history_title),
                    style = MaterialTheme.typography.headlineSmall,
                    color = colors.onSurface,
                    modifier = Modifier.fillMaxWidth().semantics { heading() },
                )
            }
            when (uiState) {
                HistoryUiState.Loading -> Unit
                // Só compras antigas: o recado já diz que elas estão guardadas.
                is HistoryUiState.Empty -> if (!uiState.hasOlder) {
                    item(key = "empty", contentType = "empty") { EmptyHistory() }
                }
                is HistoryUiState.Content -> uiState.purchases.forEach { purchase ->
                    item(key = "purchase-${purchase.id}", contentType = "purchase") {
                        SectionTitle(
                            text = purchaseTitle(purchase),
                            modifier = Modifier.padding(top = 24.dp, bottom = 6.dp),
                        )
                    }
                    itemsIndexed(
                        purchase.rows,
                        key = { position, _ -> "${purchase.id}-$position" },
                        contentType = { _, _ -> "row" },
                    ) { position, row ->
                        PurchasedRow(row, onAdd = { onAdd(purchase.id, position) })
                    }
                }
            }
            if (uiState.hasOlder) {
                item(key = "older", contentType = "older") { OlderPurchasesNote(onFullVersion) }
            }
        }
    }
}

private val HistoryUiState.hasOlder: Boolean
    get() = when (this) {
        HistoryUiState.Loading -> false
        is HistoryUiState.Empty -> hasOlder
        is HistoryUiState.Content -> hasOlder
    }

/**
 * Versão grátis com compras de mais de 30 dias (#90): avisa que elas continuam guardadas e leva à
 * tela "Versão completa", sem pressão.
 */
@Composable
private fun OlderPurchasesNote(onFullVersion: () -> Unit) {
    Column(Modifier.fillMaxWidth().padding(top = 32.dp)) {
        Text(
            text = stringResource(R.string.history_older_note),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.fillMaxWidth(),
        )
        Spacer(Modifier.height(16.dp))
        SecondaryButton(
            text = stringResource(R.string.history_full_version),
            onClick = onFullVersion,
            icon = painterResource(R.drawable.ic_star),
            modifier = Modifier.fillMaxWidth(),
        )
    }
}

/** "Hoje, 3 produtos", "Ontem, 1 produto", "Há 12 dias, 8 produtos". */
@Composable
private fun purchaseTitle(purchase: PurchaseUi): String = stringResource(
    R.string.history_purchase_title,
    daysAgoText(purchase.daysAgo),
    pluralStringResource(R.plurals.history_product_count, purchase.rows.size, purchase.rows.size),
)

/** Data por extenso (guia de linguagem, princípio 7). */
@Composable
internal fun daysAgoText(daysAgo: Int): String = when (daysAgo) {
    0 -> stringResource(R.string.history_today)
    1 -> stringResource(R.string.history_yesterday)
    else -> pluralStringResource(R.plurals.history_days_ago, daysAgo, daysAgo)
}

/**
 * Produto comprado: nome (com a quantidade) → ícone → **Adicionar** ([onAdd]) ou "Na lista". Para o
 * TalkBack, o nome e o ícone são um item só ("Leite, 2 litros") e o botão vem logo depois
 * ("Adicionar" ou "Na lista"), lido pelo texto visível. Nome longo quebra a linha; se o botão não
 * cabe ao lado sem partir palavra, desce para baixo do nome.
 */
@Composable
private fun PurchasedRow(row: PurchasedRowUi, onAdd: () -> Unit) {
    val quantity = row.quantity?.format(LocalContext.current.resources)
    val label = quantity?.let { stringResource(R.string.list_item_with_quantity, row.name, it.spoken) } ?: row.name
    Column(Modifier.fillMaxWidth()) {
        // O botão fica ao lado enquanto cabe sem partir palavra do nome; senão, desce para a linha de baixo.
        FlowRow(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = RowMinHeight)
                .padding(vertical = 8.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp, Alignment.End),
            verticalArrangement = Arrangement.spacedBy(8.dp),
            itemVerticalAlignment = Alignment.CenterVertically,
        ) {
            Row(
                modifier = Modifier.weight(1f).clearAndSetSemantics { text = AnnotatedString(label) },
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                FlowRow(
                    modifier = Modifier.weight(1f).padding(start = 4.dp),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(4.dp),
                    itemVerticalAlignment = Alignment.CenterVertically,
                ) {
                    ItemName(text = row.name, checked = false)
                    if (quantity != null) QuantityBadge(text = quantity.visible, checked = false)
                }
                Image(
                    painter = painterResource(row.icon),
                    contentDescription = null,
                    modifier = Modifier.size(ProductIconSize),
                )
            }
            AddAction(onList = row.onList, onAdd = onAdd)
        }
        HorizontalDivider(thickness = 2.dp, color = MaterialTheme.colorScheme.outlineVariant)
    }
}

/**
 * **Adicionar** ao lado do produto; com o produto já na lista ([onList]), no lugar do botão, o
 * "Na lista" com o ✓, que não é botão (estado com ícone e texto, nunca só por cor).
 */
@Composable
private fun AddAction(onList: Boolean, onAdd: () -> Unit, modifier: Modifier = Modifier) {
    if (onList) {
        Row(
            modifier = modifier
                .heightIn(min = ComicTheme.tokens.minTouchTarget)
                .padding(horizontal = 12.dp)
                .semantics(mergeDescendants = true) {},
            horizontalArrangement = Arrangement.spacedBy(6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_check),
                contentDescription = null,
                tint = MaterialTheme.colorScheme.primary,
                modifier = Modifier.size(24.dp),
            )
            UppercaseText(
                text = stringResource(R.string.history_on_list),
                style = MaterialTheme.typography.labelLarge,
                color = MaterialTheme.colorScheme.primary,
            )
        }
    } else {
        SecondaryButton(
            text = stringResource(R.string.history_add),
            onClick = onAdd,
            icon = painterResource(R.drawable.ic_add),
            modifier = modifier,
        )
    }
}

/** "Aqui aparecem as compras de quando você toca em **Terminei**.", com o destaque na cor verde. */
@Composable
private fun EmptyHistory() {
    val html = AnnotatedString.fromHtml(stringResource(R.string.history_empty))
    val accent = SpanStyle(color = MaterialTheme.colorScheme.primary)
    val text = buildAnnotatedString {
        append(html.text)
        html.spanStyles.forEach { addStyle(accent, it.start, it.end) }
    }
    Text(
        text = text,
        style = MaterialTheme.typography.bodyMedium,
        color = MaterialTheme.colorScheme.onSurface,
        modifier = Modifier.fillMaxWidth().padding(top = 24.dp),
    )
}
