package br.com.mentealerta.listadecompras

import br.com.mentealerta.listadecompras.catalog.EmbeddedCatalog

/** Seção do catálogo com a quantidade de produtos, para o app de iPhone mostrar o `shared` funcionando. */
data class SectionPreview(val id: String, val name: String, val productCount: Int)

/** Seções do catálogo embarcado, na ordem do mercado. Só para o app de iPhone inicial (fase 5). */
fun catalogSectionPreviews(): List<SectionPreview> {
    val catalog = EmbeddedCatalog.catalog
    return catalog.sections.map { section ->
        SectionPreview(section.id, section.name, catalog.products.count { it.sectionId == section.id })
    }
}
