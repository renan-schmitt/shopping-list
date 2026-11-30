package br.com.mentealerta.listadecompras.domain

import br.com.mentealerta.listadecompras.catalog.CatalogIndex
import br.com.mentealerta.listadecompras.catalog.CatalogSection
import kotlinx.coroutines.flow.first

/**
 * **Adicionar** num produto de "O que já comprei" (2026-11-29): põe o produto de volta na lista,
 * com o nome e a quantidade daquela compra, na seção do catálogo (desconhecido, em "Outros") ou na
 * que a pessoa escolheu para ele ([RememberSectionUseCase]). Produto que já está na lista, riscado
 * ou não ([productKey]), não entra de novo: um toque duplo não duplica.
 */
class AddPurchasedItemUseCase(
    private val repository: ShoppingListRepository,
    private val observeList: ObserveListUseCase,
    private val rememberSection: RememberSectionUseCase,
    private val index: CatalogIndex,
) {
    /** Devolve o item como entrou na lista, ou `null` se ele já estava lá. */
    suspend operator fun invoke(purchased: PurchasedItem): ListItem? {
        val key = productKey(purchased.productId, purchased.name, index)
        val onList = observeList().first().flatMap { it.items }
            .any { productKey(it.productId, it.name, index) == key }
        if (onList) return null
        val catalogProduct = purchased.productId?.let { index.product(it) }
        val item = ListItem.create(
            name = purchased.name,
            productId = catalogProduct?.id ?: purchased.productId,
            sectionId = catalogProduct?.sectionId ?: CatalogSection.OTHER_ID,
            quantity = purchased.quantity,
        )
        return rememberSection.choices().applyTo(item).also { repository.add(it) }
    }
}
