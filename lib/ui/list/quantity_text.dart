import 'package:intl/intl.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';

const _half = 0.5;
const _maxFractionDigits = 3;

/// Monta o texto da quantidade (plano §1.1): contagem simples só com o número ("2"), demais
/// unidades com o nome ("1 kg", "2 litros", "meia dúzia"). Decimais seguem o idioma ("1,5 kg") e
/// meia unidade aparece como "½".
String formatQuantity(Quantity quantity, AppStrings strings, String locale) {
  if (quantity.unit == QuantityUnit.halfDozen && quantity.amount == 1.0) {
    return strings.quantityOneHalfDozen;
  }
  final number = quantity.amount == _half
      ? strings.quantityHalf
      : (NumberFormat.decimalPattern(
          locale,
        )..maximumFractionDigits = _maxFractionDigits).format(quantity.amount);
  // Plural pela parte inteira, como em português: 0,5 e 1,5 ficam no singular ("½ litro", "1,5 litro").
  // Abaixo de 1 conta como 1.
  final count = quantity.amount.toInt() < 1 ? 1 : quantity.amount.toInt();
  return switch (quantity.unit) {
    QuantityUnit.unit => strings.quantityUnit(count, number),
    QuantityUnit.kilogram => strings.quantityKilogram(count, number),
    QuantityUnit.gram => strings.quantityGram(count, number),
    QuantityUnit.liter => strings.quantityLiter(count, number),
    QuantityUnit.dozen => strings.quantityDozen(count, number),
    QuantityUnit.halfDozen => strings.quantityHalfDozen(count, number),
    QuantityUnit.package => strings.quantityPackage(count, number),
    QuantityUnit.box => strings.quantityBox(count, number),
    QuantityUnit.can => strings.quantityCan(count, number),
    QuantityUnit.bottle => strings.quantityBottle(count, number),
    QuantityUnit.bunch => strings.quantityBunch(count, number),
    QuantityUnit.tray => strings.quantityTray(count, number),
    QuantityUnit.jar => strings.quantityJar(count, number),
  };
}
