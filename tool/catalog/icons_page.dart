import 'fluent_icons.dart';
import 'icon_queue.dart';
import 'validator.dart';

/// Caminho de `docs/prototipos/` até `catalog/`, de onde a página carrega os SVG.
const _catalogFromPage = '../../catalog';
const _listSizes = [24, 32, 40, 56];
const _sizeSamples = 6;

/// Quantos produtos têm ícone fiel, aproximado ou nenhum.
class IconCoverage {
  const IconCoverage(this.total, this.exact, this.approx, this.none);

  factory IconCoverage.of(List<Product> products) => IconCoverage(
    products.length,
    products.where((product) => product.iconFit == 'exact').length,
    products.where((product) => product.iconFit == 'approx').length,
    products.where((product) => product.icon == null).length,
  );

  final int total;
  final int exact;
  final int approx;
  final int none;

  int percent(int count) => total == 0 ? 0 : (count * 100 / total).round();
}

/// Gera `docs/prototipos/icones.html`: a cobertura de ícones do catálogo, a fila do complemento próprio
/// e todos os produtos por seção. Usa os SVG de `catalog/`, então funciona sem internet. A mesma entrada
/// gera sempre a mesma página.
String generateIconsPage(Catalog catalog, List<QueuedIcon> queue) {
  final sections = {
    for (final section in catalog.sections) section.id: section,
  };
  final productsById = {
    for (final product in catalog.products) product.id: product,
  };
  final queuedBy = {
    for (final icon in queue)
      for (final productId in icon.productIds) productId: icon,
  };
  final coverage = IconCoverage.of(catalog.products);
  final out = StringBuffer(_pageHead)
    ..writeln('<h1>Ícones do catálogo</h1>')
    ..writeln(
      '<p>Cobertura de ícones dos produtos ativos do catálogo: ícones do '
      '<a href="https://github.com/microsoft/fluentui-emoji">Microsoft Fluent Emoji</a> (licença MIT), '
      'variação <b>Color</b>, e o complemento próprio no mesmo estilo. Produto sem ícone usa o da seção. '
      'O ícone <b>sempre acompanha o nome</b>, nunca o substitui.</p>',
    )
    ..writeln(
      '<p class="nota">Página gerada por <code>dart tool/generate_icons_page.dart</code> a partir de '
      '<code>catalog/</code>; não editar à mão.</p>',
    );
  _summary(out, coverage, queue);
  _sectionTable(out, catalog);
  _sizes(out, catalog, sections);
  _queueSection(out, queue, productsById, sections);
  for (final section in catalog.sections) {
    final products = catalog.products
        .where((product) => product.sectionId == section.id)
        .toList();
    if (products.isNotEmpty) _sectionGrid(out, section, products, queuedBy);
  }
  out.writeln('</main>\n</body>\n</html>');
  return out.toString();
}

void _summary(StringBuffer out, IconCoverage c, List<QueuedIcon> queue) {
  out.writeln('<div class="resumo">');
  _number(out, '${c.total}', 'produtos ativos');
  _number(out, '${c.exact}', 'ícone fiel (${c.percent(c.exact)}%)');
  _number(out, '${c.approx}', 'ícone aproximado (${c.percent(c.approx)}%)');
  _number(out, '${c.none}', 'sem ícone (${c.percent(c.none)}%)');
  _number(out, '${queue.length}', 'desenhos na fila');
  out
    ..writeln('</div>')
    ..writeln('<div class="legenda">')
    ..writeln(
      '  <span class="selo bom">fiel</span> parece o produto na prateleira',
    )
    ..writeln(
      '  <span class="selo aprox">aproximado</span> serve, mas não é como o produto aparece',
    )
    ..writeln('  <span class="selo sem">sem ícone</span> usa o ícone da seção')
    ..writeln('</div>');
}

void _number(StringBuffer out, String value, String label) =>
    out.writeln('  <div class="num"><b>$value</b>${_html(label)}</div>');

void _sectionTable(StringBuffer out, Catalog catalog) {
  out
    ..writeln('<h2>Por seção</h2>')
    ..writeln('<table>')
    ..writeln(
      '<tr><th>Seção</th><th>Produtos</th><th>Fiel</th><th>Aproximado</th><th>Sem ícone</th></tr>',
    );
  for (final section in catalog.sections) {
    final c = IconCoverage.of(
      catalog.products
          .where((product) => product.sectionId == section.id)
          .toList(),
    );
    if (c.total > 0) {
      out.writeln(
        '<tr><td>${_html(section.name)}</td><td>${c.total}</td><td>${c.exact}</td>'
        '<td>${c.approx}</td><td>${c.none}</td></tr>',
      );
    }
  }
  final c = IconCoverage.of(catalog.products);
  out
    ..writeln(
      '<tr class="total"><td>Total</td><td>${c.total}</td><td>${c.exact}</td><td>${c.approx}</td><td>${c.none}</td></tr>',
    )
    ..writeln('</table>');
}

