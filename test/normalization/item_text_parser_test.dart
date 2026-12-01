import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';

/// Resultado sem o objeto do catálogo, para comparar só o que importa.
typedef Parsed = (
  String name,
  String? productId,
  Quantity? quantity,
  String? detail,
);

Parsed p(
  String name,
  String? productId, {
  Quantity? quantity,
  String? detail,
}) => (name, productId, quantity, detail);

Quantity qty(num amount, [QuantityUnit unit = QuantityUnit.unit]) =>
    Quantity(amount.toDouble(), unit);

Parsed _summary(ParsedItem item) =>
    (item.name, item.match?.product.id, item.quantity, item.detail);

/// Texto de um produto → quantidade, unidade, produto e detalhe, com o catálogo real (#47).
void main() {
  final parser = ItemTextParser(CatalogIndex(embeddedCatalog));

  Parsed? parse(String text) => parser.parse(text).let(_summary);

  void expectParsed(String text, Parsed expected) =>
      expect(parse(text), expected, reason: text);

  test('exemplos do plano', () {
    expectParsed(
      'dois litros de leite',
      p('leite', 'milk', quantity: qty(2, QuantityUnit.liter)),
    );
    expectParsed(
      'meio quilo de carne moída',
      p(
        'carne moída',
        'ground_beef',
        quantity: qty(0.5, QuantityUnit.kilogram),
      ),
    );
    expectParsed(
      'uma dúzia de ovos',
      p('ovos', 'egg', quantity: qty(1, QuantityUnit.dozen)),
    );
    expectParsed(
      '1 kg de carne moída',
      p('carne moída', 'ground_beef', quantity: qty(1, QuantityUnit.kilogram)),
    );
    expectParsed('2 leites', p('leites', 'milk', quantity: qty(2)));
  });

  test('a variante do catálogo ganha do detalhe', () {
    expectParsed(
      'dois litros de leite desnatado',
      p('leite desnatado', 'skim_milk', quantity: qty(2, QuantityUnit.liter)),
    );
    expectParsed('arroz integral', p('arroz integral', 'brown_rice'));
    expectParsed(
      'pão de queijo congelado',
      p('pão de queijo congelado', 'frozen_cheese_bread'),
    );
  });

  test('o que sobra depois do produto é o detalhe, como foi escrito', () {
    expectParsed('café da marca X', p('café', 'coffee', detail: 'da marca X'));
    expectParsed(
      'tomate bem maduro',
      p('tomate', 'tomato', detail: 'bem maduro'),
    );
    expectParsed(
      '3 litros de Leite Desnatado da Marca Boa',
      p(
        'Leite Desnatado',
        'skim_milk',
        quantity: qty(3, QuantityUnit.liter),
        detail: 'da Marca Boa',
      ),
    );
    expectParsed(
      '2 pacotes de café pilão',
      p(
        'café',
        'coffee',
        quantity: qty(2, QuantityUnit.package),
        detail: 'pilão',
      ),
    );
  });

  test('a quantidade é opcional', () {
    expectParsed('leite', p('leite', 'milk'));
    expectParsed('Carne moída', p('Carne moída', 'ground_beef'));
    expectParsed('feijão preto', p('feijão preto', 'black_beans'));
  });

  test('número sem unidade conta unidades', () {
    expectParsed(
      'duas melancias',
      p('melancias', 'watermelon', quantity: qty(2)),
    );
    expectParsed('dez ovos', p('ovos', 'egg', quantity: qty(10)));
    expectParsed('12 bananas', p('bananas', 'banana', quantity: qty(12)));
    expectParsed(
      'meia melancia',
      p('melancia', 'watermelon', quantity: qty(0.5)),
    );
  });

  test('unidade sem número conta um', () {
    expectParsed(
      'pacote de arroz',
      p('arroz', 'rice', quantity: qty(1, QuantityUnit.package)),
    );
    expectParsed(
      'dúzia de ovos',
      p('ovos', 'egg', quantity: qty(1, QuantityUnit.dozen)),
    );
    expectParsed(
      'meia dúzia de ovos',
      p('ovos', 'egg', quantity: qty(1, QuantityUnit.halfDozen)),
    );
    expectParsed(
      'meia dúzia de ovos caipira',
      p(
        'ovos caipira',
        'free_range_egg',
        quantity: qty(1, QuantityUnit.halfDozen),
      ),
    );
  });

  test('reconhece números de várias formas', () {
    expectParsed(
      'dois e meio quilos de batata',
      p('batata', 'potato', quantity: qty(2.5, QuantityUnit.kilogram)),
    );
    expectParsed(
      '1,5 kg de batata',
      p('batata', 'potato', quantity: qty(1.5, QuantityUnit.kilogram)),
    );
    expectParsed(
      '0.5 kg de batata',
      p('batata', 'potato', quantity: qty(0.5, QuantityUnit.kilogram)),
    );
    expectParsed(
      'TRÊS latas de sardinha',
      p('sardinha', 'sardine', quantity: qty(3, QuantityUnit.can)),
    );
    expectParsed(
      'tres latas de sardinha',
      p('sardinha', 'sardine', quantity: qty(3, QuantityUnit.can)),
    );
    expectParsed(
      'vinte pães franceses',
      p('pães franceses', 'french_bread', quantity: qty(20)),
    );
  });

  test('reconhece unidades de várias formas', () {
    expectParsed(
      '2 kg arroz',
      p('arroz', 'rice', quantity: qty(2, QuantityUnit.kilogram)),
    );
    expectParsed(
      '500 g de queijo',
      p('queijo', 'cheese', quantity: qty(500, QuantityUnit.gram)),
    );
    expectParsed(
      '200 gramas de presunto',
      p('presunto', 'ham', quantity: qty(200, QuantityUnit.gram)),
    );
    expectParsed(
      '2 cx de leite',
      p('leite', 'milk', quantity: qty(2, QuantityUnit.box)),
    );
    expectParsed(
      'uma caixinha de leite',
      p('leite', 'milk', quantity: qty(1, QuantityUnit.box)),
    );
    expectParsed(
      'duas garrafas de água',
      p('água', 'water', quantity: qty(2, QuantityUnit.bottle)),
    );
    expectParsed(
      'um maço de alface',
      p('alface', 'lettuce', quantity: qty(1, QuantityUnit.bunch)),
    );
    expectParsed(
      'uma bandeja de morango',
      p('morango', 'strawberry', quantity: qty(1, QuantityUnit.tray)),
    );
    expectParsed(
      'um pote de requeijão',
      p('requeijão', 'cream_cheese_spread', quantity: qty(1, QuantityUnit.jar)),
    );
    expectParsed(
      '3 unidades de abacate',
      p('abacate', 'avocado', quantity: qty(3)),
    );
  });

  test('o conectivo depois da unidade é opcional e de qualquer gênero', () {
    expectParsed(
      'dois litros leite',
      p('leite', 'milk', quantity: qty(2, QuantityUnit.liter)),
    );
    expectParsed(
      'um pacote da farinha de trigo',
      p(
        'farinha de trigo',
        'wheat_flour',
        quantity: qty(1, QuantityUnit.package),
      ),
    );
    expectParsed(
      'um kg do feijão',
      p('feijão', 'beans', quantity: qty(1, QuantityUnit.kilogram)),
    );
  });

  test('sinônimos e regionalismos levam ao produto canônico', () {
    final parsed = parser.parse('dois quilos de aipim');
    expect(parsed?.name, 'aipim');
    expect(parsed?.match?.product.id, 'cassava');
    expect(parsed?.match?.term?.term, 'aipim');
    expect(parsed?.quantity, qty(2, QuantityUnit.kilogram));
    expectParsed('3 macaxeiras', p('macaxeiras', 'cassava', quantity: qty(3)));
  });

  test('ignora acento, caixa e pontuação', () {
    expectParsed(
      'DOIS LITROS DE LEITE',
      p('LEITE', 'milk', quantity: qty(2, QuantityUnit.liter)),
    );
    expectParsed(
      'meio quilo de carne moida',
      p(
        'carne moida',
        'ground_beef',
        quantity: qty(0.5, QuantityUnit.kilogram),
      ),
    );
    expectParsed(
      '  dois   litros de leite. ',
      p('leite', 'milk', quantity: qty(2, QuantityUnit.liter)),
    );
  });

  test('número ou unidade que faz parte do nome de um produto', () {
    expectParsed('meia', p('meia', 'socks'));
    expectParsed('duas meias', p('meias', 'socks', quantity: qty(2)));
    expectParsed(
      'uma caixa de fósforo',
      p('caixa de fósforo', 'matches', quantity: qty(1)),
    );
    expectParsed('caixa de fósforo', p('caixa de fósforo', 'matches'));
    expectParsed(
      'dois potes de sorvete',
      p('potes de sorvete', 'ice_cream', quantity: qty(2)),
    );
  });

  test('produto desconhecido guarda todo o resto como nome', () {
    expectParsed(
      'dois pacotes de xyzabc',
      p('xyzabc', null, quantity: qty(2, QuantityUnit.package)),
    );
    expectParsed('treco esquisito', p('treco esquisito', null));
    expectParsed(
      '3 trecos esquisitos',
      p('trecos esquisitos', null, quantity: qty(3)),
    );
  });

  test('sem produto não há o que pôr na lista', () {
    expect(parse(''), isNull);
    expect(parse('   '), isNull);
    expect(parse('2 kg'), isNull);
    expect(parse('dois litros de'), isNull);
  });
}

extension<T> on T? {
  R? let<R>(R Function(T) transform) {
    final value = this;
    return value == null ? null : transform(value);
  }
}
