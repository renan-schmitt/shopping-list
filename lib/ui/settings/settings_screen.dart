import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/components/back_to_list_button.dart';
import 'package:lista_de_compras/ui/components/comic_card.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/settings/settings_view_model.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// "Ajustes" (#89; a tela completa vem na #70): abre por cima da lista, como o "O que já comprei". Topo
/// verde com "Voltar"; embaixo, o título e a chave "Anúncios do meu interesse".
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState =
        ref.watch(settingsUiStateProvider).value ?? const SettingsLoading();
    return BackHandler(
      onBack: onClose,
      child: SettingsContent(
        uiState: uiState,
        onClose: onClose,
        onPersonalizedAdsChange: (value) =>
            setPersonalizedAds(ref, personalized: value),
      ),
    );
  }
}

class SettingsContent extends StatelessWidget {
  const SettingsContent({
    required this.uiState,
    this.onPersonalizedAdsChange,
    this.onClose,
    super.key,
  });

  final SettingsUiState uiState;
  final ValueChanged<bool>? onPersonalizedAdsChange;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    final state = uiState;
    return ColoredBox(
      color: comic.colors.surface,
      child: Column(
        children: [
          GreenTopBar(child: BackToListButton(onPressed: onClose ?? () {})),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  UppercaseText(
                    text: strings.settingsTitle,
                    style: comic.text.headlineSmall,
                    color: comic.colors.onSurface,
                  ),
                  if (state is SettingsContentState)
                    _PersonalizedAdsSwitch(
                      checked: state.personalizedAds,
                      onChanged: onPersonalizedAdsChange ?? (_) {},
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A linha toda liga e desliga, com área de toque grande. Além da cor, a bolinha muda de lado e mostra
/// um ✓ quando ligada: o estado nunca fica só na cor.
class _PersonalizedAdsSwitch extends StatelessWidget {
  const _PersonalizedAdsSwitch({
    required this.checked,
    required this.onChanged,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final strings = AppStrings.of(context);
    return ComicCard(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!checked),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: comic.tokens.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              spacing: 16,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(
                        strings.settingsPersonalizedAds,
                        style: comic.text.titleMedium.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        strings.settingsPersonalizedAdsOff,
                        style: comic.text.bodyMedium.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        strings.settingsPersonalizedAdsPrivacy,
                        style: comic.text.bodyMedium.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                // A linha já é a chave: o Switch só desenha.
                IgnorePointer(
                  child: Switch(
                    value: checked,
                    onChanged: (_) {},
                    thumbIcon: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? Icon(Icons.check, color: colors.primary)
                          : null,
                    ),
                    trackColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? colors.primary
                          : colors.surface,
                    ),
                    thumbColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? colors.onPrimary
                          : colors.outline,
                    ),
                    trackOutlineColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? Colors.transparent
                          : colors.outline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
