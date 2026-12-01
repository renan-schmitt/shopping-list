import 'package:lista_de_compras/src/privacy/privacy_policy.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre o endereço no navegador do celular.
class UrlExternalLinks implements ExternalLinks {
  const UrlExternalLinks();

  @override
  Future<bool> open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
