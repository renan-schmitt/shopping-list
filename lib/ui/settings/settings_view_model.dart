import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:rxdart/rxdart.dart';

/// Estado da tela de ajustes.
sealed class SettingsUiState {
  const SettingsUiState();
}

/// As preferências ainda não responderam: as opções não aparecem, para não piscar no lugar errado.
class SettingsLoading extends SettingsUiState {
  const SettingsLoading();
}

/// [personalizedAds]: chave "Anúncios do meu interesse"; [showAds] é falso com a versão completa, que
/// não tem anúncios, e a chave some. [appearance]: tamanho da letra e cor de destaque.
class SettingsContentState extends SettingsUiState {
  const SettingsContentState({
    required this.personalizedAds,
    this.showAds = true,
    this.appearance = const AppearanceState(),
  });

  final bool personalizedAds;
  final bool showAds;
  final AppearanceState appearance;
}

/// Ajustes: tamanho da letra e cor do app (2026-12-01) e a chave "Anúncios do meu interesse" (plano
/// §3.7), ligada por padrão. Desligada, o app pede só anúncios não personalizados.
final settingsUiStateProvider = StreamProvider.autoDispose<SettingsUiState>((
  ref,
) {
  return Rx.combineLatest3<bool, AppearanceState, bool, SettingsUiState>(
    ref.watch(observePersonalizedAdsUseCaseProvider)(),
    ref.watch(appearancePreferencesProvider).state,
    ref.watch(observePremiumUseCaseProvider)(),
    (personalized, appearance, hasFullVersion) => SettingsContentState(
      personalizedAds: personalized,
      showAds: !hasFullVersion,
      appearance: appearance,
    ),
  );
});

/// Liga ou desliga a chave "Anúncios do meu interesse".
Future<void> setPersonalizedAds(WidgetRef ref, {required bool personalized}) =>
    ref.read(setPersonalizedAdsUseCaseProvider)(personalized: personalized);

/// Troca o tamanho da letra do app.
Future<void> setFontSize(WidgetRef ref, FontSizeChoice choice) => ref
    .read(appearancePreferencesProvider)
    .update((state) => state.copyWith(fontSize: choice));

/// Troca a cor de destaque do app.
Future<void> setAccent(WidgetRef ref, AccentChoice choice) => ref
    .read(appearancePreferencesProvider)
    .update((state) => state.copyWith(accent: choice));
