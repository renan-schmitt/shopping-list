import Shared
import SwiftUI

/// Tela inicial provisória: lista as seções do catálogo, lidas do `shared` (Kotlin).
struct ContentView: View {
    private let sections = CatalogPreviewKt.catalogSectionPreviews()

    var body: some View {
        NavigationStack {
            List(sections, id: \.id) { section in
                HStack {
                    Text(section.name)
                    Spacer()
                    Text("\(section.productCount)")
                        .foregroundStyle(.secondary)
                }
                .font(.title3)
                .padding(.vertical, 8)
            }
            .navigationTitle("Lista de Compras")
        }
    }
}
