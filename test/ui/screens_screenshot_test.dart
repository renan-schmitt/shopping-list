import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/src/catalog/catalog_model.dart';
import 'package:lista_de_compras/src/domain/quantity.dart';
import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:lista_de_compras/ui/components/undo_notice.dart';
import 'package:lista_de_compras/ui/edit/edit_screen.dart';
import 'package:lista_de_compras/ui/edit/edit_view_model.dart';
import 'package:lista_de_compras/ui/full_version/full_version_screen.dart';
import 'package:lista_de_compras/ui/full_version/full_version_view_model.dart';
import 'package:lista_de_compras/ui/history/history_screen.dart';
import 'package:lista_de_compras/ui/history/history_view_model.dart';
import 'package:lista_de_compras/ui/list/clear_list_dialog.dart';
import 'package:lista_de_compras/ui/settings/settings_screen.dart';
import 'package:lista_de_compras/ui/settings/settings_view_model.dart';

import 'screenshot_support.dart';

/// Screenshots das telas de edição, histórico, versão completa, ajustes, aviso e confirmação, com a
/// fonte em 100% e 200%. Gravar: `flutter test --update-goldens test/ui`.
void main() {
  const milk = FluentIcon('Glass of milk');
  final editing = EditEditing(
    name: 'Leite',
    detail: 'desnatado',
    quantity: Quantity(2, QuantityUnit.liter),
    canDecrease: true,
    icon: milk,
    section: const EditSectionUi(
      'deli_dairy',
      'Frios e laticínios',
      FluentIcon('Cheese wedge'),
    ),
    sections: const [
      EditSectionUi('produce', 'Hortifrúti', FluentIcon('Leafy green')),
      EditSectionUi(
        'deli_dairy',
        'Frios e laticínios',
        FluentIcon('Cheese wedge'),
      ),
    ],
  );

  final history = HistoryPurchases([
    PurchaseUi('a', 1, [
      PurchasedRowUi(
        name: 'Leite',
        quantity: Quantity(2, QuantityUnit.liter),
        icon: milk,
        onList: true,
      ),
      const PurchasedRowUi(
        name: 'Biscoito de polvilho salgado da padaria da esquina',
        quantity: null,
        icon: FluentIcon('Rice cracker'),
      ),
    ]),
    PurchaseUi('b', 12, [
      PurchasedRowUi(
        name: 'Banana',
        quantity: Quantity(6),
        icon: const FluentIcon('Banana'),
      ),
    ]),
  ], hasOlder: true);

  for (final font in [1.0, 2.0]) {
    final suffix = 'font${(font * 100).round()}';
    testWidgets('edição $suffix', (tester) async {
      await pumpScreen(tester, EditContent(uiState: editing), fontScale: font);
      await expectLater(
        find.byType(EditContent),
        matchesGoldenFile('goldens/edit_light_$suffix.png'),
      );
    });
    testWidgets('escolha da seção $suffix', (tester) async {
      await pumpScreen(
        tester,
        EditContent(uiState: editing.copyWith(choosingSection: true)),
        fontScale: font,
      );
      await expectLater(
        find.byType(EditContent),
        matchesGoldenFile('goldens/edit_section_light_$suffix.png'),
      );
    });
    testWidgets('histórico $suffix', (tester) async {
      await pumpScreen(
        tester,
        HistoryContent(uiState: history),
        fontScale: font,
      );
      await expectLater(
        find.byType(HistoryContent),
        matchesGoldenFile('goldens/history_light_$suffix.png'),
      );
    });
    testWidgets('versão completa $suffix', (tester) async {
      await pumpScreen(
        tester,
        const FullVersionContent(
          uiState: FullVersionUiState(isComplete: false, price: 'R\$ 19,90'),
        ),
        fontScale: font,
      );
      await expectLater(
        find.byType(FullVersionContent),
        matchesGoldenFile('goldens/full_version_light_$suffix.png'),
      );
    });
    testWidgets('ajustes $suffix', (tester) async {
      await pumpScreen(
        tester,
        const SettingsContent(
          uiState: SettingsContentState(personalizedAds: true),
        ),
        fontScale: font,
      );
      await expectLater(
        find.byType(SettingsContent),
        matchesGoldenFile('goldens/settings_light_$suffix.png'),
      );
    });
    testWidgets('confirmação de jogar fora $suffix', (tester) async {
      await pumpScreen(
        tester,
        ClearListDialog(total: 12, onConfirm: () {}, onDismiss: () {}),
        fontScale: font,
      );
      await expectLater(
        find.byType(ClearListDialog),
        matchesGoldenFile('goldens/clear_list_light_$suffix.png'),
      );
    });
    testWidgets('aviso $suffix', (tester) async {
      await pumpScreen(
        tester,
        Center(
          child: UndoNotice(
            message: 'Feijão saiu da lista.',
            onUndo: () {},
            onDismiss: () {},
          ),
        ),
        fontScale: font,
      );
      await expectLater(
        find.byType(UndoNotice),
        matchesGoldenFile('goldens/notice_light_$suffix.png'),
      );
    });
    testWidgets('pedido de avaliação $suffix', (tester) async {
      await pumpScreen(
        tester,
        Center(
          child: UndoNotice(
            message:
                'Está gostando do app? Sua avaliação na Play Store ajuda '
                'outras pessoas a conhecer o app.',
            actionText: 'Avaliar o app',
            dismissText: 'Agora não',
            onUndo: () {},
            onDismiss: () {},
          ),
        ),
        fontScale: font,
      );
      await expectLater(
        find.byType(UndoNotice),
        matchesGoldenFile('goldens/rating_notice_light_$suffix.png'),
      );
    });
  }

  testWidgets('versão completa, teste em andamento', (tester) async {
    await pumpScreen(
      tester,
      const FullVersionContent(
        uiState: FullVersionUiState(
          isComplete: false,
          price: 'R\$ 19,90',
          trial: TrialStatus(TrialPhase.active, daysLeft: 9),
        ),
      ),
    );
    await expectLater(
      find.byType(FullVersionContent),
      matchesGoldenFile('goldens/full_version_trial_active_light_font100.png'),
    );
  });

  testWidgets('ajustes, laranja, escuro', (tester) async {
    await pumpScreen(
      tester,
      const SettingsContent(
        uiState: SettingsContentState(
          personalizedAds: false,
          appearance: AppearanceState(
            fontSize: FontSizeChoice.large,
            accent: AccentChoice.orange,
          ),
        ),
      ),
      dark: true,
      accent: AccentChoice.orange,
    );
    await expectLater(
      find.byType(SettingsContent),
      matchesGoldenFile('goldens/settings_orange_dark_font100.png'),
    );
  });

  testWidgets('ajustes, azul', (tester) async {
    await pumpScreen(
      tester,
      const SettingsContent(
        uiState: SettingsContentState(
          personalizedAds: true,
          appearance: AppearanceState(accent: AccentChoice.blue),
        ),
      ),
      accent: AccentChoice.blue,
    );
    await expectLater(
      find.byType(SettingsContent),
      matchesGoldenFile('goldens/settings_blue_light_font100.png'),
    );
  });
}
