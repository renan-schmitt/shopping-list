import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/normalization/number_match.dart';

List<String> _words(String text) => text.split(' ');

void _expectNumber(double expected, String text, {int wordCount = 1}) => expect(
  matchNumber(_words(text)),
  NumberMatch(expected, wordCount),
  reason: text,
);

void _expectNoNumber(String text) =>
    expect(matchNumber(_words(text)), isNull, reason: text);

void main() {
  test('reconhece de um a vinte por extenso', () {
    const numbers = [
      'um',
      'dois',
      'três',
      'quatro',
      'cinco',
      'seis',
      'sete',
      'oito',
      'nove',
      'dez', //
      'onze',
      'doze',
      'treze',
      'quatorze',
      'quinze',
      'dezesseis',
      'dezessete',
      'dezoito',
      'dezenove',
      'vinte',
    ];
    for (final (index, word) in numbers.indexed) {
      _expectNumber(index + 1.0, word);
    }
  });

  test('reconhece o feminino', () {
    _expectNumber(1, 'uma dúzia de ovos');
    _expectNumber(2, 'duas caixas de leite');
  });

  test('reconhece grafias alternativas', () {
    _expectNumber(14, 'catorze');
    _expectNumber(16, 'dezasseis');
    _expectNumber(17, 'dezassete');
    _expectNumber(19, 'dezanove');
  });

  test('ignora maiúsculas e acentos', () {
    _expectNumber(3, 'Três');
    _expectNumber(3, 'tres');
    _expectNumber(2, 'DUAS');
  });

  test('reconhece meio', () {
    _expectNumber(0.5, 'meio quilo de carne moída');
    _expectNumber(0.5, 'meia melancia');
  });

  test('reconhece inteiro e meio', () {
    _expectNumber(2.5, 'dois e meio quilos', wordCount: 3);
    _expectNumber(1.5, 'uma e meia', wordCount: 3);
    _expectNumber(1.5, '1 e meio', wordCount: 3);
  });

  test('"e" sem meio não faz parte do número', () {
    _expectNumber(2, 'dois e três');
    _expectNumber(2, 'dois e');
  });

  test('meia dúzia é unidade, não número', () {
    _expectNoNumber('meia dúzia de ovos');
    _expectNoNumber('meia duzia');
    _expectNoNumber('meia dz');
  });

  test('reconhece dígitos', () {
    _expectNumber(2, '2 litros de leite');
    _expectNumber(12, '12');
    _expectNumber(1.5, '1,5 kg');
    _expectNumber(1.5, '1.5');
    _expectNumber(0.5, '0,5');
  });

  test('recusa zero e dígitos inválidos', () {
    _expectNoNumber('0');
    _expectNoNumber('0,0');
    _expectNoNumber('-2');
    _expectNoNumber('1,2,3');
    _expectNoNumber('1,');
    _expectNoNumber(',5');
    _expectNoNumber('2kg');
  });

  test('devolve nulo sem número', () {
    _expectNoNumber('leite');
    _expectNoNumber('e meio');
    expect(matchNumber(const []), isNull);
  });

  test('só olha a primeira palavra', () => _expectNoNumber('leite dois'));
}
