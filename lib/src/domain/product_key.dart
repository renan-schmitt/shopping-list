import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/normalization/search_key.dart';

/// Chave que junta os nomes do mesmo produto, na escolha de seção (#56) e na previsão (#63): o `id`
/// do produto do catálogo (um `id` antigo vira o do produto que o absorveu), qualquer que seja o nome
/// usado ("aipim" e "mandioca" juntos), ou, para produto desconhecido, a chave de busca do nome
/// ("Sabões de coco" = "sabão de coco").
String productKey(String? productId, String name, CatalogIndex index) =>
    productId != null
    ? (index.product(productId)?.id ?? productId)
    : searchKey(name);
