import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';

/// Seção do mercado com os itens da lista que estão nela, na ordem em que entraram.
class ListSection {
  const ListSection(this.section, this.items);

  final CatalogSection section;
  final List<ListItem> items;
}
