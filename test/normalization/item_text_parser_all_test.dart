import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/item_text_parser.dart';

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

/// Frase com vários produtos → um item por produto, com o catálogo real (#48).
void main() {
  final parser = ItemTextParser(CatalogIndex(embeddedCatalog));

  void expectAll(String text, List<Parsed> expected) => expect(
    parser
        .parseAll(text)
        .map(
          (item) =>
              (item.name, item.match?.product.id, item.quantity, item.detail),
        )
        .toList(),
    expected,
    reason: text,
  );

  final rice = p('arroz', 'rice');
  final beans = p('feijão', 'beans');
  final milk = p('leite', 'milk');

  test('exemplo da tarefa', () {
    final twoLitersOfMilk = p(
      'leite',
      'milk',
      quantity: qty(2, QuantityUnit.liter),
    );
    expectAll('arroz, feijão e dois litros de leite', [
      rice,
      beans,
      twoLitersOfMilk,
    ]);
    expectAll('arroz feijão e dois litros de leite', [
      rice,
      beans,
      twoLitersOfMilk,
    ]);
    expectAll('arroz feijão dois litros de leite', [
      rice,
      beans,
      twoLitersOfMilk,
    ]);
  });

  test('sem pontuação, como vem da voz', () {
    expectAll('arroz feijão e leite', [rice, beans, milk]);
    expectAll('arroz feijão leite', [rice, beans, milk]);
    expectAll('Arroz Feijão Leite', [
      p('Arroz', 'rice'),
      p('Feijão', 'beans'),
      p('Leite', 'milk'),
    ]);
    expectAll('dois quilos de arroz uma dúzia de ovos', [
      p('arroz', 'rice', quantity: qty(2, QuantityUnit.kilogram)),
      p('ovos', 'egg', quantity: qty(1, QuantityUnit.dozen)),
    ]);
    expectAll('3 bananas 2 melancias', [
      p('bananas', 'banana', quantity: qty(3)),
      p('melancias', 'watermelon', quantity: qty(2)),
    ]);
  });

  test('separa em pontuação e quebra de linha', () {
    expectAll('arroz;feijão;leite', [rice, beans, milk]);
    expectAll('arroz. feijão. leite.', [rice, beans, milk]);
    expectAll('arroz\nfeijão\r\nleite', [rice, beans, milk]);
    expectAll('arroz,, feijão ,e leite', [rice, beans, milk]);
  });

  test('vírgula e ponto entre dígitos são decimais', () {
    expectAll('1,5 kg de batata, 0.5 kg de carne moída', [
      p('batata', 'potato', quantity: qty(1.5, QuantityUnit.kilogram)),
      p(
        'carne moída',
        'ground_beef',
        quantity: qty(0.5, QuantityUnit.kilogram),
      ),
    ]);
  });

  test('nomes do catálogo com "e" ou "de" ficam inteiros', () {
    expectAll('biscoito água e sal e leite', [
      p('biscoito água e sal', 'water_cracker'),
      milk,
    ]);
    expectAll('biscoito água e sal leite', [
      p('biscoito água e sal', 'water_cracker'),
      milk,
    ]);
    expectAll('leite de coco arroz', [
      p('leite de coco', 'coconut_milk'),
      rice,
    ]);
    expectAll('farinha de trigo e açúcar', [
      p('farinha de trigo', 'wheat_flour'),
      p('açúcar', 'sugar'),
    ]);
    expectAll('leite desnatado feijão preto', [
      p('leite desnatado', 'skim_milk'),
      p('feijão preto', 'black_beans'),
    ]);
  });

  test('"e" separa produtos fora de nomes do catálogo', () {
    expectAll('biscoito e sal', [p('biscoito', 'biscuit'), p('sal', 'salt')]);
    expectAll('dois e meio quilos de batata e sal', [
      p('batata', 'potato', quantity: qty(2.5, QuantityUnit.kilogram)),
      p('sal', 'salt'),
    ]);
  });

  test('palavra de ligação antes de um produto não separa', () {
    expectAll('frango com batata', [
      p('frango', 'whole_chicken', detail: 'com batata'),
    ]);
    expectAll('café sem açúcar e leite', [
      p('café', 'coffee', detail: 'sem açúcar'),
      milk,
    ]);
    expectAll('queijo para pão de queijo', [
      p('queijo', 'cheese', detail: 'para pão de queijo'),
    ]);
  });

  test('palavras sem fronteira são detalhe do produto anterior', () {
    expectAll('café da marca X arroz', [
      p('café', 'coffee', detail: 'da marca X'),
      rice,
    ]);
    expectAll('tomate bem maduro e leite', [
      p('tomate', 'tomato', detail: 'bem maduro'),
      milk,
    ]);
    expectAll('café três corações', [
      p('café', 'coffee', detail: 'três corações'),
    ]);
    expectAll('leite dois litros', [p('leite', 'milk', detail: 'dois litros')]);
  });

  test('produto desconhecido vai até a próxima fronteira', () {
    expectAll('treco esquisito arroz', [p('treco esquisito', null), rice]);
    expectAll('arroz treco esquisito', [
      p('arroz', 'rice', detail: 'treco esquisito'),
    ]);
    expectAll('arroz e treco esquisito', [rice, p('treco esquisito', null)]);
    expectAll('dois pacotes de xyzabc leite', [
      p('xyzabc', null, quantity: qty(2, QuantityUnit.package)),
      milk,
    ]);
    expectAll('xyzabc 2 leites', [
      p('xyzabc', null),
      p('leites', 'milk', quantity: qty(2)),
    ]);
  });

  test('limite conhecido: dois desconhecidos seguidos são um item só', () {
    expectAll('xyzabc qwerty', [p('xyzabc qwerty', null)]);
  });

  test('um produto só dá o mesmo que parse', () {
    for (final text in [
      'dois litros de leite desnatado',
      'café da marca X',
      'uma caixa de fósforo',
      'meia dúzia de ovos',
    ]) {
      expect(parser.parseAll(text), [parser.parse(text)], reason: text);
    }
  });

  test('sem produto não há o que pôr na lista', () {
    expectAll('', []);
    expectAll('  ,  . ; \n ', []);
    expectAll('e', []);
    expectAll('e e, e', []);
    expectAll('2 kg', []);
    expectAll('e leite', [milk]);
    expectAll('arroz e', [rice]);
  });
}
