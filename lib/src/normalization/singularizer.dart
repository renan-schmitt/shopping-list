/// Segunda etapa da normalização (plano §1.3): passa cada palavra do plural para o singular
/// ("paes franceses" → "pao frances", "limoes" → "limao").
///
/// Recebe o texto já passado pela `normalize` (minúsculas, sem acento). O resultado é só chave de
/// busca, nunca aparece na tela: o importante é que singular e plural caiam na mesma chave, mesmo
/// quando ela não é uma palavra de verdade ("brocolis" → "brocoli"). Hífen separa palavras
/// ("graos-de-bico" → "grao-de-bico"); palavras com dígito ou com menos de 3 letras ficam como estão.
String singularize(String text) =>
    text.replaceAllMapped(_word, (match) => _singularizeWord(match[0]!));

final _word = RegExp('[^ -]+');
final _hasDigit = RegExp(r'\p{Nd}', unicode: true);

const _minLength = 3;

String _singularizeWord(String word) {
  if (word.length < _minLength || _hasDigit.hasMatch(word)) return word;
  if (_invariable.contains(word)) return word;
  final irregular = _irregular[word];
  if (irregular != null) return irregular;
  for (final (plural, singular) in _suffixRules) {
    if (word.endsWith(plural)) {
      return word.substring(0, word.length - plural.length) + singular;
    }
  }
  return word;
}

/// Terminam em "s" no singular; sem acento não dá para saber pela regra ("frances" × "tomates").
const _invariable = {
  'lapis',
  'ananas',
  'gas',
  'mes',
  'pires',
  'onibus',
  'virus',
  'bonus',
  'simples',
  'anis', //
  'mais', 'cais', 'dois', 'tres', 'seis',
  'frances', 'ingles', 'japones', 'chines', 'portugues', 'holandes',
};

/// Plurais que as regras de [_suffixRules] errariam.
const _irregular = {
  'maes': 'mae',
  'franceses': 'frances',
  'ingleses': 'ingles',
  'japoneses': 'japones',
  'chineses': 'chines',
  'portugueses': 'portugues',
  'holandeses': 'holandes',
  'meses': 'mes',
  'gases': 'gas',
  'pures': 'pure',
  'pernis': 'pernil',
  'barris': 'barril',
  'funis': 'funil',
  'azuis': 'azul',
  'bois': 'boi',
  'reis': 'rei',
  'uteis': 'util',
  'fosseis': 'fossil',
};

/// Terminação do plural → do singular; vale a primeira que bater, por isso "s" fica por último.
const _suffixRules = <(String, String)>[
  ('oes', 'ao'), // limoes, feijoes, pimentoes
  ('aes', 'ao'), // paes, alemaes
  ('ais', 'al'), // cereais, integrais, sais
  ('eis', 'el'), // pasteis, descartaveis
  ('ois', 'ol'), // lencois, girassois
  ('ns', 'm'), // atuns, pudins, vagens, bombons
  ('ares', 'ar'), // acucares
  ('eres', 'er'), // colheres, hamburgueres
  ('ires', 'ir'),
  ('ores', 'or'), // flores, licores
  ('ures', 'ur'),
  ('zes', 'z'), // nozes
  ('s', ''), // bananas, tomates, abacaxis, macas, graos
];
