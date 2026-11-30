package br.com.mentealerta.listadecompras.ui.history

import androidx.annotation.DrawableRes
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import br.com.mentealerta.listadecompras.catalog.CatalogIndex
import br.com.mentealerta.listadecompras.catalog.CatalogSection
import br.com.mentealerta.listadecompras.domain.AddPurchasedItemUseCase
import br.com.mentealerta.listadecompras.domain.ObserveListUseCase
import br.com.mentealerta.listadecompras.domain.ObservePurchaseHistoryUseCase
import br.com.mentealerta.listadecompras.domain.PastPurchase
import br.com.mentealerta.listadecompras.domain.PurchasedItem
import br.com.mentealerta.listadecompras.domain.Quantity
import br.com.mentealerta.listadecompras.domain.productKey
import br.com.mentealerta.listadecompras.ui.catalog.drawableRes
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/** Estado da tela "O que já comprei". */
sealed interface HistoryUiState {
    /** O banco ainda não respondeu. */
    data object Loading : HistoryUiState

    /**
     * Nenhuma compra nos dias que a versão mostra. Com [hasOlder], há compras mais antigas que só a
     * versão completa mostra (#90).
     */
    data class Empty(val hasOlder: Boolean = false) : HistoryUiState

    /**
     * Compras da mais recente para a mais antiga. Com [hasOlder], há compras mais antigas que só a
     * versão completa mostra (#90).
     */
    data class Content(val purchases: List<PurchaseUi>, val hasOlder: Boolean = false) : HistoryUiState
}

/** Compra feita há [daysAgo] dias (0 é hoje), com os produtos na ordem em que estavam na lista. */
data class PurchaseUi(val id: String, val daysAgo: Int, val rows: List<PurchasedRowUi>)

/**
 * Produto comprado: nome, quantidade (se a pessoa informou) e ícone. Com [onList], o produto já está
 * na lista de agora, e o botão **Adicionar** vira "Na lista".
 */
data class PurchasedRowUi(
    val name: String,
    val quantity: Quantity?,
    @DrawableRes val icon: Int,
    val onList: Boolean = false,
)

/**
 * "O que já comprei" (#66, plano §1.5): o histórico gravado pelo "Terminei". Na versão grátis, os
 * últimos 30 dias, com o recado da versão completa quando há compras mais antigas; na versão
 * completa, tudo (#90, [ObservePurchaseHistoryUseCase]). Cada produto tem o **Adicionar**
 * ([onAdd], 2026-11-29), que o põe de volta na lista; o que já está na lista aparece como "Na lista".
 */
class HistoryViewModel(
    observeHistory: ObservePurchaseHistoryUseCase,
    private val catalogIndex: CatalogIndex,
    observeList: ObserveListUseCase,
    private val addPurchasedItem: AddPurchasedItemUseCase,
) : ViewModel() {
    /** As compras da última emissão, para achar o produto do **Adicionar**. */
    private var purchases: Map<String, PastPurchase> = emptyMap()

    /** Um **Adicionar** por vez: dois toques seguidos não põem o produto duas vezes. */
    private val addMutex = Mutex()

    val uiState: StateFlow<HistoryUiState> = combine(observeHistory(), observeList()) { history, sections ->
        purchases = history.purchases.associateBy { it.purchase.id.value }
        val onList = sections.flatMapTo(HashSet()) { section ->
            section.items.map { productKey(it.productId, it.name, catalogIndex) }
        }
        if (history.purchases.isEmpty()) {
            HistoryUiState.Empty(history.hasOlder)
        } else {
            HistoryUiState.Content(history.purchases.map { it.toUi(onList) }, history.hasOlder)
        }
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(STOP_TIMEOUT_MILLIS), HistoryUiState.Loading)

    /** **Adicionar**: põe o produto da posição [position] da compra [purchaseId] de volta na lista. */
    fun onAdd(purchaseId: String, position: Int) {
        val item = purchases[purchaseId]?.purchase?.items?.getOrNull(position) ?: return
        viewModelScope.launch { addMutex.withLock { addPurchasedItem(item) } }
    }

    private fun PastPurchase.toUi(onList: Set<String>) = PurchaseUi(
        id = purchase.id.value,
        daysAgo = daysAgo,
        rows = purchase.items.map { it.toRow(onList) },
    )

    /** A compra não guarda a seção: produto desconhecido fica com o ícone de "Outros". */
    private fun PurchasedItem.toRow(onList: Set<String>) = PurchasedRowUi(
        name = name,
        quantity = quantity,
        icon = catalogIndex.icon(productId, CatalogSection.OTHER_ID).let { icon ->
            checkNotNull(icon.drawableRes()) { "Ícone $icon sem recurso convertido" }
        },
        onList = productKey(productId, name, catalogIndex) in onList,
    )

    private companion object {
        /** Mantém a coleta numa rotação de tela, sem reabrir a consulta. */
        const val STOP_TIMEOUT_MILLIS = 5_000L
    }
}
