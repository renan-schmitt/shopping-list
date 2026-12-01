import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/normalization/number_match.dart';
import 'package:lista_de_compras/src/normalization/search_key.dart';
import 'package:lista_de_compras/src/normalization/string_utils.dart';
import 'package:lista_de_compras/src/normalization/unit_match.dart';

/// Limpa uma lista recebida em texto, como vem do WhatsApp (#68, plano §1.6), e devolve um trecho por
/// produto, pronto para o `ItemTextParser.parseAll`:
///
/// - tira o cabeçalho de mensagem copiada ("[18:23, 24/11/2026] Maria: arroz", "24/11/2026 18:23 - Maria: arroz");
/// - tira o negrito, o itálico e o riscado do WhatsApp (`*`, `_`, `~`);
/// - tira marcadores do começo da linha ("-", "•", "☐", "[x]", emoji) e a numeração ("1.", "2)", "3-");
/// - pula títulos: linha que termina em ":" e linha que é só um dos [headings] ("Lista de compras",
///   "Hortifrúti"); com "Limpeza: detergente", fica só o que vem depois dos dois-pontos;
/// - separa em vírgula, ponto e ponto-e-vírgula, menos entre dígitos ("1,5 kg");
/// - traz para o começo a quantidade escrita depois do produto: "Leite (2 litros)", "Leite 2 litros",
///   "Arroz 5kg", "Banana x6" → "2 litros Leite", "5 kg Arroz", "6 Banana". Também separa número e
///   unidade colados ("5kg arroz") e tira o "x" de "2x".
///
/// [headings] vêm já como `searchKey`.
List<String> cleanPastedList(String text, Set<String> headings) {
  final lines = text.split(RegExp(r'\r\n|\n|\r'));
  return [
    for (final line in lines)
      if (_cleanLine(line, headings) case final cleaned?)
        for (final piece in splitOnSeparators(cleaned))
          if (_moveTrailingQuantity(piece.trim()) case final moved
              when _hasLetter.hasMatch(moved))
            moved,
  ];
}

final _hasLetter = RegExp(r'\p{L}', unicode: true);
final _letterOrDigit = RegExp(r'[\p{L}\p{Nd}]', unicode: true);
final _digit = RegExp(r'\p{Nd}', unicode: true);

/// Separa em `;`, `,` e `.`, menos `,` e `.` entre dígitos ("1,5", "0.5"). Quebra de linha também
/// separa. Usado também pelo `ItemTextParser.parseAll`.
List<String> splitOnSeparators(String text) {
  final result = <String>[];
  final current = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    final betweenDigits =
        i > 0 &&
        i + 1 < text.length &&
        _digit.hasMatch(text[i - 1]) &&
        _digit.hasMatch(text[i + 1]);
    final separates =
        _separators.contains(char) ||
        (_separatorsOutsideNumbers.contains(char) && !betweenDigits);
    if (separates) {
      result.add(current.toString());
      current.clear();
    } else {
      current.write(char);
    }
  }
  result.add(current.toString());
  return result;
}

/// A linha sem cabeçalho, formatação e marcadores; `null` quando é título.
String? _cleanLine(String line, Set<String> headings) {
  var text = line;
  for (final header in _messageHeaders) {
    text = text.replaceFirst(header, '');
  }
  text = text.split('').where((char) => !_formatting.contains(char)).join();
  text = _stripMarkers(text);
  final trimmed = text.trim();
  if (trimmed.endsWith(':') || _isShareFooter(trimmed)) return null;
  final colon = trimmed.indexOf(':');
  if (colon > 0 && headings.contains(searchKey(trimmed.substring(0, colon)))) {
    text = trimmed.substring(colon + 1);
  }
  final result = text.trim();
  if (result.isEmpty ||
      headings.contains(searchKey(trimEndChars(result, _trailingJunk)))) {
    return null;
  }
  return result;
}

/// O rodapé que o próprio app põe ao enviar a lista: o nome do app e o link para instalar.
bool _isShareFooter(String line) =>
    line.contains('://') ||
    line.toLowerCase().contains('www.') ||
    searchKey(line).contains('mente alerta');

/// Tira marcadores e numeração do começo, quantas vezes aparecerem ("1. [ ] arroz").
String _stripMarkers(String text) {
  var current = text;
  while (true) {
    var next = current;
    var start = 0;
    while (start < next.length &&
        !_letterOrDigit.hasMatch(next[start]) &&
        next[start] != '(' &&
        next[start] != '[') {
      start++;
    }
    next = next
        .substring(start)
        .replaceFirst(_checkbox, '')
        .replaceFirst(_numbering, '');
    if (next == current) return current;
    current = next;
  }
}

