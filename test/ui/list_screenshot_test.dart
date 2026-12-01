import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/ui/list/change_list_content.dart';
import 'package:lista_de_compras/ui/list/list_content.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';

import 'list_samples.dart';
import 'screenshot_support.dart';

/// Screenshots da tela da lista com a fonte do sistema em 100%, 150% e 200%, no modo claro e no escuro
/// (plano §4.6), comprando e antes de riscar, e do modo "Alterar a lista".
///
/// Gravar: `flutter test --update-goldens test/ui`. Conferir: `flutter test test/ui`.
void main() {
  Future<void> capture(
    WidgetTester tester,
    String name,
    ListUiState state, {
    bool dark = false,
    double font = 1,
    Size size = screenshotSize,
  }) async {
    await pumpScreen(
      tester,
      ListContent(uiState: state, hasSettings: true, onShare: () {}),
      dark: dark,
      fontScale: font,
      size: size,
    );
    await expectLater(
      find.byType(ListContent),
      matchesGoldenFile('goldens/list_$name.png'),
    );
  }

  testWidgets(
    'claro, fonte 100%',
    (tester) => capture(tester, 'light_font100', sampleListState),
  );
  testWidgets(
    'claro, fonte 200%',
    (tester) => capture(tester, 'light_font200', sampleListState, font: 2),
  );
  const tablet = Size(1024, 640);
  testWidgets(
    'tablet, claro, fonte 100%',
    (tester) =>
        capture(tester, 'tablet_light_font100', sampleListState, size: tablet),
  );
  testWidgets(
    'tablet, claro, fonte 200%',
    (tester) => capture(
      tester,
      'tablet_light_font200',
      sampleListState,
      font: 2,
      size: tablet,
    ),
  );
  testWidgets(
    'tablet, escuro, fonte 200%',
    (tester) => capture(
      tester,
      'tablet_dark_font200',
      sampleListState,
      dark: true,
      font: 2,
      size: tablet,
    ),
  );
  testWidgets(
    'escuro, fonte 100%',
    (tester) => capture(tester, 'dark_font100', sampleListState, dark: true),
  );
  testWidgets(
    'antes de riscar, claro, fonte 100%',
    (tester) => capture(
      tester,
      'not_shopping_light_font100',
      sampleListStateNotShopping,
    ),
  );
  testWidgets(
    'lista vazia',
    (tester) => capture(
      tester,
      'empty_light_font100',
      const ListEmpty(),
      size: const Size(411, 891),
    ),
  );

  testWidgets('alterar a lista, claro, fonte 100%', (tester) async {
    await pumpScreen(
      tester,
      ChangeListContent(
        uiState: sampleListState,
        onEdit: (_) {},
        onClear: () {},
        onClose: () {},
      ),
    );
    await expectLater(
      find.byType(ChangeListContent),
      matchesGoldenFile('goldens/list_change_light_font100.png'),
    );
  });
}
