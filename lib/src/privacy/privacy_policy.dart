/// Onde a política de privacidade está publicada (#75, Firebase Hosting, projeto `lista-de-compras-mente-alerta`; ver docs/politica-de-privacidade.md).
/// É o mesmo link da Play Store e das mensagens de consentimento do AdMob.
const privacyPolicyUrl =
    'https://lista-de-compras-mente-alerta.web.app/privacidade/';

/// Abre endereços fora do app (o navegador do celular).
abstract interface class ExternalLinks {
  /// `false` quando nenhum aplicativo conseguiu abrir o [url].
  Future<bool> open(String url);
}
