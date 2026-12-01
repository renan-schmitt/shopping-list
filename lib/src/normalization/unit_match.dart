import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/singularizer.dart';
import 'package:lista_de_compras/src/normalization/text_normalizer.dart';

/// Unidade encontrada no começo de uma lista de palavras e quantas palavras ela ocupa.
class UnitMatch extends Equatable {
  const UnitMatch(this.unit, this.wordCount);

  final QuantityUnit unit;
  final int wordCount;

  @override
  List<Object?> get props => [unit, wordCount];
}

/// Reconhece a unidade (plano §1.2) no começo de [words], as palavras que vêm logo depois do número
/// ("dois **litros** de leite", "uma **meia dúzia** de ovos"). Devolve a unidade e quantas palavras
/// ela ocupa, para quem separa a frase saber onde começa o produto, ou `null` se não há unidade.
///
/// Aceita maiúsculas, acentos, plural, abreviações ("kg", "cx", "pct") e diminutivos ("caixinha").
/// Expressões mais longas ganham: "meia dúzia" é [QuantityUnit.halfDozen], não "meia" + "dúzia".
UnitMatch? matchUnit(List<String> words) {
  final keys = words.take(_maxWords).map(_unitKey).toList();
  for (var count = keys.length; count >= 1; count--) {
    final unit = _units[keys.take(count).join(' ')];
    if (unit != null) return UnitMatch(unit, count);
  }
  return null;
}

/// Chave de uma palavra na tabela: sem acento, minúscula e no singular ("Maços" → "maco").
String _unitKey(String word) {
  final normalized = normalize(word);
  return _abbreviationPlurals[normalized] ?? singularize(normalized);
}

/// Plurais curtos que o `singularize` não trata (deixa como estão palavras com menos de 3 letras).
const _abbreviationPlurals = {
  'kgs': 'kg',
  'grs': 'gr',
  'lts': 'lt',
  'dzs': 'dz',
  'uns': 'un',
  'cxs': 'cx',
};

/// Variações de cada unidade, já como chave (`_unitKey`).
final Map<String, QuantityUnit> _units = () {
  final map = <String, QuantityUnit>{};
  void unit(QuantityUnit unit, List<String> keys) {
    for (final key in keys) {
      map[key] = unit;
    }
  }

  unit(QuantityUnit.unit, ['unidade', 'un', 'und', 'unid']);
  unit(QuantityUnit.kilogram, [
    'kg',
    'quilo',
    'kilo',
    'quilograma',
    'kilograma',
  ]);
  unit(QuantityUnit.gram, ['g', 'gr', 'grama']);
  unit(QuantityUnit.liter, ['l', 'lt', 'litro']);
  unit(QuantityUnit.dozen, ['duzia', 'dz']);
  unit(QuantityUnit.halfDozen, ['meia duzia', 'meia dz']);
  unit(QuantityUnit.package, ['pacote', 'pct', 'pacotinho']);
  unit(QuantityUnit.box, ['caixa', 'cx', 'caixinha']);
  unit(QuantityUnit.can, ['lata', 'latinha']);
  unit(QuantityUnit.bottle, ['garrafa', 'garrafinha']);
  unit(QuantityUnit.bunch, ['maco', 'macinho']);
  unit(QuantityUnit.tray, ['bandeja', 'bandejinha']);
  unit(QuantityUnit.jar, ['pote', 'potinho']);
  return map;
}();

/// Maior número de palavras de uma variação da tabela ("meia duzia").
final int _maxWords = _units.keys
    .map((key) => key.split(' ').length)
    .reduce(math.max);
