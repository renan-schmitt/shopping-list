import 'dart:math' as math;

/// Quantos erros de digitação separam [typed] de [target]: letra trocada, faltando, sobrando ou duas
/// vizinhas invertidas ("mcaa" × "maca" é 1 erro). É a distância de Levenshtein com transposição
/// (Damerau restrita), usada pela busca aproximada.
///
/// Com [prefix] = `true`, compara [typed] com o começo de [target] que der menos erros, desde que esse
/// começo tenha pelo menos o tamanho de [typed] (ou seja o [target] inteiro): assim "macax" acha
/// "macaxeira" enquanto a pessoa ainda digita, sem que "pao" ache tudo que começa com "pa".
///
/// [targetStart] compara com [target] a partir dessa posição (uma palavra do meio), sem copiar o texto.
///
/// Para de contar ao passar de [max] e devolve `max + 1`: é isso que deixa a busca rápida.
int editDistance(
  String typed,
  String target,
  int max, {
  bool prefix = false,
  int targetStart = 0,
}) {
  final m = typed.length;
  final remaining = target.length - targetStart;
  // No prefixo, um começo com mais de m + max letras já passa do limite: nem precisa olhar.
  final n = prefix ? math.min(remaining, m + max) : remaining;
  final tooMany = max + 1;
  final lengthGap = prefix ? m - n : (m - n).abs();
  if (lengthGap > max) return tooMany;

  var beforePrevious = List<int>.filled(n + 1, 0);
  var previous = List<int>.generate(n + 1, (i) => i);
  var current = List<int>.filled(n + 1, 0);
  for (var i = 1; i <= m; i++) {
    current[0] = i;
    var rowMin = i;
    for (var j = 1; j <= n; j++) {
      final cost =
          typed.codeUnitAt(i - 1) == target.codeUnitAt(targetStart + j - 1)
          ? 0
          : 1;
      var value = math.min(
        math.min(previous[j] + 1, current[j - 1] + 1),
        previous[j - 1] + cost,
      );
      if (i > 1 && j > 1 && _isSwap(typed, i, target, targetStart + j)) {
        value = math.min(value, beforePrevious[j - 2] + 1);
      }
      current[j] = value;
      if (value < rowMin) rowMin = value;
    }
    if (rowMin > max) return tooMany;
    final recycled = beforePrevious;
    beforePrevious = previous;
    previous = current;
    current = recycled;
  }
  var distance = previous[n];
  if (prefix) {
    distance = previous[math.min(m, n)];
    for (var k = math.min(m, n); k <= n; k++) {
      distance = math.min(distance, previous[k]);
    }
  }
  return math.min(distance, tooMany);
}

/// As duas últimas letras de `typed[..i]` são as duas últimas de `target[..j]` invertidas.
bool _isSwap(String typed, int i, String target, int j) =>
    typed.codeUnitAt(i - 1) == target.codeUnitAt(j - 2) &&
    typed.codeUnitAt(i - 2) == target.codeUnitAt(j - 1);
