import 'package:equatable/equatable.dart';
import 'package:lista_de_compras/src/catalog/catalog_index.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/number_match.dart';
import 'package:lista_de_compras/src/normalization/pasted_list_cleaner.dart';
import 'package:lista_de_compras/src/normalization/string_utils.dart';
import 'package:lista_de_compras/src/normalization/text_normalizer.dart';
import 'package:lista_de_compras/src/normalization/unit_match.dart';

/// Texto de um produto separado em partes, pronto para virar item da lista.
class ParsedItem extends Equatable {
  const ParsedItem({
    required this.name,
    required this.match,
    required this.quantity,
    required this.detail,
  });

  /// Palavras do produto como a pessoa escreveu ou falou ("leites", "Carne moída").
  final String name;

  /// Produto do catálogo; `null` quando o app não reconhece o nome.
  final ProductMatch? match;

  /// `null` quando a pessoa não informou quantidade.
  final Quantity? quantity;

  /// O que sobra depois do produto, como foi escrito ("da marca X"); `null` quando não sobra nada.
  final String? detail;

  /// O mesmo produto com outro [name] e, se vier, outro [match].
  ParsedItem copyWith({String? name, ProductMatch? match}) => ParsedItem(
    name: name ?? this.name,
    match: match ?? this.match,
    quantity: quantity,
    detail: detail,
  );

  /// O mesmo produto com outra quantidade e outro detalhe, que podem ser `null`.
  ParsedItem withQuantityAndDetail(Quantity? quantity, String? detail) =>
      ParsedItem(name: name, match: match, quantity: quantity, detail: detail);

  @override
  List<Object?> get props => [name, match, quantity, detail];
}

/// Lê o texto que a pessoa escreveu ou falou e o transforma em itens da lista.
///
/// [parse] separa o texto de **um** produto em quantidade, unidade, produto e detalhe (plano §1.2):
/// "dois litros de leite" → 2 × litro de Leite; "meio quilo de carne moída"; "uma dúzia de ovos";
/// "café da marca X" → Café com detalhe "da marca X".
///
/// Ordem: número ([matchNumber]), unidade ([matchUnit]) seguida ou não de "de/da/do", produto e
/// detalhe. Tudo é opcional menos o produto; unidade sem número vale 1 ("pacote de arroz").
///
/// O produto é o maior começo do texto restante que o catálogo reconhece ([CatalogIndex.resolve]):
/// "leite desnatado" é o produto Leite desnatado, não Leite com detalhe. Quando o número ou a unidade
/// também fazem parte de um nome do catálogo ("meia" é o produto Meia, "caixa de fósforo" é termo de
/// Fósforo), vale a leitura em que o produto reconhecido vai mais longe no texto; no empate, o nome
/// mais longo. Sem produto reconhecido, o nome é todo o texto depois da quantidade.
///
/// [parseAll] separa uma frase com vários produtos ("arroz feijão e dois litros de leite") e lê cada
/// um com [parse] (plano §3.3).
class ItemTextParser {
  ItemTextParser(this._index);

  final CatalogIndex _index;

  /// `null` quando não há produto: texto vazio ou só quantidade ("2 kg").
  ParsedItem? parse(String text) => _parseWords(_words(text));

  /// Separa [text] em produtos (plano §3.3), na ordem em que aparecem; vazia quando não há produto.
  ///
  /// Separa em vírgula, ponto, ponto-e-vírgula e quebra de linha (vírgula e ponto entre dígitos não:
  /// "1,5 kg"). Sem pontuação, como vem da voz, as fronteiras vêm do catálogo. Depois do começo de
  /// cada item (quantidade e o maior nome que o catálogo conhece, então "biscoito água e sal" e
  /// "pão de queijo" ficam inteiros), um novo item começa:
  /// - na palavra "e", que é descartada;
  /// - onde começa um produto conhecido, com ou sem quantidade antes ("arroz **dois litros de leite**").
  ///
  /// Só nome ou sinônimo exato gera fronteira, sem a busca aproximada. Depois de uma palavra de
  /// ligação o produto não separa: "frango com batata" é Frango com detalhe "com batata". O resto
  /// fica no item: detalhe de um produto conhecido ou parte do nome de um desconhecido. Por isso
  /// dois desconhecidos seguidos, sem "e", viram um item só.
  List<ParsedItem> parseAll(String text) => [
    for (final piece in splitOnSeparators(text))
      for (final segment in _segments(_words(piece))) ?_parseWords(segment),
  ];

  ParsedItem? _parseWords(List<String> words) {
    if (words.isEmpty) return null;
    final readings = _readings(words);
    return _bestKnown(readings, words)?.toParsedItem(words) ??
        readings.first.unknown(words);
  }

