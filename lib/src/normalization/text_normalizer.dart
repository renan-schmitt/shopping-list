/// Primeira etapa da normalização (plano §1.3): tira os espaços das pontas, junta espaços repetidos,
/// passa para minúsculas e remove os acentos ("  Maçã " → "maca").
///
/// Usa uma tabela própria em vez de bibliotecas de Unicode; assim o resultado é igual no Android e
/// no iPhone. Hífen, apóstrofo e demais sinais ficam como estão.
String normalize(String text) {
  final collapsed = text.trim().replaceAll(_whitespace, ' ').toLowerCase();
  final buffer = StringBuffer();
  for (final unit in collapsed.runes) {
    if (unit >= _combiningStart && unit <= _combiningEnd) continue;
    final char = String.fromCharCode(unit);
    buffer.write(_accentFree[char] ?? char);
  }
  return buffer.toString();
}

final _whitespace = RegExp(r'\s+');

/// Acentos soltos (U+0300–U+036F), como chegam quando o teclado manda letra e acento separados.
const _combiningStart = 0x0300;
const _combiningEnd = 0x036F;

/// Letras latinas minúsculas com acento → sem acento (Latin-1 e Latin Extended-A).
final Map<String, String> _accentFree = () {
  final map = <String, String>{};
  void add(String base, String accented) {
    for (final char in accented.split('')) {
      map[char] = base;
    }
  }

  add('a', 'àáâãäåāăą');
  add('c', 'çćĉċč');
  add('d', 'ďđ');
  add('e', 'èéêëēĕėęě');
  add('g', 'ĝğġģ');
  add('h', 'ĥħ');
  add('i', 'ìíîïĩīĭįı');
  add('j', 'ĵ');
  add('k', 'ķ');
  add('l', 'ĺļľŀł');
  add('n', 'ñńņňŉ');
  add('o', 'òóôõöøōŏő');
  add('r', 'ŕŗř');
  add('s', 'śŝşš');
  add('t', 'ţťŧ');
  add('u', 'ùúûüũūŭůűų');
  add('w', 'ŵ');
  add('y', 'ýÿŷ');
  add('z', 'źżž');
  map['æ'] = 'ae';
  map['œ'] = 'oe';
  map['ß'] = 'ss';
  return map;
}();
