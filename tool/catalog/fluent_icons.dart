/// Commit fixo do [Fluent Emoji](https://github.com/microsoft/fluentui-emoji) de onde vêm os SVG.
/// Para atualizar: trocar aqui e rodar `dart tool/download_fluent_icons.dart`.
const fluentCommit = '1ffb34c752ecf5d402f04cfb4b392c77f57c54bc';

final _colorSvg = RegExp(r'^assets/([^/]+)/Color/[^/]+\.svg$');

/// Ícone com tom de pele: a variação Color fica dentro de cada tom; usamos o padrão.
final _defaultToneColorSvg = RegExp(
  r'^assets/([^/]+)/Default/Color/[^/]+\.svg$',
);

/// Pasta do ícone → caminho do SVG da variação Color, a partir dos caminhos da árvore do repositório.
/// Ícone com tom de pele usa o tom `Default`.
Map<String, String> selectColorSvgPaths(List<String> treePaths) {
  final result = <String, String>{};
  for (final path in treePaths) {
    final match = _colorSvg.firstMatch(path);
    if (match != null) result.putIfAbsent(match.group(1)!, () => path);
  }
  for (final path in treePaths) {
    final match = _defaultToneColorSvg.firstMatch(path);
    if (match != null) result.putIfAbsent(match.group(1)!, () => path);
  }
  return Map.fromEntries(
    result.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
}

/// Conteúdo de `catalog/fluent-icons.txt`: as pastas com SVG Color no [commit].
String fluentIconsFileContent(String commit, Iterable<String> folders) {
  final out = StringBuffer()
    ..writeln(
      '# Pastas de microsoft/fluentui-emoji/assets com SVG da variação Color.',
    )
    ..writeln('# Commit: $commit')
    ..writeln(
      '# Gerado por dart tool/download_fluent_icons.dart; não editar à mão.',
    );
  (folders.toList()..sort()).forEach(out.writeln);
  return out.toString();
}

/// Codifica cada parte do caminho para URL (`Red apple` → `Red%20apple`).
String encodePath(String path) =>
    path.split('/').map((part) => Uri.encodeComponent(part)).join('/');
