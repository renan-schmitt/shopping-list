import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';

/// Acesso ao catálogo de produtos embarcado (plano §4.3), gerado de `catalog/` por
/// `dart tool/generate_catalog.dart`. O índice é montado uma vez, no primeiro uso.
class CatalogRepository {
  CatalogRepository() : _index = CatalogIndex(embeddedCatalog);

  final CatalogIndex _index;

  Catalog catalog() => _index.catalog;

  /// Índice em memória do catálogo, para achar produto por `id`, seção, nome ou sinônimo.
  CatalogIndex index() => _index;
}
