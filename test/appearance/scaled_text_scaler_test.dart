import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/app.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';

/// O tamanho da letra dos Ajustes multiplica o do sistema, sem passar de 200%.
void main() {
  double scale(double system, FontSizeChoice choice) =>
      scaledTextScaler(TextScaler.linear(system), choice).scale(100) / 100;

  test('normal deixa o do sistema como está', () {
    expect(scale(1.3, FontSizeChoice.normal), closeTo(1.3, 0.001));
  });

  test('pequeno diminui o do sistema', () {
    expect(scale(1, FontSizeChoice.small), closeTo(0.75, 0.001));
    expect(scale(1.3, FontSizeChoice.small), closeTo(0.975, 0.001));
    expect(scale(2.5, FontSizeChoice.small), closeTo(1.875, 0.001));
  });

  test('grande e muito grande multiplicam o do sistema', () {
    expect(scale(1, FontSizeChoice.large), closeTo(1.25, 0.001));
    expect(scale(1, FontSizeChoice.extraLarge), closeTo(1.5, 0.001));
    expect(scale(1.2, FontSizeChoice.large), closeTo(1.5, 0.001));
  });

  test('nunca passa de 200%', () {
    expect(scale(1.5, FontSizeChoice.extraLarge), closeTo(2, 0.001));
  });

  test('não baixa o do sistema se ele já passa de 200%', () {
    expect(scale(2.5, FontSizeChoice.large), closeTo(2.5, 0.001));
  });
}
