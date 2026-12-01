import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/unit_match.dart';

List<String> _words(String text) => text.split(' ');

void _expectUnit(QuantityUnit expected, String text, {int wordCount = 1}) =>
    expect(
      matchUnit(_words(text)),
      UnitMatch(expected, wordCount),
      reason: text,
    );

void _expectUnits(QuantityUnit expected, List<String> texts) {
  for (final text in texts) {
    _expectUnit(expected, text);
  }
}

void main() {
  test(
    'reconhece unidade',
    () => _expectUnits(QuantityUnit.unit, [
      'unidade',
      'unidades',
      'un',
      'und',
      'unid',
    ]),
  );

  test(
    'reconhece quilo',
    () => _expectUnits(QuantityUnit.kilogram, [
      'kg',
      'kgs',
      'quilo',
      'quilos',
      'kilo',
      'kilos',
      'quilograma',
      'quilogramas',
      'kilograma', //
    ]),
  );

  test(
    'reconhece grama',
    () =>
        _expectUnits(QuantityUnit.gram, ['g', 'gr', 'grs', 'grama', 'gramas']),
  );

  test(
    'reconhece litro',
    () =>
        _expectUnits(QuantityUnit.liter, ['l', 'lt', 'lts', 'litro', 'litros']),
  );

  test(
    'reconhece dúzia',
    () => _expectUnits(QuantityUnit.dozen, ['dúzia', 'dúzias', 'duzia', 'dz']),
  );

  test('reconhece meia dúzia como duas palavras', () {
    _expectUnit(QuantityUnit.halfDozen, 'meia dúzia de ovos', wordCount: 2);
    _expectUnit(QuantityUnit.halfDozen, 'meia duzia', wordCount: 2);
    _expectUnit(QuantityUnit.halfDozen, 'meia dz', wordCount: 2);
  });

  test('reconhece embalagens', () {
    _expectUnits(QuantityUnit.package, [
      'pacote',
      'pacotes',
      'pct',
      'pacotinho',
    ]);
    _expectUnits(QuantityUnit.box, [
      'caixa',
      'caixas',
      'cx',
      'cxs',
      'caixinha',
    ]);
    _expectUnits(QuantityUnit.can, ['lata', 'latas', 'latinha', 'latinhas']);
    _expectUnits(QuantityUnit.bottle, ['garrafa', 'garrafas', 'garrafinha']);
    _expectUnits(QuantityUnit.bunch, ['maço', 'maços', 'maco', 'macinho']);
    _expectUnits(QuantityUnit.tray, ['bandeja', 'bandejas', 'bandejinha']);
    _expectUnits(QuantityUnit.jar, ['pote', 'potes', 'potinho']);
  });

  test('ignora maiúsculas e acentos', () {
    _expectUnits(QuantityUnit.liter, ['LITROS', 'Litro']);
    _expectUnits(QuantityUnit.kilogram, ['KG', 'Quilos']);
    _expectUnits(QuantityUnit.bunch, ['MAÇOS']);
    _expectUnit(QuantityUnit.halfDozen, 'Meia Dúzia', wordCount: 2);
  });

  test('só olha as primeiras palavras', () {
    _expectUnit(QuantityUnit.liter, 'litros de leite desnatado');
    _expectUnit(QuantityUnit.kilogram, 'quilo de carne moída');
    expect(matchUnit(_words('leite de um litro')), isNull);
  });

  test('devolve nulo sem unidade', () {
    expect(matchUnit(_words('leite')), isNull);
    expect(matchUnit(_words('meia')), isNull);
    expect(matchUnit(_words('meia calça')), isNull);
    expect(matchUnit(_words('molho de tomate')), isNull);
    expect(matchUnit(const []), isNull);
  });

  test('toda unidade é reconhecida', () {
    const samples = [
      'unidade',
      'kg',
      'grama',
      'litro',
      'duzia',
      'meia duzia',
      'pacote',
      'caixa',
      'lata',
      'garrafa', //
      'maco', 'bandeja', 'pote',
    ];
    expect(
      samples.map((text) => matchUnit(_words(text))?.unit).nonNulls.toSet(),
      QuantityUnit.values.toSet(),
    );
  });
}
