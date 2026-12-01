// Gera a página da política de privacidade para o Firebase Hosting.
//
// Fonte: docs/politica-de-privacidade.md. Saída: hosting/privacidade/index.html.
// Publicar (à mão, a partir da raiz): firebase deploy --only hosting
//
// Converte só o Markdown que a política usa: títulos, parágrafos, listas, negrito, itálico e links.
// Uso: dart tool/generate_privacy_page.dart
import 'dart:io';

const _source = 'docs/politica-de-privacidade.md';
const _target = 'hosting/privacidade/index.html';

String _inline(String text) {
  var out = text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
  out = out.replaceAllMapped(
    RegExp(r'\*\*([^*]+)\*\*'),
    (m) => '<strong>${m[1]}</strong>',
  );
  out = out.replaceAllMapped(RegExp(r'\*([^*]+)\*'), (m) => '<em>${m[1]}</em>');
  return out.replaceAllMapped(
    RegExp(r'\[([^\]]+)\]\(([^)]+)\)'),
    (m) => '<a href="${m[2]}">${m[1]}</a>',
  );
}

void main() {
  final body = StringBuffer();
  final paragraph = <String>[];
  final items = <String>[];
  var title = '';

  void flush() {
    if (paragraph.isNotEmpty) {
      body.writeln('<p>${_inline(paragraph.join(' '))}</p>');
      paragraph.clear();
    }
    if (items.isNotEmpty) {
      body.writeln('<ul>');
      for (final item in items) {
        body.writeln('<li>${_inline(item)}</li>');
      }
      body.writeln('</ul>');
      items.clear();
    }
  }

  for (final line in File(_source).readAsLinesSync()) {
    final s = line.trim();
    if (s.isEmpty) {
      flush();
    } else if (s.startsWith('# ')) {
      flush();
      title = s.substring(2);
      body.writeln('<h1>${_inline(title)}</h1>');
    } else if (s.startsWith('## ')) {
      flush();
      body.writeln('<h2>${_inline(s.substring(3))}</h2>');
    } else if (s.startsWith('- ')) {
      if (paragraph.isNotEmpty) flush();
      items.add(s.substring(2));
    } else {
      paragraph.add(s);
    }
  }
  flush();

  final page =
      '''<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_inline(title)}</title>
<style>
  :root { --bg: #fbf6e9; --text: #141414; --link: #2e6b3a; }
  @media (prefers-color-scheme: dark) {
    :root { --bg: #141414; --text: #f2eee2; --link: #8fd19e; }
  }
  body { background: var(--bg); color: var(--text); margin: 0;
         font: 20px/1.6 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; }
  main { max-width: 760px; margin: 0 auto; padding: 24px 16px 64px; }
  h1 { font-size: 1.6em; line-height: 1.25; }
  h2 { font-size: 1.25em; margin-top: 1.6em; }
  a { color: var(--link); }
</style>
</head>
<body>
<main>
$body</main>
</body>
</html>
''';
  File(_target)
    ..createSync(recursive: true)
    ..writeAsStringSync(page);
  stdout.writeln('$_source -> $_target');
}
