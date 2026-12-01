# Ficha da Play Store

Tudo o que vai no Play Console para publicar "Lista de Compras: Mente Alerta" (#76). Os textos seguem o [guia de linguagem](guia-de-linguagem.md). Para copiar e colar.

**Regra do formulário (2026-12-01):** declara-se só o que o app faz hoje. Quando entrar algo novo (Crashlytics, Analytics, sincronização), o cadastro na Play Store é atualizado junto com a [política de privacidade](politica-de-privacidade.md).

## Dados gerais

| Campo | Valor |
|---|---|
| Nome do app (30 caracteres) | Lista de Compras: Mente Alerta |
| Nome embaixo do ícone | Lista de Compras |
| ID do app | `br.com.mentealerta.listadecompras` |
| Tipo / categoria | Aplicativo · **Compras** (alternativa: Produtividade) |
| Grátis ou pago | **Grátis**, com compra dentro do app (`versao_completa`, R$ 19,90, compra única) |
| Contém anúncios | **Sim** |
| E-mail de contato | mente.alerta.app@gmail.com |
| Política de privacidade | https://lista-de-compras-mente-alerta.web.app/privacidade/ |
| Idioma | Português (Brasil) |
| Países | Brasil (o catálogo e os textos são só pt-BR) |

## Descrição curta (até 80 caracteres)

```
Sua lista de compras, fácil de ler e de usar. Digite ou fale o que precisa.
```

(75 caracteres.)

## Descrição completa (até 4.000 caracteres)

```
Lista de Compras: Mente Alerta é a lista de compras feita para ser fácil de ler e de usar.

Abre direto na sua lista. Sem cadastro e sem senha.

FAZER A LISTA
• Digite ou fale o que quer comprar. Segure o botão Falar e diga os produtos.
• O app entende do seu jeito: "refri", "aipim" ou "mexerica" funcionam.
• Cada produto tem um desenho grande ao lado do nome.
• Os produtos ficam por seção, na ordem do mercado.
• Está faltando alguma coisa? O app lembra do que você costuma comprar.

NO MERCADO
• Toque na bolinha ao lado do produto, ou passe o dedo sobre o nome, para riscar.
• Quando acabar, toque em Terminei.
• Se tocar sem querer, toque em Desfazer.

ENVIAR E RECEBER
• Envie a lista pelo WhatsApp, em texto simples.
• Copiou uma lista que recebeu? Toque em Colar a lista e confira antes de pôr.

PENSADO PARA LER BEM
• Letras grandes, que crescem junto com a letra do seu celular.
• Botões grandes, fáceis de tocar.
• Cores com bom contraste, claro ou escuro.
• Frases curtas, sem palavras difíceis.

SUA LISTA É SÓ SUA
• Sua lista e seu histórico nunca saem do seu celular.
• Sem login e sem cadastro.

GRÁTIS, COM ANÚNCIOS
Fazer a lista e usar no mercado é de graça. A versão grátis mostra alguns anúncios, nunca enquanto você faz as compras. Na primeira semana, não tem nenhum.

VERSÃO COMPLETA
Pague uma vez e use para sempre, por R$ 19,90. Sem anúncios, com todas as compras que você já fez e o que entrar depois. Quer conhecer antes? Teste de graça por 14 dias.

Mente Alerta é uma família de aplicativos para pessoas com 60 anos ou mais.
```

Conferir antes de colar: o preço (R$ 19,90) e os 14 dias de teste devem bater com o produto `versao_completa` no Play Console e com a tela do app (o app lê o preço da loja; o teste de 14 dias é do próprio app, `TRIAL_DAYS`).

## Gráficos

| Item | Arquivo | Tamanho |
|---|---|---|
| Ícone do app | [identidade/icone-play-store.png](identidade/icone-play-store.png) | 512 × 512 |
| Gráfico de recursos | [play-store/grafico-de-recursos.png](play-store/grafico-de-recursos.png) (fonte: [grafico-de-recursos.html](play-store/grafico-de-recursos.html)) | 1024 × 500 |
| Capturas de celular (5) | [play-store/capturas/celular-*.png](play-store/capturas/) | 1080 × 1920 |
| Capturas de tablet de 7" e de 10" (5) | [play-store/capturas/tablet-*.png](play-store/capturas/) | 2560 × 1600 |

Regras da Play: de 2 a 8 capturas por tipo de aparelho, PNG ou JPEG, cada lado entre 320 e 3.840 px, o lado maior no máximo o dobro do menor. A ordem da ficha é a dos números no nome do arquivo: 01 lista, 02 adicionar, 03 no mercado (com **Já peguei**), 04 modo escuro, 05 letra grande (200% no celular, 150% no tablet). Tiradas no emulador com o app de debug; nenhuma mostra anúncio nem a tela da versão completa (no debug ela mostra preço de teste).

Para refazer as capturas: ver "Como tirar as capturas" no fim.

## Formulário de Segurança dos Dados

Refere-se ao que o app faz **hoje** (2026-12-01): sem Firebase, só AdMob, compras da loja e voz.

**Perguntas iniciais**

| Pergunta | Resposta |
|---|---|
| O app coleta ou compartilha algum dos tipos de dados exigidos? | **Sim** |
| Todos os dados coletados são criptografados em trânsito? | **Sim** (o SDK de anúncios e o Google usam HTTPS) |
| Oferece forma de pedir a exclusão dos dados? | **Não há conta.** Marcar "não", com o texto: "O app não tem conta. A lista fica só no celular e some ao desinstalar. O ID de publicidade se apaga nos ajustes do celular." |
| Segue a política de Famílias? | Não (o app não é para crianças) |

**Dados coletados**

| Categoria → tipo | Coletado | Compartilhado | Opcional? | Finalidade | Observação |
|---|:---:|:---:|:---:|---|---|
| Identificadores do dispositivo ou outros → **ID do dispositivo ou outro** (ID de publicidade) | Sim | **Sim**, com o Google (AdMob) | Não | Publicidade ou marketing · Prevenção de fraudes, segurança e conformidade | Só na versão grátis. A chave **Anúncios do meu interesse** desliga a personalização |
| Atividade no app → **Interações no app** (o anúncio foi visto ou tocado) | Sim | **Sim**, com o Google (AdMob) | Não | Publicidade ou marketing · Prevenção de fraudes | Feita pelo SDK do AdMob; nada da lista |
| Informações e desempenho do app → **Diagnóstico** (desempenho do anúncio, erros do SDK) | Sim | **Sim**, com o Google (AdMob) | Não | Publicidade ou marketing · Prevenção de fraudes | Feito pelo SDK do AdMob |
| Localização → **Local aproximado** (pelo IP) | Sim | **Sim**, com o Google (AdMob) | Não | Publicidade ou marketing · Prevenção de fraudes | Só o IP; o app não pede permissão de localização |
| Áudio → **Gravações de voz ou som** | Sim | **Sim**, com o Google | **Sim** | Funcionalidade do app | Só quando o celular não entende a voz sem internet. O app avisa antes e o usuário pode escrever |
| Informações financeiras → **Histórico de compras** | Não | Não | — | — | A compra é feita e guardada pela loja; o app só recebe a confirmação. Não é coleta do app |

**Não coletados:** nome, e-mail, endereço, telefone, contatos, fotos, arquivos, calendário, mensagens, saúde, localização precisa. A lista e o histórico nunca saem do celular, por isso **não** entram no formulário.

**Se a Play perguntar sobre as finalidades:** o ID de publicidade e os dados de anúncios não são usados para análise do app nem para personalização *do app*; são do AdMob.

## Declarações do app

| Declaração | Resposta |
|---|---|
| Anúncios | **Contém anúncios** (versão grátis). Intersticiais, nunca durante a compra |
| ID de publicidade | **Sim, usa** (permissão `AD_ID`, vinda do SDK do AdMob). Finalidade: **Publicidade ou marketing** e **Prevenção de fraude** |
| Público-alvo | **18 anos ou mais** (o app é para 60+ e não é para crianças). Não marcar "Famílias" |
| Aplicativo de notícias | Não |
| Aplicativo de saúde | Não |
| Aplicativo financeiro | Não |
| Governo | Não |
| Permissões sensíveis | Só **microfone** (`RECORD_AUDIO`), para o botão **Falar** |
| Acesso ao app | Aberto, sem login: nada a informar |
| Compras no app | Um produto único, `versao_completa` (não consumível) |

## Classificação de conteúdo (IARC)

Categoria: **Utilitário, produtividade, comunicação ou outro** (não é jogo, rede social nem notícia). Responder:

| Pergunta | Resposta |
|---|---|
| Violência, sangue, conteúdo sexual, linguagem imprópria | Não |
| Drogas, álcool, tabaco, apostas | Não |
| Conteúdo gerado por usuários, interação entre usuários | **Não** (a lista é só do usuário; "Enviar" abre o app de mensagens, o app não troca nada) |
| Compartilha a localização do usuário com outros | Não |
| Permite compras digitais | **Sim** |
| Contém anúncios | **Sim** |

Resultado esperado: **Livre** (Brasil: L; IARC: 3+).

Para o AdMob, a classificação de anúncios é no máximo **G** ([configurar-anuncios.md](configurar-anuncios.md)).

## Checklist do Play Console

- [ ] Detalhes do app: nome, descrição curta e completa
- [ ] Ícone, gráfico de recursos e capturas (celular e tablet)
- [ ] Categoria e contato (e-mail)
- [ ] Política de privacidade (link)
- [ ] Segurança dos Dados (tabela acima)
- [ ] Declaração de anúncios e do ID de publicidade
- [ ] Público-alvo e conteúdo
- [ ] Classificação de conteúdo
- [ ] Produto `versao_completa` ativo ([configurar-compras.md](configurar-compras.md))
- [ ] IDs do AdMob e `app-ads.txt` ([configurar-anuncios.md](configurar-anuncios.md))
- [ ] Países: Brasil

## Como tirar as capturas

Emuladores: `Pixel_7_Capturas` (celular, com `wm size 1080x1920`) e `Pixel_Tablet` (2560 × 1600). Com o app de debug instalado:

```sh
adb -s emulator-5554 exec-out screencap -p > docs/play-store/capturas/celular-01-lista.png
adb -s emulator-5556 exec-out screencap -p > docs/play-store/capturas/tablet-01-lista.png
```

Fonte grande: `adb shell settings put system font_scale 1.5`. Modo escuro: `adb shell cmd uimode night yes`. Esconder a barra de notificações com `adb shell settings put global sysui_demo_allowed 1` e o modo demonstração.
