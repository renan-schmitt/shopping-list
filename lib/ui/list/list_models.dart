import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/ids.dart';
import 'package:lista_de_compras/src/domain/list_item.dart';
import 'package:lista_de_compras/src/domain/observe_products.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';

/// Estado da tela da lista.
sealed class ListUiState {
  const ListUiState();
}

/// O banco ainda não respondeu: a tela fica em branco, sem mostrar "lista vazia" por engano.
class ListLoading extends ListUiState {
  const ListLoading();
}

class ListEmpty extends ListUiState {
  const ListEmpty();
}

/// Lista com produtos. A tela se adapta sozinha (#52), sem "modo No mercado" guardado: riscar o
/// primeiro produto já é "estou comprando" ([isShopping]), e o "Terminei" mostra quantos faltam
/// ([remaining]).
class ListContentState extends ListUiState {
  ListContentState(this.sections)
    : isShopping = sections.any(
        (section) => section.rows.any((row) => row.checked),
      ),
      remaining = sections.fold(
        0,
        (sum, section) =>
            sum + section.rows.where((row) => !row.checked).length,
      ),
      total = sections.fold(0, (sum, section) => sum + section.rows.length);

  final List<SectionUi> sections;
  final bool isShopping;
  final int remaining;

  /// Todos os produtos, riscados ou não: os que saem ao jogar a lista fora (#58).
  final int total;

  /// Há o que comprar: só então aparece o "Enviar" (#67).
  bool get canShare => remaining > 0;
}

/// Seção com título e os produtos dela, na ordem em que entraram. A seção dos riscados ([bought]) vem
/// sempre por último e não tem nome aqui: a tela mostra "Já peguei" (#121), das strings.
class SectionUi extends Equatable {
  const SectionUi(this.id, this.name, this.rows, {this.bought = false});

  /// "Já peguei": os riscados de todas as seções, na ordem das seções.
  factory SectionUi.bought(List<ListRowUi> rows) =>
      SectionUi(boughtId, '', rows, bought: true);

  static const boughtId = 'bought';

  final String id;
  final String name;
  final List<ListRowUi> rows;
  final bool bought;

  @override
  List<Object?> get props => [id, name, rows, bought];
}

/// Linha do produto: marca de riscar → nome (com detalhe e quantidade) → ícone.
class ListRowUi extends Equatable {
  const ListRowUi({
    required this.id,
    required this.name,
    required this.icon,
    this.detail,
    this.quantity,
    this.checked = false,
  });

  final ListItemId id;
  final String name;
  final String? detail;
  final Quantity? quantity;
  final bool checked;
  final CatalogIcon icon;

  @override
  List<Object?> get props => [id.value, name, detail, quantity, checked, icon];
}

/// "Está faltando?" no topo da folha (#64): "Faz [days] dias que você comprou [name]. Está faltando?",
/// com o ícone do produto. [product] volta para o ViewModel no **Sim** ou no **Não**.
class SuggestionUi extends Equatable {
  const SuggestionUi(this.product, this.name, this.days, this.icon);

  final OverdueProduct product;
  final String name;
  final int days;
  final CatalogIcon icon;

  @override
  List<Object?> get props => [product, name, days, icon];
}

/// Aviso no meio da tela: com "Desfazer" depois de uma ação, o do fim da primeira semana ou o pedido
/// de avaliação.
sealed class ListNotice extends Equatable {
  const ListNotice();
}

/// "Terminei" (#57): [bought] produtos comprados, [remaining] ficaram na lista.
class FinishedNotice extends ListNotice {
  const FinishedNotice(this.bought, this.remaining);

  final int bought;
  final int remaining;

  @override
  List<Object?> get props => [bought, remaining];
}

/// "Jogar a lista fora" (#58).
class ClearedNotice extends ListNotice {
  const ClearedNotice();

  @override
  List<Object?> get props => const [];
}

/// "Tirar da lista" na edição: "Feijão saiu da lista.".
class RemovedNotice extends ListNotice {
  const RemovedNotice(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// Fim da primeira semana (#89): "A partir de amanhã, o app continua de graça, com alguns
/// anúncios…", com **Conhecer a versão completa** no lugar do "Desfazer".
class WeekEndingNotice extends ListNotice {
  const WeekEndingNotice();

  @override
  List<Object?> get props => const [];
}

/// Pedido de avaliação na loja (plano §3.10), depois do **Certo** do Terminei: **Avaliar o app** no
/// lugar do "Desfazer" e **Agora não** no lugar do **Certo**.
class RatingNotice extends ListNotice {
  const RatingNotice();

  @override
  List<Object?> get props => const [];
}

/// Linha do item, também usada na lista "Adicionados" da tela de adicionar (#122).
extension ListItemToRow on ListItem {
  ListRowUi toRow(CatalogIndex index) => ListRowUi(
    id: id,
    name: name,
    detail: detail,
    quantity: quantity,
    checked: checked,
    icon: index.icon(productId, sectionId),
  );
}

/// O ícone do item que entraria na lista para um produto sem seção conhecida ("Outros").
CatalogIcon iconForProduct(CatalogIndex index, String? productId) =>
    index.icon(productId, CatalogSection.otherId);
