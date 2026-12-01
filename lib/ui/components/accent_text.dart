import 'package:flutter/material.dart';

/// Texto com um trecho em destaque: o que vem entre `<b>` e `</b>` ganha a cor [accent]. Tudo já é
/// Lexend negrito, então o destaque é só a cor (ex.: "Toque em **Adicionar** para começar…").
class AccentText extends StatelessWidget {
  const AccentText({
    required this.html,
    required this.style,
    required this.accent,
    this.textAlign,
    super.key,
  });

  final String html;
  final TextStyle style;
  final Color accent;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final pattern = RegExp('<b>(.*?)</b>');
    var last = 0;
    for (final match in pattern.allMatches(html)) {
      if (match.start > last) {
        spans.add(TextSpan(text: html.substring(last, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: TextStyle(color: accent),
        ),
      );
      last = match.end;
    }
    if (last < html.length) spans.add(TextSpan(text: html.substring(last)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      textAlign: textAlign,
    );
  }
}
