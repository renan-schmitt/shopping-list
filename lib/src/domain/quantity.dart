import 'package:equatable/equatable.dart';

/// Quantidade opcional de um produto ("2 leites", "meio quilo de carne moída"). Só dados: quem monta
/// o texto ("2 leites", "1 kg") é a UI.
class Quantity extends Equatable {
  Quantity(this.amount, [this.unit = QuantityUnit.unit]) {
    if (!(amount > 0 && amount.isFinite)) {
      throw ArgumentError('A quantidade precisa ser maior que zero: $amount');
    }
  }

  final double amount;
  final QuantityUnit unit;

  @override
  List<Object?> get props => [amount, unit];

  @override
  String toString() => 'Quantity($amount, ${unit.name})';
}

/// Unidades reconhecidas (plano §1.2). [unit] é a contagem simples: "2 leites" = 2 × [unit].
enum QuantityUnit {
  unit,
  kilogram,
  gram,
  liter,
  dozen,
  halfDozen,
  package,
  box,
  can,
  bottle,
  bunch,
  tray,
  jar,
}
