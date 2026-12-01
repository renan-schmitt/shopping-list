import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_de_compras/l10n/app_strings.dart';
import 'package:lista_de_compras/src/premium/feature.dart';
import 'package:lista_de_compras/src/premium/full_version_trial.dart';
import 'package:lista_de_compras/ui/components/app_icon.dart';
import 'package:lista_de_compras/ui/components/back_handler.dart';
import 'package:lista_de_compras/ui/components/back_to_list_button.dart';
import 'package:lista_de_compras/ui/components/buttons.dart';
import 'package:lista_de_compras/ui/components/section_title.dart';
import 'package:lista_de_compras/ui/components/uppercase_text.dart';
import 'package:lista_de_compras/ui/full_version/full_version_view_model.dart';
import 'package:lista_de_compras/ui/theme/comic_theme.dart';

const _checkSize = 28.0;

/// "Versão completa" (#88, plano §5): abre por cima da lista, como "O que já comprei". Topo verde com
/// "Voltar"; embaixo, o título, "Pague uma vez e use para sempre." com o preço da loja, o que vem e que
/// o essencial continua de graça. Os botões ficam no fim, sem pressa: **Comprar a versão completa** e
/// **Já comprei**. Com a versão completa, a tela agradece no lugar dos botões.
class FullVersionScreen extends ConsumerWidget {
  const FullVersionScreen({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(fullVersionViewModelProvider);
    final viewModel = ref.read(fullVersionViewModelProvider.notifier);
    return BackHandler(
      onBack: onClose,
      child: FullVersionContent(
        uiState: uiState,
        onClose: onClose,
        onBuy: viewModel.onBuy,
        onRestore: viewModel.onRestore,
        onStartTrial: viewModel.onStartTrial,
      ),
    );
  }
}

class FullVersionContent extends StatelessWidget {
  const FullVersionContent({
    required this.uiState,
    this.onClose,
    this.onBuy,
    this.onRestore,
    this.onStartTrial,
    super.key,
  });

  final FullVersionUiState uiState;
  final VoidCallback? onClose;
  final VoidCallback? onBuy;
  final VoidCallback? onRestore;
  final VoidCallback? onStartTrial;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final colors = comic.colors;
    final strings = AppStrings.of(context);
    final price = uiState.price;
    return ColoredBox(
      color: colors.surface,
      child: Column(
        children: [
          GreenTopBar(child: BackToListButton(onPressed: onClose ?? () {})),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  UppercaseText(
                    text: strings.fullVersionTitle,
                    style: comic.text.headlineSmall,
                    color: colors.onSurface,
                  ),
                  if (uiState.isComplete)
                    _BodyText(strings.fullVersionThanks)
                  else ...[
                    _BodyText(strings.fullVersionIntro),
                    if (price != null)
                      _BodyText(strings.fullVersionPrice(price)),
                    _BodyText(_trialText(strings, uiState)),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SectionTitle(text: strings.fullVersionIncludes),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final feature in Feature.values)
                        if (_label(strings, feature) case final label?)
                          _FeatureRow(label),
                      _FeatureRow(strings.fullVersionFeatureMore),
                    ],
                  ),
                  if (!uiState.isComplete) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _BodyText(strings.fullVersionFreeNote),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _Purchase(
                        uiState: uiState,
                        onBuy: onBuy ?? () {},
                        onRestore: onRestore ?? () {},
                        onStartTrial: onStartTrial ?? () {},
                      ),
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

/// O recado da última tentativa, **Comprar** e **Já comprei**.
class _Purchase extends StatelessWidget {
  const _Purchase({
    required this.uiState,
    required this.onBuy,
    required this.onRestore,
    required this.onStartTrial,
  });

  final FullVersionUiState uiState;
  final VoidCallback onBuy;
  final VoidCallback onRestore;
  final VoidCallback onStartTrial;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    final strings = AppStrings.of(context);
    final message = uiState.message;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (message != null)
          Text(
            _messageText(strings, message),
            style: comic.text.bodyMedium.copyWith(
              color: comic.colors.onSurface,
            ),
          ),
        PrimaryButton(
          text: strings.fullVersionBuy,
          onPressed: onBuy,
          enabled: !uiState.busy,
        ),
        if (uiState.trial.phase == TrialPhase.available)
          SecondaryButton(
            text: strings.fullVersionTrialStart,
            onPressed: onStartTrial,
            icon: const StrokeIcon('ic_star'),
            enabled: !uiState.busy,
          ),
        SecondaryButton(
          text: strings.fullVersionRestore,
          onPressed: onRestore,
          enabled: !uiState.busy,
        ),
      ],
    );
  }
}

/// Uma coisa que vem na versão completa: o ✓ ao lado do texto, que quebra a linha se for longo.
class _FeatureRow extends StatelessWidget {
  const _FeatureRow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      AppIcon(
        'ic_check',
        color: context.comic.colors.primary,
        size: _checkSize,
      ),
      Expanded(child: _BodyText(text)),
    ],
  );
}

class _BodyText extends StatelessWidget {
  const _BodyText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final comic = context.comic;
    return Text(
      text,
      style: comic.text.bodyMedium.copyWith(color: comic.colors.onSurface),
    );
  }
}

/// Nome de cada [Feature] na tela; `null` fica de fora por enquanto. O `switch` sem `default` obriga a
/// decidir o texto de toda funcionalidade nova.
String? _label(AppStrings strings, Feature feature) => switch (feature) {
  Feature.noAds => strings.fullVersionFeatureNoAds,
  Feature.fullHistory => strings.fullVersionFeatureFullHistory,
  // Feature.reminders => strings.fullVersionFeatureReminders,
  // Feature.usualItems => strings.fullVersionFeatureUsualItems,
  // Feature.homeScreenShortcut => strings.fullVersionFeatureShortcut,
  Feature.sectionOrder => strings.fullVersionFeatureSectionOrder,
  // Feature.decorativeThemes => strings.fullVersionFeatureThemes,
  // Feature.spending => strings.fullVersionFeatureSpending,
  // Fase 4: só entra na tela quando o aviso existir.
  // Feature.nearStoreAlert => null,
};

/// O recado do teste: oferece, mostra quantos dias faltam ou diz que acabou.
String _trialText(AppStrings strings, FullVersionUiState state) =>
    switch (state.trial.phase) {
      TrialPhase.available => strings.fullVersionTrialIntro(state.trialDays),
      TrialPhase.active => strings.fullVersionTrialActive(state.trial.daysLeft),
      TrialPhase.ended => strings.fullVersionTrialEnded,
    };

String _messageText(AppStrings strings, FullVersionMessage message) =>
    switch (message) {
      FullVersionMessage.pending => strings.fullVersionPending,
      FullVersionMessage.unavailable => strings.fullVersionUnavailable,
      FullVersionMessage.failed => strings.fullVersionFailed,
      FullVersionMessage.nothingToRestore =>
        strings.fullVersionNothingToRestore,
    };
