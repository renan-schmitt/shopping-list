import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/text_normalizer.dart';
import 'package:lista_de_compras/src/normalization/unit_match.dart';

/// Número encontrado no começo de uma lista de palavras e quantas palavras ele ocupa.
class NumberMatch extends Equatable {
  const NumberMatch(this.amount, this.wordCount);

  final double amount;
  final int wordCount;

  @override
  List<Object?> get props => [amount, wordCount];
}

/// Reconhece o número (plano §1.2) no começo de [words] ("**dois** litros de leite", "**meio** quilo",
/// "**1,5** kg"). Devolve o valor e quantas palavras ele ocupa, para quem separa a frase saber onde
/// começa a unidade, ou `null` se não há número.
///
/// Aceita por extenso de um a vinte (masculino e feminino, com ou sem acento), "meio"/"meia",
/// "dois e meio" e dígitos com vírgula ou ponto ("2", "1,5", "0.5"). Só valores maiores que zero.
///
/// Em "meia dúzia" não há número: a expressão inteira é a unidade [QuantityUnit.halfDozen] (ver
/// `matchUnit`), e não 0,5 × dúzia.
NumberMatch? matchNumber(List<String> words) {
  if (words.isEmpty) return null;
  final first = normalize(words.first);
  if (matchUnit(words)?.unit == QuantityUnit.halfDozen) return null;
  final whole = _words[first] ?? _parseDigits(first);
  if (whole == null) return null;
  final next = words.skip(1).take(2).map(normalize).toList();
  final andHalf =
      next.length == 2 &&
      next[0] == 'e' &&
      (next[1] == 'meio' || next[1] == 'meia');
  return whole >= 1 && andHalf
      ? NumberMatch(whole + _half, 3)
      : NumberMatch(whole, 1);
}

/// "2", "1,5" ou "0.5" → valor, se for maior que zero.
double? _parseDigits(String word) {
  if (!_digits.hasMatch(word)) return null;
  final value = double.tryParse(word.replaceAll(',', '.'));
  return value != null && value > 0 ? value : null;
}

final _digits = RegExp(r'^\d+([.,]\d+)?$');

const _half = 0.5;

/// Números por extenso, já sem acento (`normalize`).
final Map<String, double> _words = () {
  final map = <String, double>{};
  void number(num value, List<String> keys) {
    for (final key in keys) {
      map[key] = value.toDouble();
    }
  }

  number(_half, ['meio', 'meia']);
  number(1, ['um', 'uma']);
  number(2, ['dois', 'duas']);
  number(3, ['tres']);
  number(4, ['quatro']);
  number(5, ['cinco']);
  number(6, ['seis']);
  number(7, ['sete']);
  number(8, ['oito']);
  number(9, ['nove']);
  number(10, ['dez']);
  number(11, ['onze']);
  number(12, ['doze']);
  number(13, ['treze']);
  number(14, ['quatorze', 'catorze']);
  number(15, ['quinze']);
  number(16, ['dezesseis', 'dezasseis']);
  number(17, ['dezessete', 'dezassete']);
  number(18, ['dezoito']);
  number(19, ['dezenove', 'dezanove']);
  number(20, ['vinte']);
  return map;
}();
