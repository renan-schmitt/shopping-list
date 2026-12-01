import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// Tela dos screenshots, como no app Kotlin: 411dp de largura, xhdpi (densidade 2), 2200dp de altura.
const screenshotSize = Size(411, 2200);

/// Carrega as fontes do app: o teste usa uma fonte de quadradinhos se ninguém carregar as de verdade.
Future<void> loadAppFonts() async {
  for (final (family, asset) in [
    ('Bangers', 'assets/fonts/Bangers-Regular.ttf'),
    ('LexendDeca', 'assets/fonts/LexendDeca-Bold.ttf'),
  ]) {
    final loader = FontLoader(family)..addFont(rootBundle.load(asset));
    await loader.load();
  }
}

/// Monta [child] com o tema do app, na tela dos screenshots, com a [fontScale] do sistema (1, 1,5 ou 2)
/// no modo claro ou [dark] e com a cor de destaque [accent]. Espera os SVG carregarem.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  double fontScale = 1,
  AccentChoice accent = AccentChoice.green,
  Size size = screenshotSize,
}) async {
  await tester.runAsync(loadAppFonts);
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        devicePixelRatio: 2,
        textScaler: TextScaler.linear(fontScale),
        platformBrightness: dark ? Brightness.dark : Brightness.light,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppStrings.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppStrings.supportedLocales,
        builder: (context, home) => Theme(
          data: buildComicThemeData(context, accent: accent),
          child: Material(
            type: MaterialType.transparency,
            child: BackScope(child: home!),
          ),
        ),
        home: child,
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}
