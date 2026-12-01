import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/normalization/edit_distance.dart';

void main() {
  test('conta letra trocada, faltando e sobrando', () {
    expect(editDistance('arroz', 'arroz', 2), 0);
    expect(editDistance('arros', 'arroz', 2), 1);
    expect(editDistance('fejao', 'feijao', 2), 1);
    expect(editDistance('feijjao', 'feijao', 2), 1);
    expect(editDistance('fjao', 'feijao', 2), 2);
  });

  test('duas letras vizinhas trocadas contam como um erro', () {
    expect(editDistance('mcaa', 'maca', 2), 1);
    expect(editDistance('macaxiera', 'macaxeira', 2), 1);
  });

  test('para de contar ao passar do limite', () {
    expect(editDistance('banana', 'xyz', 1), 2);
    expect(editDistance('leite', 'manteiga', 2), 3);
    expect(editDistance('', 'a', 0), 1);
  });

  test('textos vazios', () {
    expect(editDistance('', '', 1), 0);
    expect(editDistance('ab', '', 2), 2);
  });

  test(
    'prefixo compara com o melhor começo, de pelo menos o tamanho do digitado',
    () {
      expect(editDistance('macax', 'macaxeira', 1, prefix: true), 0);
      expect(editDistance('mcax', 'macaxeira', 1, prefix: true), 1);
      expect(editDistance('fejao', 'feijao preto', 1, prefix: true), 1);
      expect(editDistance('bananna', 'banana', 1, prefix: true), 1);
      expect(editDistance('pao', 'pera', 1, prefix: true), 2);
    },
  );

  test('começa numa palavra do meio do alvo', () {
    expect(
      editDistance('moda', 'carne moida', 1, prefix: true, targetStart: 6),
      1,
    );
    expect(editDistance('moida', 'carne moida', 1, targetStart: 6), 0);
  });

  test('prefixo ignora o resto de um alvo longo', () {
    expect(
      editDistance('arros', 'arroz parboilizado tipo um', 1, prefix: true),
      1,
    );
  });

  test('sem prefixo, o alvo inteiro conta', () {
    expect(editDistance('macax', 'macaxeira', 1), 2);
  });
}
