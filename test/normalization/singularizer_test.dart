import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/normalization/search_key.dart';
import 'package:lista_de_compras/src/normalization/singularizer.dart';

void _expectSingular(String expected, String plural) =>
    expect(singularize(plural), expected, reason: plural);

void _expectAll(List<(String, String)> pairs) {
  for (final (expected, plural) in pairs) {
    _expectSingular(expected, plural);
  }
}

void main() {
  test('tira o s final', () {
    _expectAll([
      ('banana', 'bananas'),
      ('tomate', 'tomates'),
      ('abacaxi', 'abacaxis'),
      ('caqui', 'caquis'),
      ('maca', 'macas'),
      ('ovo', 'ovos'),
      ('cafe', 'cafes'),
      ('chuchu', 'chuchus'),
      ('grao', 'graos'),
      ('alface', 'alfaces'),
      ('maionese', 'maioneses'),
      ('nugget', 'nuggets'), //
    ]);
  });

  test('transforma plurais em ão', () {
    _expectAll([
      ('limao', 'limoes'),
      ('feijao', 'feijoes'),
      ('pimentao', 'pimentoes'),
      ('melao', 'meloes'),
      ('camarao', 'camaroes'), ('pao', 'paes'), ('mao', 'maos'), //
    ]);
  });

  test('transforma plurais em is em l', () {
    _expectAll([
      ('cereal', 'cereais'),
      ('integral', 'integrais'),
      ('sal', 'sais'),
      ('pastel', 'pasteis'),
      ('descartavel', 'descartaveis'),
      ('lencol', 'lencois'),
      ('girassol', 'girassois'), //
    ]);
  });

  test('transforma ns em m', () {
    _expectAll([
      ('atum', 'atuns'),
      ('pudim', 'pudins'),
      ('vagem', 'vagens'),
      ('bombom', 'bombons'),
    ]);
  });

  test('tira o es depois de r ou z', () {
    _expectAll([
      ('acucar', 'acucares'),
      ('colher', 'colheres'),
      ('hamburguer', 'hamburgueres'),
      ('flor', 'flores'),
      ('licor', 'licores'), ('noz', 'nozes'), //
    ]);
  });

  test('usa os plurais irregulares', () {
    _expectAll([
      ('mae', 'maes'),
      ('frances', 'franceses'),
      ('ingles', 'ingleses'),
      ('japones', 'japoneses'),
      ('mes', 'meses'),
      ('gas', 'gases'),
      ('pure', 'pures'),
      ('pernil', 'pernis'),
      ('barril', 'barris'),
      ('funil', 'funis'),
      ('azul', 'azuis'),
      ('boi', 'bois'),
      ('util', 'uteis'), //
    ]);
  });

  test('mantém palavras que terminam em s no singular', () {
    for (final word in [
      'lapis',
      'ananas',
      'gas',
      'mes',
      'pires',
      'onibus',
      'virus',
      'simples',
      'anis',
      'frances',
      'ingles',
    ]) {
      _expectSingular(word, word);
    }
  });

  test('mantém palavras no singular', () {
    for (final word in [
      'arroz',
      'leite',
      'limao',
      'pao',
      'acucar',
      'pastel',
      'atum',
      'feijao',
      'cuscuz',
      'noz',
    ]) {
      _expectSingular(word, word);
    }
  });

  test('singulariza cada palavra de uma frase', () {
    _expectAll([
      ('pao frances', 'paes franceses'),
      ('feijao preto', 'feijoes pretos'),
      ('pao de queijo', 'paes de queijo'),
      ('lencol de casal', 'lencois de casal'), //
    ]);
  });

  test('trata o hífen como separador de palavras', () {
    _expectAll([
      ('grao-de-bico', 'graos-de-bico'),
      ('couve-flor', 'couves-flores'),
      ('banana-da-terra', 'bananas-da-terra'),
      ('erva-mate', 'erva-mate'), //
    ]);
  });

  test('mantém palavras curtas e com dígitos', () {
    _expectAll([
      ('os', 'os'),
      ('leite 2l', 'leites 2l'),
      ('12ovos', '12ovos'),
      ('', ''),
    ]);
  });

  test('singular e plural têm a mesma chave de busca', () {
    const pairs = [
      ('Maçã', 'Maçãs'),
      ('Pão francês', 'Pães franceses'),
      ('Feijão', 'Feijões'),
      ('Limão', 'limões'),
      ('Pastel', 'pastéis'),
      ('Açúcar', 'açúcares'),
      ('Purê', 'purês'),
      ('Grão-de-bico', 'Grãos-de-bico'),
      ('Mãe', 'mães'), //
    ];
    for (final (singular, plural) in pairs) {
      expect(searchKey(singular), searchKey(plural), reason: plural);
    }
  });

  test('a chave de busca normaliza e depois singulariza', () {
    expect(searchKey('  PÃES   Franceses '), 'pao frances');
  });
}
