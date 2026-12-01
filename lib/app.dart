import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/list/list_screen.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// O app: um só tema (segue o modo escuro do sistema), pt-BR, e uma só tela, a da lista, com as outras
/// por cima dela, sem biblioteca de navegação.
class ListaDeComprasApp extends ConsumerWidget {
  const ListaDeComprasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance =
        ref.watch(appearanceProvider).value ??
        ref.read(appearancePreferencesProvider).state.value;
    return MaterialApp(
      onGenerateTitle: (context) => AppStrings.of(context).appName,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppStrings.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppStrings.supportedLocales,
      theme: ThemeData(useMaterial3: true),
      builder: (context, child) {
        // O tamanho da letra dos Ajustes vale em cima do do sistema, até 200% no total; o tema é montado
        // depois, já com a escala final, para o espaçamento entre letras acompanhar.
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: scaledTextScaler(media.textScaler, appearance.fontSize),
          ),
          child: Builder(
            builder: (context) {
              final theme = buildComicThemeData(
                context,
                accent: appearance.accent,
              );
              final dark = theme.brightness == Brightness.dark;
              return Theme(
                data: theme,
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    systemNavigationBarColor: Colors.transparent,
                    systemNavigationBarContrastEnforced: false,
                    statusBarIconBrightness: dark
                        ? Brightness.light
                        : Brightness.dark,
                    statusBarBrightness: dark
                        ? Brightness.dark
                        : Brightness.light,
                    systemNavigationBarIconBrightness: dark
                        ? Brightness.light
                        : Brightness.dark,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: child,
                  ),
                ),
              );
            },
          ),
        );
      },
      home: const BackScope(child: _Home()),
    );
  }
}

/// Maior escala de letra do app (200%), do sistema e dos Ajustes juntos.
const _maxTextScale = 2.0;

/// A escala de letra do sistema multiplicada pela escolha dos Ajustes. Para aumentar, não passa de 200%
/// (nem baixa a do sistema, se ela já passa disso); "Pequeno" diminui a do sistema.
TextScaler scaledTextScaler(TextScaler system, FontSizeChoice choice) {
  if (choice == FontSizeChoice.normal) return system;
  const sample = 100.0;
  final base = system.scale(sample) / sample;
  final scaled = base * choice.factor;
  if (scaled < base) return TextScaler.linear(scaled);
  return TextScaler.linear(max(base, min(scaled, _maxTextScale)));
}

/// A única tela do app. Também recebe a lista mandada pelo "Compartilhar" do celular (#135): com o app
/// fechado, no início; já aberto, pelo fluxo de compartilhamentos.
///
class _Home extends ConsumerStatefulWidget {
  const _Home();

  @override
  ConsumerState<_Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<_Home> {
  String? _receivedText;
  StreamSubscription<List<SharedMediaFile>>? _shares;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    ref.read(premiumRepositoryProvider).start();
    _lifecycle = AppLifecycleListener(
      onResume: ref.read(fullVersionTrialProvider).refresh,
    );
    unawaited(_listenForShares());
  }

  Future<void> _listenForShares() async {
    final sharing = ReceiveSharingIntent.instance;
    try {
      _takeText(await sharing.getInitialMedia());
      _shares = sharing.getMediaStream().listen(
        _takeText,
        onError: (Object _) {},
      );
    } on Object {
      // Sem o plugin de compartilhamento (ex.: nos testes), o app só não recebe listas de fora.
    }
  }

  /// A lista recebida: só texto; nunca vai para log.
  void _takeText(List<SharedMediaFile> media) {
    final text = media
        .where(
          (file) =>
              file.type == SharedMediaType.text ||
              file.type == SharedMediaType.url,
        )
        .map((file) => file.path)
        .firstOrNull;
    if (text == null || !mounted) return;
    setState(() => _receivedText = text);
    unawaited(ReceiveSharingIntent.instance.reset());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_shares?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListScreen(
      receivedText: _receivedText,
      onReceivedTextConsume: () => setState(() => _receivedText = null),
    );
  }
}
