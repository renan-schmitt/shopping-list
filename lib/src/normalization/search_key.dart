import 'package:lista_de_compras/src/normalization/singularizer.dart';
import 'package:lista_de_compras/src/normalization/text_normalizer.dart';

/// Chave de busca de um texto: todas as etapas da normalização em ordem ("Pães Franceses" → "pao frances").
String searchKey(String text) => singularize(normalize(text));
