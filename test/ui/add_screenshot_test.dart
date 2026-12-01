import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/ui/add/add_models.dart';
import 'package:lista_de_compras/ui/add/add_screen.dart';
import 'package:lista_de_compras/ui/list/list_models.dart';

import 'add_samples.dart';
import 'screenshot_support.dart';

/// Screenshots da tela de adicionar (plano §4.6). Gravar: `flutter test --update-goldens test/ui`.
void main() {
  Future<void> capture(
    WidgetTester tester,
    String name,
    AddUiState state, {
    List<ListRowUi> added = const [],
    bool canPaste = false,
    bool dark = false,
    double font = 1,
  }) async {
    await pumpScreen(
      tester,
      AddContent(
        uiState: state,
        added: added,
        canSpeak: true,
        canPaste: canPaste,
      ),
      dark: dark,
      fontScale: font,
    );
    await expectLater(
      find.byType(AddContent),
      matchesGoldenFile('goldens/add_$name.png'),
    );
  }

  testWidgets(
    'busca, claro',
    (tester) => capture(tester, 'light_font100', sampleAddState),
  );
  testWidgets(
    'busca, claro, 200%',
    (tester) => capture(tester, 'light_font200', sampleAddState, font: 2),
  );
  testWidgets(
    'busca, escuro',
    (tester) => capture(tester, 'dark_font100', sampleAddState, dark: true),
  );
  testWidgets(
    'repetido',
    (tester) =>
        capture(tester, 'repeated_light_font100', sampleAddRepeatedState),
  );
  testWidgets(
    'explicação do microfone',
    (tester) => capture(
      tester,
      'voice_notice_light_font100',
      sampleAddVoiceNoticeState,
    ),
  );
  testWidgets(
    'ouvindo',
    (tester) =>
        capture(tester, 'listening_light_font100', sampleAddListeningState),
  );
  testWidgets(
    'adicionados',
    (tester) => capture(
      tester,
      'added_light_font100',
      sampleAddAddedState,
      added: sampleAdded,
    ),
  );
  testWidgets(
    'colar',
    (tester) => capture(
      tester,
      'paste_light_font100',
      sampleAddAddedState,
      added: sampleAdded,
      canPaste: true,
    ),
  );
  testWidgets(
    'conferência',
    (tester) => capture(tester, 'review_light_font100', sampleAddReviewState),
  );
  testWidgets(
    'conferência, edição',
    (tester) => capture(
      tester,
      'review_editing_light_font100',
      sampleAddReviewEditingState,
    ),
  );
}
