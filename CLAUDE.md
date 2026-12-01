# Lista de Compras: Mente Alerta

Lista de compras para pessoas **60+**, da família de apps **Mente Alerta**. Flutter, Android e iPhone (migrado do Kotlin em 2026-12-01), sem login, sem cadastro e **sem servidor no MVP**. O app abre direto numa folha de lista. Fases de 0 a 5: [plano §6](docs/plano-implementacao.md#6-fases-sugeridas).

## Documentos

- [docs/plano-implementacao.md](docs/plano-implementacao.md) — **fonte de verdade**: escopo, decisões, tecnologia, grátis × premium
- [docs/guia-de-linguagem.md](docs/guia-de-linguagem.md) — como escrever todo texto do app
- [docs/ideias.md](docs/ideias.md) — ideias originais
- [docs/prototipos/](docs/prototipos/) — protótipos HTML (cores, fontes, ícones)
- [docs/configurar-compras.md](docs/configurar-compras.md) — compra da versão completa: Play Console e testes em sandbox (debug usa loja falsa)
- [docs/configurar-anuncios.md](docs/configurar-anuncios.md) — anúncios da versão grátis: AdMob, IDs, política e testes (no debug, um minuto vale um dia)
- [docs/publicar-teste-interno.md](docs/publicar-teste-interno.md) — build de release assinado, versão e teste interno no Play Console
- Identidade visual (cores, fontes, tamanhos, linha do produto): [plano §4.8](docs/plano-implementacao.md#48-identidade-visual)

Leia o plano e o guia antes de implementar qualquer tela ou texto.

## Regras que não se negociam

- **Todo texto exibido segue o guia de linguagem** ("Tirar da lista", "Terminei", "Desfazer"; nada de "OK", "excluir", "apagar").
- **Acessibilidade nunca é premium.** Áreas de toque grandes, escala de fonte até 200%, estado nunca só por cor. **Sem suporte a leitor de tela (TalkBack/VoiceOver)** desde a migração para Flutter (2026-12-01, [plano §4.1](docs/plano-implementacao.md#41-decisão)).
- **O conteúdo da lista e o histórico nunca saem do celular** — nem em logs, crashes ou analytics (só a lista fechada de eventos do [plano §4.5](docs/plano-implementacao.md#45-privacidade-métricas-e-coleta-de-dados)).
- **Ícone sempre acompanha o nome**, ao lado do texto — nunca por cima, nunca no lugar dele.
- **Caixa alta só em textos curtos** e aplicada pelo estilo (`UppercaseText`): o texto fica em caixa normal no código.
- **Nomes longos quebram a linha**, sem cortar com reticências.
- Nada de texto longo na interface.
- **O layout e a usabilidade são os do app em Kotlin**, que ficou na branch `backup/kmp-compose` (com os screenshots de referência em `androidApp/src/test/screenshots/`). Mudança de visual ou de comportamento é decisão do usuário, não da migração.

## Stack e arquitetura

Resumo do [plano §4](docs/plano-implementacao.md#4-tecnologia-decidido).

- **Flutter (Dart)**, um só código para Android e iPhone; tema próprio no estilo quadrinhos (`lib/ui/theme`, `lib/ui/components`)
- applicationId e bundle id: `br.com.mentealerta.listadecompras`; Android minSdk 26, targetSdk 36; iOS 17+; dependências em `pubspec.yaml`
- Camadas: UI → view model (`Notifier` do Riverpod) → casos de uso → repositório; estado por `Notifier`/`Stream`; `Future` + `Stream` (com `rxdart` para combinar fluxos)
- Banco: Drift (SQLite embarcado pelo pacote `sqlite3`); preferências: `shared_preferences`
- Integrações de plataforma atrás de interfaces em `lib/src` e implementadas em `lib/src/platform` (loja `in_app_purchase`, anúncios `google_mobile_ads`, voz `speech_to_text`); ligadas em `lib/main.dart`
- Testes: `flutter_test` (unitários, widgets e golden tests nas fontes 100/150/200%, claro e escuro)

### Estrutura de pastas

- `lib/src/domain` — modelo e regras de negócio; casos de uso (`ObserveListUseCase`), chamados pelos view models
- `lib/src/catalog` — modelo do catálogo embarcado, índice e busca; `embedded_catalog.g.dart` é **gerado** (`dart tool/generate_catalog.dart`) e vai para o git
- `lib/src/normalization` — acentos, plural pt-BR, sinônimos, busca aproximada, leitura do texto digitado/falado/colado
- `lib/src/prediction` — intervalo entre compras, sugestões
- `lib/src/data` — banco (Drift, `app_database.g.dart` é gerado por `dart run build_runner build`), preferências e repositórios
- `lib/src/premium`, `lib/src/ads`, `lib/src/voice` — regras e interfaces da versão completa, dos anúncios e da voz
- `lib/src/platform` — as implementações das interfaces acima (e a loja/dias falsos do debug)
- `lib/src/di/providers.dart` — provedores do Riverpod: repositórios vivem o app todo, casos de uso são montados a cada leitura
- `lib/ui/<tela>` — `XScreen` (pega o estado com `ref`) e `x_view_model.dart` com o estado da tela; `lib/ui/theme` e `lib/ui/components` são o tema e os componentes base
- `lib/l10n` — textos (`app_pt.arb`) e as classes geradas (`flutter gen-l10n`)
- `tool/` — catálogo e ícones (validar, gerar, baixar); `catalog/` — planilha mestre e SVG

Interfaces ficam no pacote de quem usa; a implementação fica em `data` ou `platform`, ligada nos provedores. Os testes trocam os provedores por fakes.

## Comandos

Requer Flutter (Dart 3.13+), JDK 17+ e o Android SDK.

- Baixar dependências: `flutter pub get`
- Rodar no emulador ou celular: `flutter run`
- Testes (inclui os screenshots): `flutter test`; um arquivo só: `flutter test test/ui/list_screenshot_test.dart`
- Screenshots: gravar `flutter test --update-goldens test/ui`, conferir `flutter test test/ui` (referências em `test/ui/goldens/`, no git). Cada tela é renderizada na tela de 411dp (xhdpi) como no app em Kotlin
- Análise: `flutter analyze` (regras em `analysis_options.yaml`; sem baseline, aviso se corrige no código)
- Formatar: `dart format lib test tool`
- Código gerado do banco (Drift): `dart run build_runner build`
- Textos novos: editar `lib/l10n/app_pt.arb` e rodar `flutter gen-l10n`
- Catálogo (valida `catalog/` e gera o catálogo embarcado): `dart tool/generate_catalog.dart` — use `dart tool/...`, não `dart run tool/...`
- Ícones do catálogo (baixa os SVG do Fluent usados na planilha para `catalog/fluent-svg/`): `dart tool/download_fluent_icons.dart` — rodar à mão ao usar um ícone Fluent novo
- Cobertura de ícones (confere `catalog/own-icons-queue.csv` e regrava `docs/prototipos/icones.html`): `dart tool/generate_icons_page.dart` — rodar à mão depois de mexer em ícones ou na fila
- Ícone do app e tela de abertura: `dart run flutter_launcher_icons` e `dart run flutter_native_splash:create`
- Build do Android: `flutter build apk --debug` (release: `flutter build appbundle`, IDs do AdMob em [docs/configurar-anuncios.md](docs/configurar-anuncios.md))
- CI (`.github/workflows/ci.yml`, a cada push e PR, runner macOS): confere o catálogo, `flutter analyze`, `flutter test` e o build — rode o mesmo antes de commitar; em falha, as diferenças de screenshot ficam no artefato `relatorios`

## Como trabalhar

- **Português** em conversas, commits, comentários/documentação e todo texto exibido ao usuário.
- **Inglês nos nomes do código**: classes, funções, variáveis, parâmetros, arquivos, pastas, recursos (`ic_add.svg`) e testes. Pacote e applicationId seguem `br.com.mentealerta.listadecompras`.
- **Texto exibido sempre em `lib/l10n/app_pt.arb`**, nunca fixo no código: plural com ICU, frases com marcadores (`{name}`), sem concatenar; o que fica em `lib/src` não monta frase ([plano §4.2](docs/plano-implementacao.md#42-arquitetura), traduções).
- Tarefas vêm do GitHub Project #5 ("Shopping List"), executadas com `/pick-task`. Cada issue traz contexto, critérios de aceite e dependências.
- Decisões: discutir um ponto por vez, com opções e uma recomendação; só depois registrar no plano (com data).
- Protótipos e HTML sempre como arquivo local em `docs/prototipos/` — nunca publicar no Claude (artifacts/docs).
- Rodar testes e análise antes de pedir validação.
- Commits referenciam a issue, ex.: `Adiciona X (#N)`.