/// Traz a quantidade escrita depois do produto para o começo, onde o `ItemTextParser` a lê.
String _moveTrailingQuantity(String piece) {
  final parenthesis = _trailingParenthesis.firstMatch(piece);
  final head = parenthesis != null
      ? piece.substring(0, parenthesis.start)
      : piece;
  final words = _splitGlued(trimEndChars(head.trim(), _trailingJunk).trim());
  final inside = parenthesis != null
      ? _splitGlued(parenthesis.group(1)!.trim())
      : null;
  final List<String> reordered;
  if (inside != null) {
    reordered = _isQuantity(inside)
        ? [...inside, ...words]
        : [...words, ...inside];
  } else if (matchNumber(words) != null) {
    // Já começa com número: a quantidade está no lugar.
    reordered = words;
  } else {
    var tailSize = 0;
    for (var size = _maxQuantityWords; size >= 1; size--) {
      if (size < words.length &&
          _isQuantity(
            words.sublist(words.length - size),
            requireNumber: true,
          )) {
        tailSize = size;
        break;
      }
    }
    reordered = [
      ...words.sublist(words.length - tailSize),
      ...words.sublist(0, words.length - tailSize),
    ];
  }
  return reordered.join(' ');
}

/// As palavras são só uma quantidade: número com ou sem unidade ("2", "2 litros"), ou só a unidade
/// ("pacote", "meia dúzia"), que sem [requireNumber] também vale. Depois do produto e fora de
/// parênteses, exige o número: "Biscoito pacote" pode ser o nome.
bool _isQuantity(List<String> words, {bool requireNumber = false}) {
  if (words.isEmpty) return false;
  final number = matchNumber(words);
  final afterNumber = number?.wordCount ?? 0;
  final unit = matchUnit(words.skip(afterNumber).toList());
  // "Ovos meia dúzia": "meia dúzia" é unidade, mas conta como número.
  final unitOnly = !requireNumber || unit?.unit == QuantityUnit.halfDozen;
  return (number != null || (unit != null && unitOnly)) &&
      afterNumber + (unit?.wordCount ?? 0) == words.length;
}

/// Palavras, com "5kg" → "5", "kg" e "2x"/"x2" → "2".
List<String> _splitGlued(String text) => [
  for (final word in text.split(_whitespace))
    if (word.isNotEmpty) ..._unglue(word),
];

List<String> _unglue(String word) {
  final times = _times.firstMatch(word);
  if (times != null) {
    final digits = times.group(1);
    return [
      if (digits != null && digits.isNotEmpty) digits else times.group(2)!,
    ];
  }
  final glued = _gluedUnit.firstMatch(word);
  if (glued != null) return [glued.group(1)!, glued.group(2)!];
  return [word];
}

final _whitespace = RegExp(r'\s+');

const _separators = {';', '\n', '\r'};
const _separatorsOutsideNumbers = {',', '.'};

/// Negrito, itálico, riscado e código do WhatsApp.
const _formatting = {'*', '_', '~', '`'};

/// Sobras no fim de um trecho: "Leite -", "Arroz!".
const _trailingJunk = {'-', '–', '—', ':', '!', '?', ' ', '='};

/// Mensagens copiadas do WhatsApp: "[18:23, 24/11/2026] Maria: " e "24/11/2026 18:23 - Maria: ".
final _messageHeaders = [
  RegExp(r'^\s*\[[^\]]*\d{1,2}:\d{2}[^\]]*]\s*[^:]{1,40}:\s*'),
  RegExp(r'^\s*\d{1,2}/\d{1,2}/\d{2,4},?\s+\d{1,2}:\d{2}\s*-\s*[^:]{1,40}:\s*'),
];

/// "[ ]", "[x]", "( )", "(x)" no começo.
final _checkbox = RegExp(r'^[\[(]\s*[xX✓✔]?\s*[\])]\s*');

/// "1.", "2)", "3-", "4º" no começo, seguido de espaço; "1.5 kg" e "2 litros" não.
final _numbering = RegExp(r'^\d{1,2}\s*[.)\-–º°]\s+');

/// Parênteses no fim: "Leite (2 litros)".
final _trailingParenthesis = RegExp(r'\(([^()]*)\)\s*$');

/// "2x", "x2", "2X".
final _times = RegExp(r'^(?:(\d+)[xX]|[xX](\d+))$');

/// Número e unidade colados: "5kg", "500g", "2l", "1,5kg".
final _gluedUnit = RegExp(r'^(\d+(?:[.,]\d+)?)([a-zA-Z]+)$');

/// Maior quantidade escrita depois do produto: "dois e meio quilos" (número de 3 palavras + unidade).
const _maxQuantityWords = 4;