  /// Leitura em que o produto reconhecido vai mais longe; no empate, a com menos quantidade.
  _ParsedReading? _bestKnown(List<_Reading> readings, List<String> words) {
    _ParsedReading? best;
    for (final reading in readings) {
      final candidate = reading.known(words, _index);
      if (candidate == null) continue;
      if (best == null ||
          candidate.productEnd > best.productEnd ||
          (candidate.productEnd == best.productEnd &&
              candidate.reading.start < best.reading.start)) {
        best = candidate;
      }
    }
    return best;
  }

  /// Leituras possíveis, da que usa mais palavras como quantidade para a que não usa nenhuma.
  List<_Reading> _readings(List<String> words) {
    final number = matchNumber(words);
    final afterNumber = number?.wordCount ?? 0;
    final unit = matchUnit(words.skip(afterNumber).toList());
    return [
      if (unit != null)
        () {
          final afterUnit = afterNumber + unit.wordCount;
          final next = afterUnit < words.length
              ? normalize(words[afterUnit])
              : null;
          final connector = next != null && _connectors.contains(next);
          return _Reading(
            afterUnit + (connector ? 1 : 0),
            Quantity(number?.amount ?? 1.0, unit.unit),
          );
        }(),
      if (number != null) _Reading(afterNumber, Quantity(number.amount)),
      const _Reading(0, null),
    ];
  }

  /// Separa as palavras de um trecho sem pontuação em grupos, um por produto.
  List<List<String>> _segments(List<String> words) {
    final result = <List<String>>[];
    var start = 0;
    while (start < words.length) {
      if (normalize(words[start]) == _and) {
        start++;
        continue;
      }
      var end = start + _headSize(words.sublist(start));
      while (end < words.length && !_isBoundary(words, end)) {
        end++;
      }
      result.add(words.sublist(start, end));
      start = end;
    }
    return result;
  }

  /// Palavras do começo do item que nunca são fronteira: quantidade e produto conhecido; sem
  /// produto conhecido, a quantidade e ao menos uma palavra.
  int _headSize(List<String> words) {
    final readings = _readings(words);
    final known = _bestKnown(readings, words);
    if (known != null) return known.productEnd;
    final start = readings.first.start;
    return start > 1 ? start : 1;
  }

  /// Se um novo item começa em `words[position]`.
  bool _isBoundary(List<String> words, int position) {
    if (normalize(words[position]) == _and) return true;
    if (_linkingWords.contains(normalize(words[position - 1]))) return false;
    final rest = words.sublist(position);
    return _bestKnown(_readings(rest), rest) != null;
  }
}

/// Leitura em que o produto começa em [start], depois da [quantity].
class _Reading {
  const _Reading(this.start, this.quantity);

  final int start;
  final Quantity? quantity;

  /// Com o maior começo reconhecido pelo catálogo, ou `null` se nenhum é reconhecido.
  _ParsedReading? known(List<String> words, CatalogIndex index) {
    final longest = words.length < start + index.longestKeyWords
        ? words.length
        : start + index.longestKeyWords;
    for (var end = longest; end >= start + 1; end--) {
      final match = index.resolve(words.sublist(start, end).join(' '));
      if (match != null) return _ParsedReading(this, end, match);
    }
    return null;
  }

  /// Produto desconhecido: o nome é todo o resto; `null` se não sobrou nada.
  ParsedItem? unknown(List<String> words) {
    final rest = words.skip(start).toList();
    if (rest.isEmpty) return null;
    return ParsedItem(
      name: rest.join(' '),
      match: null,
      quantity: quantity,
      detail: null,
    );
  }
}

class _ParsedReading {
  const _ParsedReading(this.reading, this.productEnd, this.match);

  final _Reading reading;
  final int productEnd;
  final ProductMatch match;

  ParsedItem toParsedItem(List<String> words) {
    final rest = words.skip(productEnd).join(' ');
    return ParsedItem(
      name: words.sublist(reading.start, productEnd).join(' '),
      match: match,
      quantity: reading.quantity,
      detail: rest.isEmpty ? null : rest,
    );
  }
}

final _whitespace = RegExp(r'\s+');

/// Pontuação colada nas palavras ("leite." vindo da voz); hífen e apóstrofo ficam.
const _punctuation = {'.', ',', ';', ':', '!', '?', '"', '(', ')'};

/// Ligam a unidade ao produto: "dois litros **de** leite". Já sem acento.
const _connectors = {'de', 'da', 'do', 'das', 'dos'};

/// Antes delas um produto não começa item novo: "frango **com** batata". Já sem acento.
const _linkingWords = {
  ..._connectors,
  'com',
  'sem',
  'para',
  'pra',
  'em',
  'no',
  'na',
  'nos',
  'nas',
};

/// Separa produtos fora de um nome do catálogo: "arroz **e** feijão".
const _and = 'e';

List<String> _words(String text) => [
  for (final piece in text.split(_whitespace))
    if (trimChars(piece, _punctuation).isNotEmpty)
      trimChars(piece, _punctuation),
];
