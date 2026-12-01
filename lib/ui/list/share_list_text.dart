import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/core/app_links.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';
import 'package:lista_de_compras/ui/list/quantity_text.dart';

/// Texto do "Enviar" (#67, plano §1.6): só o que falta comprar, agrupado por seção na ordem
/// do mercado, com o negrito do WhatsApp (`*`) no título e nas seções. Os riscados ("Já peguei") ficam
/// de fora. A quantidade vem entre parênteses, como aparece na lista:
///
/// ```
/// *Lista de compras*
///
/// *Frios e laticínios*
/// - Leite desnatado (2 litros)
/// - Queijo
///
/// Mente Alerta - Lista de Compras
/// https://play.google.com/...
/// ```
String shareListText(
  List<SectionUi> sections,
  AppStrings strings,
  String locale,
) {
  final out = StringBuffer(strings.shareListTitle);
  for (final section in sections.where((section) => !section.bought)) {
    final rows = section.rows.where((row) => !row.checked).toList();
    if (rows.isEmpty) continue;
    out
      ..write('\n\n')
      ..write(strings.shareListSection(section.name));
    for (final row in rows) {
      out
        ..write('\n')
        ..write(_shareLine(row, strings, locale));
    }
  }
  // No fim, o nome do app e o link, para quem recebe poder instalar.
  out
    ..write('\n\n')
    ..write(strings.shareListApp)
    ..write('\n')
    ..write(appStoreUrl);
  return out.toString();
}

String _shareLine(ListRowUi row, AppStrings strings, String locale) {
  final withDetail = row.detail == null
      ? row.name
      : strings.listItemNameWithDetail(row.name, row.detail!);
  final fullName = withDetail.isEmpty
      ? withDetail
      : withDetail[0].toUpperCase() + withDetail.substring(1);
  final quantity = row.quantity;
  if (quantity == null) return strings.shareListItem(fullName);
  return strings.shareListItemWithQuantity(
    fullName,
    formatQuantity(quantity, strings, locale),
  );
}
