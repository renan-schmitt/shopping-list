import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/src/di/providers.dart';

/// Estado da tela de ajustes.
sealed class SettingsUiState {
  const SettingsUiState();
}

/// As preferências ainda não responderam: a chave não aparece, para não piscar no lugar errado.
class SettingsLoading extends SettingsUiState {
  const SettingsLoading();
}

/// [personalizedAds]: chave "Anúncios do meu interesse".
class SettingsContentState extends SettingsUiState {
  const SettingsContentState({required this.personalizedAds});

  final bool personalizedAds;
}

/// Ajustes (#89; a tela completa vem na #70): por enquanto só a chave "Anúncios do meu interesse"
/// (plano §3.7), ligada por padrão. Desligada, o app pede só anúncios não personalizados.
final settingsUiStateProvider = StreamProvider.autoDispose<SettingsUiState>(
  (ref) => ref
      .watch(observePersonalizedAdsUseCaseProvider)()
      .map<SettingsUiState>(
        (personalized) => SettingsContentState(personalizedAds: personalized),
      ),
);

/// Liga ou desliga a chave "Anúncios do meu interesse".
Future<void> setPersonalizedAds(WidgetRef ref, {required bool personalized}) =>
    ref.read(setPersonalizedAdsUseCaseProvider)(personalized: personalized);
