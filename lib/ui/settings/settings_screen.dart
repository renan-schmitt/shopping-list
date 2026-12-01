import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/src/di/providers.dart';
import 'package:lista_de_compras/src/privacy/privacy_policy.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/components/back_to_list_button.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/comic_card.dart';
import 'package:lista_de_compras/ui/components/section_title.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/settings/settings_view_model.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

/// "Ajustes" (#89, #70): abre por cima da lista, como o "O que já comprei". Topo verde com "Voltar";
/// embaixo, o título e, cada um com seu título de seção, o **tamanho da letra**, a **cor do app** e,
/// na versão grátis, os **anúncios do meu interesse**. Tudo vale na hora, sem botão de salvar.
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
        onFontSizeChange: (choice) => setFontSize(ref, choice),
        onAccentChange: (choice) => setAccent(ref, choice),
        onPrivacyPolicy: () =>
            ref.read(externalLinksProvider).open(privacyPolicyUrl),
      ),
    );
  }
}

class SettingsContent extends StatelessWidget {
  const SettingsContent({
    required this.uiState,
    this.onPersonalizedAdsChange,
    this.onFontSizeChange,
    this.onAccentChange,
    this.onPrivacyPolicy,
    this.onClose,
    super.key,
  });

  final SettingsUiState uiState;
  final ValueChanged<bool>? onPersonalizedAdsChange;
  final ValueChanged<FontSizeChoice>? onFontSizeChange;
  final ValueChanged<AccentChoice>? onAccentChange;
  final VoidCallback? onPrivacyPolicy;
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
                  if (state is SettingsContentState) ...[
                    _FontSizeSection(
                      selected: state.appearance.fontSize,
                      onChanged: onFontSizeChange ?? (_) {},
                    ),
                    _AccentSection(
                      selected: state.appearance.accent,
                      onChanged: onAccentChange ?? (_) {},
                    ),
                    if (state.showAds)
                      _PersonalizedAdsSwitch(
                        checked: state.personalizedAds,
                        onChanged: onPersonalizedAdsChange ?? (_) {},
                      ),
                    SecondaryButton(
                      text: strings.settingsPrivacyPolicy,
                      onPressed: onPrivacyPolicy ?? () {},
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de seção e, embaixo, as opções empilhadas, em largura total.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: SectionTitle(text: title),
      ),
      ...children,
    ],
  );
}

/// **Tamanho da letra**: Pequeno, Normal, Grande e Muito grande, cada uma já na letra do próprio tamanho.
class _FontSizeSection extends StatelessWidget {
  const _FontSizeSection({required this.selected, required this.onChanged});

  final FontSizeChoice selected;
  final ValueChanged<FontSizeChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return _Section(
      title: strings.settingsFontSizeTitle,
      children: [
        for (final choice in FontSizeChoice.values)
          ChoiceButton(
            text: switch (choice) {
              FontSizeChoice.small => strings.settingsFontSizeSmall,
              FontSizeChoice.normal => strings.settingsFontSizeNormal,
              FontSizeChoice.large => strings.settingsFontSizeLarge,
              FontSizeChoice.extraLarge => strings.settingsFontSizeExtraLarge,
            },
            selected: choice == selected,
            onPressed: () => onChanged(choice),
          ),
      ],
    );
  }
}

/// **Cor do app**: Verde, Laranja e Azul, cada uma com a bolinha da cor ao lado do nome.
class _AccentSection extends StatelessWidget {
  const _AccentSection({required this.selected, required this.onChanged});

  final AccentChoice selected;
  final ValueChanged<AccentChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    final dark = comic.colors.brightness == Brightness.dark;
    return _Section(
      title: strings.settingsColorTitle,
      children: [
        for (final choice in AccentChoice.values)
          ChoiceButton(
            text: switch (choice) {
              AccentChoice.green => strings.settingsColorGreen,
              AccentChoice.orange => strings.settingsColorOrange,
              AccentChoice.blue => strings.settingsColorBlue,
            },
            selected: choice == selected,
            onPressed: () => onChanged(choice),
            leading: _Swatch(
              color: ComicPalette.forAccent(choice, dark: dark).primary,
              outline: comic.colors.outline,
              selected: choice == selected,
              selectedOutline: comic.colors.onPrimary,
            ),
          ),
      ],
    );
  }
}

/// A bolinha da cor, com contorno para aparecer sobre qualquer fundo.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.outline,
    required this.selected,
    required this.selectedOutline,
  });

  final Color color;
  final Color outline;
  final bool selected;
  final Color selectedOutline;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: selected ? selectedOutline : outline, width: 3),
    ),
  );
}

/// **Anúncios do meu interesse**: o texto em trechos curtos, um por assunto, e a escolha **Ligado** ou
/// **Desligado**, com o nome escrito e o ✓ na escolhida: o estado nunca fica só na cor. As duas opções ficam uma embaixo da outra.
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
    final strings = AppStrings.of(context);
    Widget option(bool value) => ChoiceButton(
      text: value ? strings.settingsOn : strings.settingsOff,
      selected: checked == value,
      onPressed: () => onChanged(value),
    );
    Widget body(String text) => Text(
      text,
      style: comic.text.bodyMedium.copyWith(color: comic.colors.onSurface),
    );
    return ComicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              strings.settingsPersonalizedAds,
              style: comic.text.titleMedium.copyWith(
                color: comic.colors.onSurface,
              ),
            ),
            body(strings.settingsPersonalizedAdsOn),
            body(strings.settingsPersonalizedAdsOff),
            body(strings.settingsPersonalizedAdsPrivacy),
            // Uma embaixo da outra: "Desligado" não parte a palavra em letra grande.
            option(true),
            option(false),
          ],
        ),
      ),
    );
  }
}