void _sizes(StringBuffer out, Catalog catalog, Map<String, Section> sections) {
  final seen = <String>{};
  final samples = catalog.products
      .where(
        (product) => product.iconFit == 'exact' && seen.add(product.sectionId),
      )
      .take(_sizeSamples)
      .toList();
  out
    ..writeln('<h2>No tamanho da lista</h2>')
    ..writeln(
      '<p>Na lista o ícone fica em torno de 32–40dp, no fundo claro e no escuro.</p>',
    );
  for (final theme in ['claro', 'escuro']) {
    for (final size in _listSizes) {
      out.write('<div class="faixa $theme"><span>${size}px</span>');
      for (final product in samples) {
        out.write(
          '<img src="${_iconSrc(product, sections)}" width="$size" height="$size" alt="">',
        );
      }
      out.writeln('</div>');
    }
  }
}

void _queueSection(
  StringBuffer out,
  List<QueuedIcon> queue,
  Map<String, Product> productsById,
  Map<String, Section> sections,
) {
  out
    ..writeln('<h2>Fila do complemento próprio</h2>')
    ..writeln(
      '<p>Os desenhos que faltam, de <code>catalog/own-icons-queue.csv</code>. Cada desenho cobre um ou mais '
      'produtos sem ícone. Prioridade 1: compra de toda semana ou todo mês; 2: compra comum; '
      '3: ocasional ou regional. A imagem é o ícone da seção, usado até o desenho ficar pronto.</p>',
    );
  final byPriority = <int, List<QueuedIcon>>{};
  for (final icon in queue) {
    byPriority.putIfAbsent(icon.priority, () => []).add(icon);
  }
  for (final priority in byPriority.keys.toList()..sort()) {
    final icons = byPriority[priority]!;
    final productCount = icons.fold(
      0,
      (sum, icon) => sum + icon.productIds.length,
    );
    out
      ..writeln(
        '<h3>Prioridade $priority: ${icons.length} desenhos, $productCount produtos</h3>',
      )
      ..writeln('<div class="grade">');
    for (final icon in icons) {
      final products = icon.productIds.map((id) => productsById[id]!).toList();
      final names = products.map((product) => product.name).join(', ');
      out
        ..write(
          '<div class="card lacuna"><img src="${_iconSrc(products.first, sections)}" alt="" loading="lazy">',
        )
        ..write('<span class="pt">${_html(icon.name)}</span>')
        ..write('<span class="en">${_html(names)}</span>');
      if (icon.notes.isNotEmpty) {
        out.write('<span class="obs">${_html(icon.notes)}</span>');
      }
      out.writeln(
        '<span class="selo proprio">prioridade $priority</span></div>',
      );
    }
    out.writeln('</div>');
  }
}

void _sectionGrid(
  StringBuffer out,
  Section section,
  List<Product> products,
  Map<String, QueuedIcon> queuedBy,
) {
  out
    ..writeln(
      '<h2><img src="${_fluentSrc(section.fluentIcon)}" alt="">${_html(section.name)}</h2>',
    )
    ..writeln('<div class="grade">');
  for (final product in products) {
    final (seal, label) = switch (product.iconFit) {
      'exact' => ('bom', 'fiel'),
      'approx' => ('aprox', 'aproximado'),
      _ => ('sem', 'sem ícone'),
    };
    final icon = product.icon;
    final source = icon == null
        ? 'ícone da seção'
        : icon.startsWith(ownPrefix)
        ? 'ícone próprio'
        : icon.substring(fluentPrefix.length);
    final src = icon == null
        ? _fluentSrc(section.fluentIcon)
        : _iconSrc(product, const {});
    final lacuna = icon == null ? ' lacuna' : '';
    out
      ..write('<div class="card$lacuna"><img src="$src" alt="" loading="lazy">')
      ..write(
        '<span class="pt">${_html(product.name)}</span><span class="en">${_html(source)}</span>',
      )
      ..write('<span class="selo $seal">$label</span>');
    final queued = queuedBy[product.id];
    if (queued != null) {
      out.write(
        '<span class="selo proprio">fila: prioridade ${queued.priority}</span>',
      );
    }
    out.writeln('</div>');
  }
  out.writeln('</div>');
}

