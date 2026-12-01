import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/normalization/text_normalizer.dart';

void main() {
  test('passa para minúsculas e tira os acentos', () {
    expect(normalize('Maçã'), 'maca');
    expect(normalize('PÃO FRANCÊS'), 'pao frances');
  });

  test('tira os acentos do português', () {
    expect(normalize('açúcar'), 'acucar');
    expect(normalize('feijão'), 'feijao');
    expect(normalize('limões'), 'limoes');
    expect(normalize('café'), 'cafe');
    expect(normalize('pêssego'), 'pessego');
    expect(normalize('óleo'), 'oleo');
    expect(normalize('abóbora'), 'abobora');
    expect(normalize('pão de ló'), 'pao de lo');
    expect(normalize('à vista'), 'a vista');
    expect(normalize('aípim'), 'aipim');
    expect(normalize('lingüiça'), 'linguica');
  });

  test('mantém o texto sem acento', () {
    expect(normalize('arroz'), 'arroz');
    expect(normalize('leite 1l'), 'leite 1l');
  });

  test('tira espaços das pontas e junta os repetidos', () {
    expect(normalize('  pão   de\tsal \n'), 'pao de sal');
    expect(normalize('   '), '');
  });

  test('tira acentos soltos, como alguns teclados mandam', () {
    // "a" + til combinante e "c" + cedilha combinante.
    expect(normalize('Maçã'), 'maca');
  });

  test('mantém hífen e apóstrofo', () {
    expect(normalize("Farinha d'Água"), "farinha d'agua");
    expect(normalize('Erva-Mate'), 'erva-mate');
  });
}
