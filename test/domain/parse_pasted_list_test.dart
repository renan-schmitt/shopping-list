import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/catalog/embedded_catalog.g.dart';
import 'package:lista_de_compras/src/domain/parse_speech.dart';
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

/// Lista recebida pelo WhatsApp → produtos (#68), com o catálogo real e listas no formato das reais.
void main() {
  final index = CatalogIndex(embeddedCatalog);
  final parsePasted = ParsePastedListUseCase(ItemTextParser(index), index);

  void expectPasted(String text, List<Parsed> expected) => expect(
    parsePasted(text)
        .map(
          (item) =>
              (item.name, item.match?.product.id, item.quantity, item.detail),
        )
        .toList(),
    expected,
    reason: text,
  );

  test('um produto por linha', () {
    expectPasted('arroz\nfeijão\nleite\n', [
      p('arroz', 'rice'),
      p('feijão', 'beans'),
      p('leite', 'milk'),
    ]);
  });

  test('texto do "Enviar" volta igual', () {
    expectPasted(
      '*Lista de compras*\n\n*Hortifrúti*\n- Banana (6)\n\n*Frios e laticínios*\n- Leite desnatado (2 litros)\n- Queijo',
      [
        p('Banana', 'banana', quantity: qty(6)),
        p('Leite desnatado', 'skim_milk', quantity: qty(2, QuantityUnit.liter)),
        p('Queijo', 'cheese'),
      ],
    );
  });

  test('marcadores e numeração', () {
    final expected = [
      p('Arroz', 'rice'),
      p('Feijão', 'beans'),
      p('Café', 'coffee'),
    ];
    expectPasted('• Arroz\n• Feijão\n• Café', expected);
    expectPasted('1. Arroz\n2. Feijão\n3. Café', expected);
    expectPasted('1) Arroz\n2) Feijão\n3) Café', expected);
    expectPasted('1- Arroz\n2 - Feijão\n3 – Café', expected);
    expectPasted('☐ Arroz\n[ ] Feijão\n[x] Café', expected);
    expectPasted('🛒 Arroz\n✅ Feijão\n▪️ Café', expected);
  });

  test('quantidade depois do produto', () {
    expectPasted(
      'Arroz 5kg\nLeite 2 litros\nOvos 1 dúzia\nBanana x6\nTomate 2x\nLaranja meia dúzia',
      [
        p('Arroz', 'rice', quantity: qty(5, QuantityUnit.kilogram)),
        p('Leite', 'milk', quantity: qty(2, QuantityUnit.liter)),
        p('Ovos', 'egg', quantity: qty(1, QuantityUnit.dozen)),
        p('Banana', 'banana', quantity: qty(6)),
        p('Tomate', 'tomato', quantity: qty(2)),
        p('Laranja', 'orange', quantity: qty(1, QuantityUnit.halfDozen)),
      ],
    );
  });

  test('quantidade antes do produto', () {
    expectPasted('2 kg de arroz\n5kg feijão\n1,5 kg de carne moída', [
      p('arroz', 'rice', quantity: qty(2, QuantityUnit.kilogram)),
      p('feijão', 'beans', quantity: qty(5, QuantityUnit.kilogram)),
      p(
        'carne moída',
        'ground_beef',
        quantity: qty(1.5, QuantityUnit.kilogram),
      ),
    ]);
  });

  test('mensagens copiadas com nome e hora', () {
    expectPasted(
      '[18:23, 24/11/2026] Maria: Mãe, traz do mercado:\n'
      '[18:23, 24/11/2026] Maria: arroz e feijão\n'
      '[18:24, 24/11/2026] Maria: 2 litros de leite\n'
      '24/11/2026 18:25 - Maria: café',
      [
        p('arroz', 'rice'),
        p('feijão', 'beans'),
        p('leite', 'milk', quantity: qty(2, QuantityUnit.liter)),
        p('café', 'coffee'),
      ],
    );
  });

  test('títulos de seção e de lista são pulados', () {
    expectPasted(
      'LISTA DO MERCADO\nLimpeza:\ndetergente\nHortifruti: alface, tomate\nMercearia\narroz',
      [
        p('detergente', 'dish_detergent'),
        p('alface', 'lettuce'),
        p('tomate', 'tomato'),
        p('arroz', 'rice'),
      ],
    );
  });

  test('vários produtos numa linha', () {
    expectPasted('arroz, feijão, macarrão e óleo', [
      p('arroz', 'rice'),
      p('feijão', 'beans'),
      p('macarrão', 'pasta'),
      p('óleo', 'cooking_oil'),
    ]);
  });

  test('negrito e itálico saem', () {
    expectPasted('*Arroz*\n_Feijão_\n~Café~', [
      p('Arroz', 'rice'),
      p('Feijão', 'beans'),
      p('Café', 'coffee'),
    ]);
  });

  test('produto desconhecido guarda o nome', () {
    expectPasted('- Zabumbinha (2)', [p('Zabumbinha', null, quantity: qty(2))]);
  });

  test('o mesmo produto duas vezes entra uma vez', () {
    expectPasted('Leite\nArroz\nleites (2)', [
      p('Leite', 'milk'),
      p('Arroz', 'rice'),
    ]);
  });

  test('texto sem produtos', () {
    expect(parsePasted(''), isEmpty);
    expect(parsePasted('*Lista de compras*\n\n- \n:)'), isEmpty);
  });

  test('rodapé do "Enviar" (nome do app e link) não vira produto', () {
    expectPasted(
      '*Lista de compras*\n\n*Hortifrúti*\n- Banana (6)\n\nMente Alerta - Lista de Compras\nhttps://play.google.com/store/apps/details?id=br.com.mentealerta.listadecompras',
      [p('Banana', 'banana', quantity: qty(6))],
    );
  });
}