/// SVG do ícone do produto ou, sem ícone, o da seção.
String _iconSrc(Product product, Map<String, Section> sections) {
  final icon = product.icon;
  if (icon == null) return _fluentSrc(sections[product.sectionId]!.fluentIcon);
  if (icon.startsWith(ownPrefix)) {
    return '$_catalogFromPage/own-icons/${encodePath(icon.substring(ownPrefix.length))}.svg';
  }
  return _fluentSrc(icon.substring(fluentPrefix.length));
}

String _fluentSrc(String folder) =>
    '$_catalogFromPage/fluent-svg/${encodePath(folder)}.svg';

String _html(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

const _pageHead = '''<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Mente Alerta — ícones do catálogo</title>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Atkinson+Hyperlegible:wght@400;700&family=Bangers&display=swap">
<style>
  :root { --papel:#FBF3DC; --tinta:#141414; --verde:#2E6B3A; --cinza:#5E5A52; --borda:#E2D5B3; }
  * { box-sizing:border-box; }
  body { margin:0; padding:32px 16px 64px; background:var(--papel); color:var(--tinta); font-family:'Atkinson Hyperlegible',system-ui,sans-serif; }
  main { max-width:1200px; margin:0 auto; }
  h1, h2, h3 { font-family:Bangers,Impact,sans-serif; font-weight:400; letter-spacing:.04em; }
  h1 { font-size:44px; margin:0 0 8px; }
  h2 { font-size:30px; margin:40px 0 12px; display:flex; align-items:center; gap:12px; }
  h2 img { width:40px; height:40px; }
  h3 { font-size:24px; margin:28px 0 10px; }
  p { font-size:18px; line-height:1.5; max-width:820px; }
  p.nota { font-size:15px; color:var(--cinza); }
  a { color:var(--verde); font-weight:700; }
  table { border-collapse:collapse; background:#fff; border:3px solid var(--tinta); font-size:17px; }
  th, td { padding:6px 14px; border-bottom:1px solid var(--borda); text-align:right; }
  th:first-child, td:first-child { text-align:left; }
  tr.total td { font-weight:700; border-top:2px solid var(--tinta); }
  .resumo { display:flex; flex-wrap:wrap; gap:16px; margin:20px 0; }
  .num { background:#fff; border:3px solid var(--tinta); box-shadow:4px 4px 0 var(--tinta); border-radius:14px; padding:12px 18px; min-width:180px; }
  .num b { display:block; font-family:Bangers,Impact,sans-serif; font-weight:400; font-size:40px; letter-spacing:.04em; }
  .grade { display:grid; grid-template-columns:repeat(auto-fill,minmax(150px,1fr)); gap:14px; }
  .card { background:#fff; border:3px solid var(--tinta); border-radius:14px; box-shadow:3px 3px 0 var(--tinta); padding:14px 10px 10px; text-align:center; display:flex; flex-direction:column; align-items:center; gap:6px; }
  .card img { width:72px; height:72px; }
  .card .pt { font-weight:700; font-size:18px; line-height:1.2; }
  .card .en { font-size:13px; color:var(--cinza); }
  .card .obs { font-size:13px; font-style:italic; color:var(--cinza); }
  .card.lacuna { background:transparent; border-style:dashed; box-shadow:none; }
  .card.lacuna img { opacity:.35; filter:grayscale(1); }
  .selo { font-size:12px; font-weight:700; padding:2px 8px; border-radius:999px; border:2px solid currentColor; }
  .selo.bom { color:var(--verde); }
  .selo.aprox { color:#8A5A00; }
  .selo.sem { color:#A8321F; }
  .selo.proprio { color:#1F5FA8; }
  .legenda { display:flex; flex-wrap:wrap; gap:18px; font-size:16px; align-items:center; }
  .faixa { display:flex; flex-wrap:wrap; gap:10px; align-items:center; padding:14px; border-radius:14px; border:3px solid var(--tinta); margin:8px 0; }
  .faixa.claro { background:#fff; }
  .faixa.escuro { background:#1C1B19; color:#F2EEE6; }
  .faixa span { font-size:14px; font-weight:700; min-width:64px; }
</style>
</head>
<body>
<main>

''';
