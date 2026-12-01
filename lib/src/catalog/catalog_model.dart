import 'package:equatable/equatable.dart';

/// Catálogo de produtos embarcado no app, gerado da planilha mestre em `catalog/`
/// (ver `catalog/README.md`). Só dados: os textos de nome e termo são pt-BR, e quem monta frase é a UI.
class Catalog {
  const Catalog({
    required this.sections,
    required this.products,
    required this.terms,
    required this.replacements,
    required this.retiredProductIds,
  });

  /// Seções na ordem típica do mercado; "Outros" ([CatalogSection.otherId]) é sempre a última.
  final List<CatalogSection> sections;

  /// Produtos ativos, na ordem da seção e depois na ordem dentro da seção.
  final List<CatalogProduct> products;

  /// Sinônimos e regionalismos que entram no app.
  final List<CatalogTerm> terms;

  /// Produto antigo → produto que o absorveu, para levar o histórico junto.
  final Map<String, String> replacements;

  /// `id` de todos os produtos antigos, reservados para sempre.
  final Set<String> retiredProductIds;
}

class CatalogSection extends Equatable {
  const CatalogSection(this.id, this.name, this.order, this.icon);

  /// Seção dos produtos que o app não reconhece.
  static const otherId = 'other';

  final String id;
  final String name;
  final int order;
  final CatalogIcon icon;

  @override
  List<Object?> get props => [id, name, order, icon];
}

class CatalogProduct extends Equatable {
  const CatalogProduct(
    this.id,
    this.name,
    this.sectionId,
    this.order,
    this.icon,
    this.iconFit,
  );

  final String id;
  final String name;
  final String sectionId;

  /// Posição dentro da seção.
  final int order;

  /// `null` usa o ícone da seção.
  final CatalogIcon? icon;

  /// `null` quando não há ícone próprio.
  final IconFit? iconFit;

  @override
  List<Object?> get props => [id, name, sectionId, order, icon, iconFit];
}

sealed class CatalogIcon extends Equatable {
  const CatalogIcon();
}

/// Pasta do ícone em `microsoft/fluentui-emoji`, variação Color.
class FluentIcon extends CatalogIcon {
  const FluentIcon(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// Ícone do complemento próprio.
class OwnIcon extends CatalogIcon {
  const OwnIcon(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

enum IconFit {
  /// O ícone parece o produto.
  exact,

  /// Aproximado, ex.: baguete no lugar do pãozinho.
  approx,
}

class CatalogTerm extends Equatable {
  const CatalogTerm(this.term, this.productId, this.regions);

  /// Em minúsculas e com acento, como na planilha.
  final String term;
  final String productId;

  /// Vazio = Brasil todo.
  final Set<Region> regions;

  @override
  List<Object?> get props => [term, productId, regions];
}

enum Region { north, northeast, centralSoutheast, south }
