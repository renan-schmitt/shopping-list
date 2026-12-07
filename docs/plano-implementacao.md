# Plano de Implementação — Lista de Compras 60+

> Documento vivo. Baseado em [ideias.md](ideias.md). Última revisão: 2026-11-25.

## Princípios

- **Zero fricção:** sem login, sem cadastro, sem configuração. O app abre direto numa folha de lista vazia.
- **Linguagem do dia a dia:** "Jogar a lista fora", "Terminei", "Desfazer" — nunca "apagar", "finalizar". ("Ops, voltar" virou "Desfazer" em 2026-11-23.)
- **Acessibilidade não é premium:** tudo que torna o app usável fica grátis.
- **Dados no celular:** sem backend na primeira fase. Privacidade como argumento de venda.
- **Android primeiro**, com tecnologia que permita levar para o iPhone sem reescrever.

---

## 1. Básico (MVP)

O que precisa existir na primeira versão publicada.

### 1.1 Lista
- [ ] Lista única, com aparência de folha de papel
- [ ] Linha do produto: marca de riscar → nome (sem imagem do produto desde 2026-12-06, §4.4)
- [ ] Quantidade opcional ("2 leites", "1 kg de carne moída"): só aparece se a pessoa informou, em letra menor
- [ ] Detalhe livre junto ao nome ("leite **desnatado**", "café da marca X")
- [ ] Edição simples do produto: nome, botões grandes − / + para quantidade (fundo verde), campo de detalhe (sem teclado numérico nem lista de unidades) e **Tirar da lista** em destaque, com lixeira. Abre pelo modo **Alterar a lista**, não pelo toque na lista (2026-11-22, retorno do primeiro uso)
- [ ] Botão **Alterar a lista** no fim da folha: abre a lista inteira em modo de mudança; tocar num produto abre a edição. **Jogar a lista fora** fica no fim desse modo, com a confirmação de sempre (2026-11-22)
- [ ] Produto repetido não duplica: "Leite já está na lista. Quer mais um?"
- [ ] Marcar como comprado **deslizando ou tocando** — item fica riscado e cinza, com vibração. Tocar só risca: não abre a edição, para evitar toques acidentais (2026-11-22)
- [ ] **Desfazer** qualquer ação (marcar, tirar, jogar fora) — no lugar de "Ops, voltar" desde 2026-11-23
- [ ] Botão **Terminei**: tira da lista o que foi comprado e grava no histórico
- [ ] **Tela única que se adapta** (sem "modo No mercado"):
  - Antes de riscar o primeiro produto: botão grande **Adicionar**
  - Depois de riscar o primeiro produto: botão grande **Terminei** com contador "Faltam 5"; "Adicionar" continua disponível, menor; tela para de apagar
  - Depois do "Terminei": volta ao estado inicial; produtos não riscados ficam para a próxima vez
- [ ] Lista sempre agrupada por seção na ordem típica do mercado
- [ ] Produto riscado vai para a seção **Já peguei**, no fim da lista; as seções de cima ficam só com o que falta (2026-11-22, retorno do primeiro uso; antes ficava no lugar)
- [ ] Topo da lista vazia: título **Lista de Compras** centralizado e "Toque em **Adicionar** para começar sua lista." (2026-11-22)
- [ ] **Jogar a lista fora**: com confirmação e possibilidade de voltar atrás, dentro do modo **Alterar a lista**

### 1.2 Adicionar produtos
- [ ] Tela de adicionar (2026-11-22, retorno do primeiro uso):
  - Campo "Digite ou fale o que quer comprar."; botão **Voltar** com o "<" ao lado do texto (2026-11-29; antes, seta curva que girava ao abrir, ao lado de "Voltar para a lista")
  - Resultados da busca sob o título "Adicionar na lista de compras", em fundo verde-folha, cada produto numa caixa creme com contorno; ficam por cima da lista de adicionados enquanto abertos
  - Lista **Adicionados**, sem seções, logo na tela: o que a pessoa acabou de pôr aparece ali, para ela ver que entrou. Ao voltar, a lista principal mostra tudo organizado, como sempre
  - Aviso depois de pôr: "Adicionado: Farinha." (forma que serve para masculino e feminino)
  - Produto repetido: "Sim, mais um" e "Não" com a mesma fonte
- [ ] Digitando, com busca aproximada ("maca" encontra "maçã")
- [ ] Falando — inclusive vários itens de uma vez ("arroz, feijão e dois litros de leite")
- [x] Escolhendo de sugestões (mais comprados / sugestões do histórico) — 2026-11-25, #65: na tela de adicionar, com o campo vazio, **Você costuma comprar** (só o título, sem número nos produtos) entre "Colar a lista" e "Adicionados", no mesmo cartão das opções da busca. Entram os produtos de costume pela regra do §3.4 (3 compras, intervalo de 2 dias ou mais, até 3× o intervalo sem comprar), mesmo sem estar faltando, fora os que já estão na lista; do mais perto de acabar para o menos, no máximo 8. O "Não" do "Está faltando?" não esconde o produto aqui: na tela de adicionar a pessoa está escolhendo. O nome é o termo preferido da pessoa (#44) ou o da última compra. Um toque põe na lista sem quantidade, na seção do produto (ou na escolhida), com "Adicionado: Café."; o produto sai das sugestões, vai para "Adicionados" e volta se a pessoa tirá-lo da lista
- [ ] Produto desconhecido é aceito normalmente, na seção Outros
- [ ] Separação automática do texto/fala em quantidade + unidade + produto + detalhe ("dois litros de leite", "meio quilo de carne moída", "uma dúzia de ovos")
- [ ] Unidades reconhecidas: unidade, kg, grama, litro, dúzia, meia dúzia, pacote, caixa, lata, garrafa, maço, bandeja, pote
- [ ] Números por extenso (um a vinte, meio/meia, dúzia)

### 1.3 Catálogo e normalização
- [ ] Catálogo local (~1.500 produtos) com: nome, sinônimos, categoria, ordem de corredor
- [ ] Normalização: minúsculas, sem acento, plural → singular, sinônimos (maça = maçã = maçãs)
- [ ] Regionalismos do Brasil inteiro (aipim/mandioca/macaxeira, mexerica/bergamota/tangerina, pão francês/cacetinho/pão de sal, bolacha/biscoito...)
- [ ] Produtos regionais (flocão, goma de tapioca, farinha d'água, erva-mate, queijo coalho...)
- [x] Exibir sempre o nome que a pessoa usou; internamente mapeado ao produto canônico (mesmo ícone, categoria e histórico) — 2026-11-25, #44: a lista e o histórico guardam o nome usado em cada compra
- [x] Aprender localmente o termo preferido da pessoa para as sugestões — 2026-11-25, #44: aprende ao pôr na lista (digitando, falando ou colando) e ao trocar o nome, só quando o nome é exatamente um nome ou sinônimo do catálogo para aquele produto ("cacetinho" sim, "cacetinho da padaria" não), com a grafia do catálogo; vale o último usado. A busca mostra esse termo nas opções aproximadas ("pão" → cacetinho, com o ícone do pão francês); o produto que o texto já nomeia fica com o termo digitado. As sugestões da previsão usam o mesmo `PreferredTermRepository`

### 1.4 Categorias
- [ ] Agrupamento automático pela categoria do catálogo
- [x] Mudar a categoria de um item manualmente (e o app lembra da escolha) — 2026-11-25, #56: na edição, **Mudar de seção** abre uma tela com as seções na ordem do mercado (a atual com ✓ e "Está aqui"; tocar escolhe e volta). Grava ao sair da edição, como o resto, e o "Desfazer" volta a seção do item, sem esquecer a escolha. A escolha fica no celular (`section_choice`), pelo produto do catálogo (vale para qualquer nome dele: "aipim" e "mandioca") ou, se desconhecido, pelo nome normalizado ("Sabões de coco" = "sabão de coco"); vale a última. Aplica ao pôr na lista (digitando, falando ou colando) e ao trocar o nome para outro produto, a não ser que a pessoa tenha escolhido a seção naquela edição. Na conferência da **Lista recebida** não aparece: a escolha vale quando o produto entra
- [ ] Categorias ordenadas como um mercado costuma ser (hortifrúti, padaria, açougue, frios, mercearia, limpeza, higiene...)

**Seções decididas (2026-11-11, #14)** — lista fechada em [catalog/sections.csv](../catalog/sections.csv), nesta ordem: Hortifrúti, Padaria, Açougue e peixaria, Frios e laticínios, **Congelados**, Mercearia, Bebidas, Limpeza, Higiene e farmácia, Pet e **Outros**.
- Na interface a palavra é **"Seção"**, nunca "Categoria".
- **Congelados** é seção própria (sorvete, pizza, lasanha não cabem nas outras) e fica junto de Frios, na área refrigerada.
- **Outros** recebe os produtos que o app não reconhece e fica sempre por último.
- Cada seção tem um ícone Fluent, usado como reserva do produto sem ícone próprio (seção 4.4).
- O id da seção (em inglês) nunca muda; a ordem pode mudar. A planilha mestre do catálogo usa esses ids.

### 1.5 Histórico e sugestões
- [ ] Histórico de compras (data + produtos comprados + quantidade) gravado a cada "Terminei"
- [x] Tela **O que já comprei** — 2026-11-23, #66: compras da mais recente para a mais antiga, cada uma com a data por extenso na faixa ("Hoje, 2 produtos", "Ontem", "Há 12 dias", em dias do calendário no fuso do celular; sem "semana passada", ambíguo) e os produtos com ícone e quantidade. **Adicionar** ao lado de cada produto (2026-11-29, retorno de uso) o põe de volta na lista com o nome e a quantidade daquela compra; o que já está na lista mostra **Na lista**. Grátis mostra os últimos 30 dias (de hoje até há 30 dias); as compras antigas ficam no banco para a previsão e o premium. Entrada pelo botão **O que já comprei** no fim da folha, abaixo de "Alterar a lista", e na lista vazia, só quando há compra nesses 30 dias
- [ ] Previsões no MVP usam só a frequência; quantidade fica gravada para uso futuro
- [x] Modelo simples: intervalo entre compras de cada produto (mediana dos últimos 5, a partir de 3 compras; parâmetros na §3.4, 2026-11-25, #62) — 2026-11-25, #63: `shared/prediction` calcula o padrão de cada produto e os que estão faltando, do mais atrasado ao menos, fora os que já estão na lista; o "Não" já está na regra e passa a ser gravado com a #64
- [x] Sugestão no topo da lista: "Faz 12 dias que você comprou café. Está faltando?" — **Sim, pôr na lista** adiciona (§3.4) — 2026-11-25, #64: cartão no topo da folha, também na lista vazia (depois do "Terminei" ela costuma ficar vazia), com o ícone do produto ao lado da frase e, embaixo, **Sim, pôr na lista** e **Não**, um sobre o outro. Um produto por vez, o mais atrasado; respondido, vem o próximo. **Sim** põe o produto com o nome da última compra, sem quantidade, na seção dele (ou na escolhida pela pessoa); **Não** fica gravado no banco (tabela `suggestion_dismissal`, banco na versão 2) e o produto volta só no próximo ciclo. Nenhum dos dois mostra aviso com "Desfazer": o produto aparece na lista, e sai pelo "Alterar a lista". O nome entra em minúscula no meio da frase ("comprou café"), menos sigla. Os eventos `sugestao_exibida`/`sugestao_aceita` entram com o analytics (#69)

### 1.6 Compartilhar (sem backend)
- [x] Enviar a lista como texto pelo WhatsApp / outros apps — 2026-11-24, #67: botão **Enviar** (era "Mandar a lista" no fim da folha) no topo verde da lista desde 2026-11-29, ao lado de **Ajustes**, só quando há o que comprar; abre a tela de compartilhar do Android. O texto leva só o que falta (sem "Já peguei"), por seção na ordem do mercado, com o negrito do WhatsApp (`*Lista de compras*`, `*Hortifrúti*`) e um produto por linha com a quantidade como na lista: "- Leite desnatado (2 litros)". O evento `lista_compartilhada` entra com o analytics
- [x] Colar uma lista recebida (texto) e transformar em itens — 2026-11-24, #68: na tela de adicionar, "Copiou uma lista no WhatsApp?" e **Colar a lista**, só quando há texto copiado (o app olha só se há texto, sem ler; o texto é lido no toque, e o Android 12+ mostra o aviso de que colou). O texto passa pelo mesmo leitor da voz (§3.3), depois de limpo: marcadores e numeração ("-", "•", "1.", "☐"), negrito do WhatsApp, cabeçalho de mensagem copiada ("[18:23, 24/11/2026] Maria:"), títulos ("Lista de compras", linha que termina em ":", nome de seção) e a quantidade depois do produto, que vem para o começo ("Leite (2 litros)", "Arroz 5kg", "Banana x6"). O nosso "Mandar a lista" volta igual. Antes de entrar, a conferência **Lista recebida**: um produto por linha com a lixeira, "Leite já está na lista." (não entra de novo, como na voz) e, presos no pé da tela, **Pôr 5 produtos na lista** e **Deixa pra lá** (também o voltar do celular). Sem produto: "Não achei produtos no texto copiado.". A conferência fica pronta para a voz (#61). Fica para outra issue: corrigir um produto na conferência (#136)
  - Corrigir um produto na conferência — 2026-11-25, #136: **tocar no produto** abre a edição, como no **Alterar a lista** (a lixeira continua; o TalkBack ganha a ação "Mudar"; dica "Toque no produto para mudar. Toque na lixeira para tirar o que não quer."). A edição é a mesma da #55 (nome com o ícone, Menos / Mais, detalhe), por cima da conferência, com **Voltar para a lista recebida** no topo e sem **Tirar da lista**; nada é gravado e, ao voltar (também pelo voltar do celular), o produto fica mudado no mesmo lugar. Trocar o nome por outro produto conhecido troca o produto e o ícone, como na edição. Descartados: botão "Mudar" em cada linha (dois botões por linha apertam o nome em 200%), segurar o produto (ninguém descobre), editar na própria linha (a lista pula e o teclado cobre os botões). **Separar um produto em dois** fica de fora: a pessoa renomeia e adiciona o outro digitando; descartados a vírgula no nome (escondido) e um botão "Separar em dois" (mais um conceito por um caso raro)
- [x] Receber uma lista pelo "Compartilhar" do WhatsApp — 2026-11-25, #135: o app aparece na tela de compartilhar do Android com o próprio nome, "Lista de Compras", para texto (`ACTION_SEND`, `text/plain`). Segurar a mensagem → Compartilhar → Lista de Compras abre a tela de adicionar direto na conferência **Lista recebida**, pelo mesmo leitor do "Colar a lista". Com o app já aberto (uma instância só, `singleTask`), o que estiver por cima da lista fecha (a edição grava o rascunho) e uma conferência aberta dá lugar à nova. Sem produto: "Não achei produtos na mensagem.". O texto recebido nunca vai para log, crash ou analytics

### 1.7 Acessibilidade
- [x] Letras grandes por padrão (nome do produto ~28sp, linhas ≥ 72dp) e respeito ao tamanho de fonte do sistema — 2026-11-22, #71: fonte até 200% sem texto cortado; palavra que não cabe quebra com hífen, na separação de sílabas do português ("DESNA-TADO"), em vez de partir em qualquer letra
- [x] Áreas de toque ≥ 64dp
- [x] Alto contraste; estado nunca indicado só por cor
- [ ] ~~Compatível com TalkBack~~ — **retirado em 2026-12-01 (migração para Flutter): o app não dá suporte a leitor de tela (TalkBack e VoiceOver).** Era: 2026-11-22, #71: na linha da lista, além de riscar, as ações "Mudar" (abre a edição) e "Tirar da lista" (com aviso e "Ops, voltar"), sem passar pelo "Alterar a lista"; quem enxerga não vê diferença (o motivo da #121 era o toque acidental, que não existe num menu de ações). Campo vazio lê o exemplo depois do rótulo. Teste manual sem falhas em 2026-11-22 ([roteiro](teste-usuarios/talkback.md))
- [x] Tela não apaga enquanto a pessoa está comprando (após riscar o primeiro produto)

Checks automáticos do app em Kotlin (#71, retirados em 2026-12-01 junto com o leitor de tela): `ScreensAccessibilityTest` confere, em todas as telas e estados, com fonte em 100% e 200%, que todo tocável tem nome e 64dp, que nenhum texto é cortado nem palavra partida sem hífen e que só campo de texto tem descrição própria. Substitui o Accessibility Test Framework, que não roda no Robolectric. Os testes rodam em pt-BR, como o celular.

### 1.8 Segurança dos dados
- [x] Android Auto Backup ativado (salva no Google Drive do celular, sem login no app) — 2026-11-22, #73: só o banco e as preferências entram no backup e na troca de celular; sem exigir bloqueio de tela (quem não tem ficaria sem backup)

---

## 2. Pontos em aberto

Decisões que ainda precisam ser tomadas, mas não exigem pesquisa aprofundada.

| # | Ponto | Opções / observação |
|---|---|---|
| 1 | ~~Stack principal~~ | **Decidido:** Kotlin Multiplatform + Jetpack Compose (ver seção 4) |
| 2 | ~~Modelo de cobrança do premium~~ | **Decidido:** híbrido — compra única "Premium para sempre" (fase 2) + assinatura "Plano Família" (fase 3). Ver seção 5 |
| 3 | Preço do premium | **Em discussão** — depende da evolução do app. Referência inicial: Premium para sempre ~R$ 19,90–29,90; Plano Família ~R$ 6,90/mês ou R$ 49,90/ano. Concorrentes: Bring! US$ 8,99/ano, AnyList US$ 9,99–14,99/ano, OurGroceries ~US$ 1/mês. Validar com experimentos de preço do Play Console |
| 4 | ~~Abrangência regional do catálogo~~ | **Decidido:** Brasil inteiro desde o MVP, só pt-BR. Nome exibido é sempre o que a pessoa usou; preferência aprendida localmente, sem perguntar região. Curadoria na fase 0 com validação em 4 regiões (processo na seção 3.5). Portugal/outros países fora do escopo |
| 5 | ~~Nome e identidade visual~~ | **Decidido (2026-11-10, #1):** o app faz parte da família **Mente Alerta** (marca do app para 60+ sobre golpes e educação; publicado pela mesma conta da Play Store). Título na loja **"Lista de Compras: Mente Alerta"** (30 caracteres, o limite); nome embaixo do ícone **"Lista de Compras"** (diferente do app Mente Alerta; pode aparecer cortado em celulares de uma linha — conferir num Motorola nos testes da fase 0). Evitar "vó", "sênior", "melhor idade". Identidade visual: estilo quadrinhos com destaque verde-folha — ver seção 4.8. **Verificações:** "Anota Aí" descartado — conflita com a Anota AI (robô de pedidos ligado ao iFood, app com 1,2 mi+ instalações) e `anotaai.com.br`/`.com` estão ocupados; reservas Caderninho e Listinha descartadas (já existem); `mentealerta.com.br` pertence a terceiros (não bloqueia: política de privacidade pode ficar no GitHub Pages). **Pendente:** busca da marca "Mente Alerta" no INPI (classes 9 e 42) |
| 6 | ~~Tom das mensagens~~ | **Decidido:** ver [guia-de-linguagem.md](guia-de-linguagem.md). Validar vocabulário nos testes da fase 0 |
| 7 | ~~Quantidade e unidade~~ | **Decidido:** entrada livre com separação automática (quantidade, unidade, produto, detalhe); quantidade opcional; edição com botões − / +. Ver seções 1.1 e 1.2 |
| 8 | ~~Itens "Sempre compro"~~ | **Decidido:** bloco "Os de sempre" (fase 2, premium). Produtos **nunca** voltam sozinhos para a lista — a pessoa põe todos com um toque ou um a um. Bloco aparece com a lista vazia ou após o "Terminei". Produto vira "de sempre" pelo botão "Compro sempre" na edição ou por sugestão do app baseada no histórico |
| 9 | ~~Modo "No mercado"~~ | **Decidido:** sem modo separado — uma tela que se adapta sozinha. Riscar o primeiro produto marca "estou comprando". Ver seção 1.1 |
| 10 | ~~Banco de ícones~~ | **Decidido:** Fluent Emoji Color + complemento próprio (ver seção 4.4) |
| 11 | ~~Coleta de métricas de uso~~ | **Decidido:** Crashlytics + eventos anônimos; conteúdo da lista nunca sai do celular (ver seção 4.5) |
| 12 | ~~Rodapé "Adicionar" + "Terminei"~~ | **Decidido (2026-11-21, #52):** sempre empilhados, em largura total, de 100% a 200% de fonte. Comprando: "Adicionar" menor (64dp) em cima e "Terminei" grande (88dp) embaixo, perto do polegar, com "Falta 1" / "Faltam N" / "Não falta nada". Antes de riscar: só o "Adicionar" grande. **Tela larga (2026-11-29):** com 560dp ou mais (tablet, celular deitado), os dois ficam lado a lado, na mesma altura, com o "Terminei" à direita; a folha e o rodapé ficam no meio, com no máximo 640dp. Os botões pouco usados (**Alterar a lista**, **O que já comprei**, **Versão completa**) viram botões leves: contorno fino, sem sombra, ícone ao lado do nome, área de toque de 64dp; sem contorno eles se confundiam com a lista. **Enviar** e **Ajustes** ficam num topo verde, como o das outras telas, com contorno, ícone e nome brancos (no escuro, na cor de cima do verde). Em todos os botões, o ícone fica ao lado do texto, nunca em cima. Títulos de seção em 24sp (eram 30), menores que os nomes. Marca redonda do produto com fundo branco (no escuro, o papel). **Ajuste (2026-11-30, teste no tablet):** no topo verde, **Ajustes** à esquerda e **Enviar** à direita, em botões compactos: pouco espaço dentro, contorno de 2dp, ícone de 24dp e nome em letra menor (20sp), em caixa normal; a área de toque continua com 64dp, em volta do contorno. **Jogar a lista fora** passou a ter a cara do **Adicionar** (verde, letra grande), com o cesto colorido. **Riscar:** só o toque na marca redonda risca (o resto da linha não, para evitar riscos acidentais); passar o dedo na linha, para qualquer lado, vai riscando o nome junto com o dedo, como o lápis no papel, e num produto riscado vai apagando o risco. O traço fica completo quando o dedo anda o comprimento do nome (no mínimo 72dp, no máximo 60% da linha); se o dedo para antes, o traço volta. A linha não anda mais com o dedo |
| 13 | ~~Aviso com "Ops, voltar"~~ | **Decidido (2026-11-22, #59):** aviso no pé da tela depois de tirar um produto, do "Terminei" e de jogar a lista fora; fica **15 s** (50% a mais que o padrão longo do Android), ou mais se o TalkBack pedir; um aviso novo tira o anterior na hora. Riscar não mostra aviso (guia de linguagem): tocar de novo tira o risco, e o "Ops, voltar" também desfaz | **Revisto (2026-11-23, teste do app):** o aviso fica **no meio da tela**, sem escurecer a lista, com **Desfazer** (no lugar de "Ops, voltar") e **Certo** (só fecha), um embaixo do outro. Abrir outra tela fecha o aviso. A lista **Adicionados** ganhou uma lixeira em cada produto (única exceção ao "ícone sempre com o nome"), com o mesmo aviso. Na busca, quando só há batidas aproximadas ("nescau" → Nescafé), **Pôr “nescau” na lista** vem primeiro e é o que entra pelo "pronto" do teclado. **Revisto (2026-11-25, teste no tablet):** solto sobre a tela, o aviso se misturava com ela e parecia erro. Agora todo aviso e o "Jogar a lista fora?" abrem em primeiro plano, num diálogo: o fundo escurece pela metade e, no Android 12+, também desfoca (só quando o aparelho aguenta); nada atrás responde ao toque. Nos avisos com **Desfazer**, tocar fora da caixa e o voltar do celular valem como **Certo**, e o aviso continua sumindo sozinho em 15 s; o do fim da primeira semana só fecha pelos botões ou pelo voltar do celular. Descartado: travar só os avisos que esperam resposta, que deixaria dois jeitos de aviso

---

## 3. Precisa de mais análise

Funcionalidades com risco técnico, de política das lojas ou de UX que exigem estudo antes de decidir.

### 3.1 Aviso ao chegar perto do mercado
- **Problema:** exige permissão de localização "o tempo todo". No Android 11+ essa opção fica escondida nas configurações — difícil para o público 60+. O Google Play exige justificativa e revisão para localização em segundo plano.
- **Problema 2:** saber onde ficam os mercados exige API paga (ex.: Google Places), o que conflita com "sem backend".
- **Hipótese a validar:** botão "Estou no mercado" que grava o local na primeira visita; depois um geofence local (limite de 100 por app) avisa nas próximas. Sem API externa.
- **Versão completa (2026-11-24, #79).** A ordem das seções **por mercado** (seção 3.8) nasce junto com este aviso, que sabe em qual mercado a pessoa está.
- **A analisar:** taxa de aceitação da permissão nesse público, consumo de bateria, política do Google Play, comportamento no iOS.

### 3.2 Notificações em geral
- Android 13+ exige permissão explícita para notificações — quando e como pedir sem assustar?
- Frequência: evitar que o app vire "chato". Definir limites (ex.: no máximo 1 por dia).
- Gatilhos: lista grande, produto atrasado em relação ao padrão, lembrete de compra.

### 3.3 Reconhecimento de voz

**Decidido (2026-11-21, #29).** A interpretação de quantidades já foi feita (#45, #46, #47).

**Revisto em 2026-11-22 (retorno do primeiro uso):** a voz não depende de internet. No Android 12+, o app usa o reconhecedor do próprio celular (`createOnDeviceSpeechRecognizer`); sem a voz pt-BR, pede para baixar uma vez (Android 13+). Só sem esse caminho (Android 8–11, ou celular sem reconhecedor no aparelho) usa o serviço padrão, que pode precisar de internet. O "Sem internet" aparece só em erro de rede de verdade; "idioma não disponível" leva ao download da voz. **Segurar para falar, soltar para parar** (como no WhatsApp): sem "Terminei" e sem reabrir o microfone sozinho; o TalkBack ganha a ação de tocar para abrir e tocar para fechar. Na tela (#123): "Segure para falar." acima do botão, que fica no mesmo lugar e vira **Terminei** com o microfone aberto; um toque rápido mostra "Segure o botão enquanto fala.". Enquanto o dedo segura, a escuta continua depois das pausas; o limite de ~8 s de silêncio fica só no modo do TalkBack. Depois de "Usar o microfone" ou da permissão do Android, a pessoa segura de novo.

~~**Reconhecedor:** `SpeechRecognizer` com o serviço de voz padrão do celular (quase sempre o do Google), pedindo offline com `EXTRA_PREFER_OFFLINE`. Sem o pacote pt-BR baixado, usa a internet.~~
- Pede até 5 alternativas e fica com a que mais bate com o catálogo.
- Mostra o texto aparecendo enquanto a pessoa fala (resultados parciais).
- A escuta não acaba numa pausa curta: o app reabre o microfone sozinho até a pessoa tocar em "Terminei" ou ficar uns 8 s em silêncio (valor provisório).
- Android 13+ sem o pacote pt-BR offline: oferecer o download uma vez, nas configurações ("Baixar a voz para usar sem internet"), sem insistir.
- Descartados: só o reconhecedor do aparelho (`createOnDeviceSpeechRecognizer`, Android 12+), que deixaria muita gente sem voz; motor próprio embarcado (Vosk, Whisper), que pesa dezenas de MB e é lento em aparelho de entrada. O motor próprio fica como plano para depois, se a privacidade ou a qualidade virarem problema.

**Vários itens numa frase:** fronteiras pelo catálogo, no `shared` (funciona offline e no iOS). O produto é sempre o nome mais longo que o catálogo conhece, então nomes com "e" ou "de" ficam inteiros ("biscoito água e sal", "pão de queijo").
- Separa em: pausa (cada resultado da voz é separado por conta própria), vírgula, ponto, ponto-e-vírgula, quebra de linha, a palavra "e" fora de um nome do catálogo, início de um produto conhecido, início de uma quantidade seguida de produto conhecido. Vírgula e ponto entre dígitos não separam ("1,5 kg") (2026-11-21, #48).
- Só nome ou sinônimo exato (sem acento, singular) gera fronteira. A busca aproximada fica de fora, para palavras soltas não virarem produto por engano.
- Palavra de ligação ("com", "sem", "de") antes de um produto não separa: "frango com batata" é um item, com detalhe "com batata".
- Produto desconhecido vai até a próxima fronteira. Palavras sem fronteira depois de um produto viram detalhe dele.
- Antes de entrar na lista, a pessoa vê os itens entendidos, um por linha, e pode tirar algum ou tocar nele para mudar nome, quantidade e detalhe (2026-11-25, #136). A tela fica para a issue da tela de voz.
- Limite conhecido: dois produtos desconhecidos seguidos, sem pausa e sem "e", viram um item só. A pessoa corrige na conferência: renomeia para um e adiciona o outro digitando (separar em dois ficou de fora, 2026-11-25, #136).
- Descartados: exigir pausa ou "e" entre os itens, que joga o trabalho na pessoa; IA para separar, que mandaria a lista para fora do celular.

**Sem internet e privacidade:**
- Sem internet e sem pacote offline: "Sem internet, não consigo ouvir agora. Você pode escrever.", com a opção de escrever logo ali.
- (2026-11-22) Com o reconhecedor do aparelho, o som não sai do celular e o aviso longo sai: fica só o pedido de microfone do Android. O aviso abaixo, com o botão **Escrever** (antes "Não, vou escrever"), só aparece quando o app cair no serviço padrão.
- Aviso uma vez, junto da explicação antes de pedir o microfone: "Para você falar os produtos, o app precisa usar o microfone. Para entender o que você fala, o celular pode enviar o som ao Google." Depois fica na tela de privacidade das configurações.
- O texto reconhecido nunca vai para logs, crashes ou analytics. Só o evento `item_adicionado { origem: voz }` (seção 4.5).

**Na tela (2026-11-22, #60):**
- Botão **Falar** (com microfone) na tela de adicionar, logo abaixo de "Procurar produto". Fora do rodapé da lista, para não competir com "Adicionar" e "Terminei". Some se o celular não tiver serviço de voz.
- A explicação vem antes do pedido de microfone do Android, com **Usar o microfone** e **Não, vou escrever**. Respondendo "Não", ela volta na próxima vez.
- Ouvindo: "Estou ouvindo. Pode falar.", cada trecho entendido numa linha e **Terminei**. O TalkBack lê só o "Estou ouvindo", para o microfone não ouvir o próprio celular.
- Recados: os do guia, mais "Sem o microfone, não consigo ouvir. Você pode escrever." (permissão negada) e "Não deu certo ouvir agora. Você pode escrever." (microfone ou serviço com problema). Os que sugerem escrever abrem o teclado.
- Até a conferência (#61), o que foi falado entra direto na lista, sem a pergunta de produto repetido, com o aviso "3 produtos entraram na lista."
  - **Revisto em 2026-11-22 (#127):** o que já está na lista não entra de novo nem muda a quantidade, como no "Não" da pergunta de produto repetido; o repetido na mesma fala também entra uma vez só. O aviso diz o que entrou e, em outra linha, o que já estava ("Leite já estava na lista." ou "2 produtos já estavam na lista."). Descartados: somar na quantidade (muitas vezes a pessoa só esqueceu que já estava) e perguntar no meio da fala (fica para a conferência da #61, que mostra "já está na lista").

**Prova de conceito:** não haverá uma separada. A primeira issue da tela de voz começa medindo num celular de entrada:
- se a escuta reabre sem bipe nem atraso incômodo;
- se ~8 s de silêncio é um bom limite;
- quanto o offline erra;
- se as alternativas vêm também no offline.

Se a escuta não reabrir bem, revemos a escolha do reconhecedor.

### 3.4 Modelos de padrão de compra

**Decidido (2026-11-25, #62).** Vale para "Está faltando?" (#64) e "Você costuma comprar" (#65); o cálculo fica no `shared/prediction` (#63).

**Quando confiar:**
- **3 compras** do produto (2 intervalos) antes da primeira sugestão. Com 2, um intervalo por acaso já viraria sugestão errada, e a pessoa deixa de confiar.
- **Intervalo** = **mediana dos últimos 5 intervalos**: uma viagem de um mês não estraga o "costuma".
- Conta em **dias do calendário, no fuso do celular**, como em "O que já comprei"; duas compras do mesmo produto no mesmo dia valem uma.
- Intervalo de **menos de 2 dias** não gera sugestão (pão de todo dia).
- **Atrasado** quando os dias desde a última compra passam de **1,2× o intervalo** (folga de 20%).
- **Para de sugerir** depois de **3× o intervalo** sem comprar (a pessoa deixou de usar); volta sozinho quando ela compra de novo.
- Produto que **já está na lista** não é sugerido.
- Usa o **histórico inteiro**, também no grátis (§5); o produto é o do catálogo (`productId`, vale para qualquer nome dele) ou, se desconhecido, o nome normalizado, como a escolha de seção (§1.4).
- **"Não" dispensa até o próximo ciclo:** volta só depois de mais um intervalo inteiro, contado do "Não"; comprar recomeça a contagem.

**Como explicar:**
- **"Está faltando?"** diz só o tempo desde a última compra, fato que a pessoa confere na memória: "Faz 12 dias que você comprou café. Está faltando?" · **Sim, pôr na lista** · **Não**. "Faz N dias" em `<plurals>`. O "a cada 10 dias" não aparece (frase longa em 200%), nem no TalkBack, para ser igual para todos; pode servir ao lembrete fora do app (#96).
- **"Você costuma comprar"** é só o título, com os produtos embaixo, sem número em cada um.
- Descartados: tempo e costume juntos ("...Você costuma comprar a cada 10 dias..."), longo demais; só o costume, que a pessoa não consegue conferir.

**Produtos comprados juntos (coocorrência): fora do MVP.** Precisa de muitas compras para valer (uns 2 meses com compra semanal), seria um terceiro tipo de sugestão na tela e é difícil de explicar. O histórico já guarda os produtos de cada compra, então dá para ligar depois sem mudar o banco. Avaliar junto de "Os de sempre: sugestão baseada no histórico" (#93, fase 2).

### 3.5 Curadoria do catálogo e dos ícones

**Decidido (2026-11-11, #13).** A cobertura de ícones foi decidida na seção 4.4.

**Fonte da lista inicial:** rascunho gerado com IA, uma seção por vez, direto no formato da planilha mestre. Depois, cada linha passa por revisão humana.
- **Conferência de cobertura:** fontes públicas servem só de checklist, sem copiar: lista de produtos da POF/IBGE (básicos e regionais), tabela TACO (alimentos) e cesta básica do DIEESE (o mínimo).
- **Open Food Facts descartado:** cadastra produtos de marca com código de barras, não genéricos, e a licença ODbL obrigaria a publicar a base derivada com a mesma licença.

**Validação dos regionalismos:** 4 grupos de regiões (Norte, Nordeste, Centro-Oeste + Sudeste, Sul).
- Regionalismo vindo da IA entra como **"a confirmar"**. Vira **confirmado** com pelo menos uma evidência registrada na planilha: site de mercado da região ou dicionário que marque o termo como regional.
- **Foco nos termos ambíguos** (ex.: "bergamota", "goma", "bolacha"): é aí que mora o risco de levar ao produto errado, com seção e ícone errados. Um sinônimo que ninguém usa não faz mal, porque o app mostra o nome que a pessoa usou.
- Termo ambíguo só entra no catálogo depois de revisão humana: leva ao produto mais comum ou fica fora dos sinônimos (e vira produto desconhecido). Nunca é decidido só pela IA.
- Regionalismo "a confirmar" e não ambíguo pode ir para o app.
- Revisores conhecidos de cada região, quando houver, revisam só uma lista curta: os termos ambíguos e os "a confirmar" da sua região.

**Produtos novos no celular (MVP):**
- Produto desconhecido vira um **produto próprio da pessoa**: nome normalizado, seção e ícone da categoria. Entra no histórico e nas sugestões como qualquer outro. Fica só no celular.
- A seção é adivinhada pela palavra principal ("queijo canastra" → Frios). Se não reconhecer nenhuma palavra, vai para a seção **Outros** (seção 1.4). A pessoa pode mudar, e o app lembra (seção 1.4).
- A palavra principal é o começo do nome que o catálogo reconhece: "café da marca X" entra como Café, com o detalhe "da marca X", já em Mercearia. O que não começa com produto conhecido vai para **Outros**, sem procurar produto no meio do nome ("sabão de coco" não vai para Hortifrúti). No ícone, o produto desconhecido usa o da seção em que está; em Outros, o carrinho é o ícone genérico (2026-11-21, #49).
- Se um catálogo novo trouxer o produto, o produto próprio passa a apontar para o do catálogo, sem perder o histórico.

**Evolução do catálogo:**
- O catálogo atualizado vai **junto com a atualização do app**, sem servidor.
- Origem dos termos novos: no MVP, testes de usabilidade, avaliações na loja e comentários; na fase 2, termos desconhecidos agregados (seção 4.5, #101). Só os mais frequentes vão para revisão, pela mesma curadoria.
- **O id de um produto do catálogo nunca muda nem é reaproveitado.** Produto retirado fica marcado como antigo. Dois produtos juntados viram um só, e o id antigo aponta para o novo.

**Formato da planilha mestre (2026-11-11, #15):** CSV em `catalog/`, documentado em [catalog/README.md](../catalog/README.md). `products.csv` traz um produto por linha (seção, ordem, ícone, ativo/antigo, "substituído por"); `terms.csv` traz um sinônimo ou regionalismo por linha, com região, estado, evidência e marcação de ambíguo.

### 3.6 Compartilhamento em tempo real com a família
- Exige backend. Proposta: login **anônimo** (Firebase/Supabase) + código ou link de pareamento — sem email.
- A analisar: resolução de conflitos (duas pessoas editando), custo de infraestrutura, LGPD, o que acontece ao trocar de celular.

### 3.7 Anúncios
**Decidido (2026-11-24, #82):** a versão grátis tem anúncios; a versão completa não tem nenhum. A concorrência é grande, e "sem anúncios" ajuda a vender a versão completa. Implementação na #89.

- **Formato:** intersticial (tela cheia entre uma tela e outra), com imagem, texto e vídeo. O vídeo começa sem som (`MobileAds.setAppMuted(true)`). Rewarded e banner fora.
- **Quando aparece:**
  - ao voltar da tela de adicionar para a lista, **a cada 3 vezes**;
  - depois de editar um produto, **a cada 3 edições** (contador separado do anterior);
  - depois do **Terminei**, quando a pessoa toca **Certo** ou **Desfazer** no aviso;
  - depois de **Jogar a lista fora**, quando a pessoa toca **Certo** ou **Desfazer** no aviso.
- **Nunca:**
  - com algum produto riscado (a pessoa está comprando), em nenhum dos momentos acima;
  - quando o aviso fecha sozinho depois de 15 s (a pessoa pode já ter guardado o celular);
  - na **primeira semana** de uso.
- **Limite geral:** no máximo 1 anúncio a cada 5 minutos e 5 por dia, somando todos os momentos. Configurado no bloco de anúncio do AdMob, para ajustar sem versão nova.
- **Aviso do fim da primeira semana:** no 7º dia, na primeira vez que a pessoa abre o app sem produto riscado, uma vez só, no aviso do meio da tela: "A partir de amanhã, o app continua de graça, com alguns anúncios. Se preferir sem anúncios, tem a versão completa." · **Certo** (principal) · **Conhecer a versão completa** (abre a tela da #88). A tela da versão completa explica o mesmo.
- **Conteúdo:** classificação máxima **G** (público geral). Categorias bloqueadas, pela marca Mente Alerta (contra golpes): apostas e cassino (inclusive jogos sociais de cassino), enriquecimento rápido, empréstimos e crédito, criptomoedas, namoro, astrologia e simpatias, emagrecimento, remédios e suplementos, procedimentos estéticos, saúde sexual, política e religião. Revisar a central de revisão de anúncios do AdMob de vez em quando, mais no começo.
- **Consentimento:** UMP integrado, que só pede consentimento onde a lei exige (União Europeia, Reino Unido, alguns estados dos EUA); no Brasil não aparece. Anúncios personalizados no Brasil, com a base legal (legítimo interesse, a validar ao escrever a política) na política de privacidade, e a chave **Anúncios do meu interesse** nos Ajustes, ligada por padrão; desligada, o app pede só anúncios não personalizados. No iPhone (fase 5), entra o pedido de rastreamento da Apple (ATT).
- **Implementação (2026-11-25, #89):**
  - Se a pessoa não abrir o app no 7º dia, o aviso aparece na primeira abertura depois dele, sem produto riscado; os anúncios só começam no dia seguinte ao aviso, para o "a partir de amanhã" ser sempre verdade.
  - Conta como edição sair da tela de edição com algo mudado ou com o produto tirado da lista. Tirado da lista, o anúncio espera o aviso "Feijão saiu da lista." e só vem depois de **Certo** ou **Desfazer**, como no Terminei.
  - Os contadores voltam a zero na 3ª vez mesmo que o anúncio seja bloqueado (produto riscado, limite do AdMob): "a cada 3" ao pé da letra.
  - Abrir outra tela também fecha o aviso; nesse caso, como no aviso que some sozinho, não há anúncio.
  - O consentimento do UMP só é pedido quando os anúncios começam, nunca na primeira semana.
  - A chave **Anúncios do meu interesse** fica numa tela de **Ajustes** mínima (botão com engrenagem e nome no topo da folha, 2026-11-29, para a folha ter menos botões no fim; ícone sozinho descartado pela regra do ícone com nome), que por enquanto só aparece na versão grátis (a tela completa vem na #70). Texto de apoio: "Desligada, os anúncios continuam, mas não são escolhidos para você." · "Sua lista nunca vai para os anúncios."
  - IDs do AdMob, limite de frequência, categorias e o que muda na política: [configurar-anuncios.md](configurar-anuncios.md).
- **Riscos aceitos:** toque acidental (o "X" do anúncio é do Google, o app não controla o tamanho) e impacto na nota da loja. Acompanhar as avaliações e os números do AdMob, e ajustar frequência e limites se preciso.

### 3.8 Ordem das seções e produtos riscados
- **Ordem personalizada das seções** ("no meu mercado a padaria fica no fundo"): **decidido (2026-11-24, #79): versão completa**, fase 2, com **uma** ordem só. A ordem padrão continua grátis, e mudar a seção de um produto também (#56). A ordem **por mercado** fica para a fase 4, junto do aviso perto do mercado (3.1). Como reordenar fica para a #85.
- ~~**Mover riscados para o final da seção:** facilita ver o que falta, mas quebra a metáfora do papel. Testar com usuários na fase 0.~~ **Decidido (2026-11-22):** riscados vão para a seção "Já peguei", no fim da lista (seção 1.1).

### 3.9 Validação com usuários reais
- Testes de usabilidade com pessoas 60+ antes do lançamento (gesto de deslizar, vocabulário, tamanho de fonte, entrada por voz).
- Confirmar a legibilidade dos nomes da lista em caixa alta e do estilo quadrinhos.
- **Roteiro decidido (2026-11-22, #30):** [docs/teste-usuarios/roteiro.md](teste-usuarios/roteiro.md), com [modelo de anotação](teste-usuarios/modelo-sessao.md) por sessão.
  - Roda no **app de verdade** (APK de teste), no celular de quem conduz, com a letra no tamanho que a pessoa usa. O protótipo HTML não tem voz nem segue a letra do sistema.
  - 3 a 5 familiares 60+ que nunca viram o app, misturando idade (70+ e se possível 80+), experiência com celular, quem usa papel e quem não faz lista. Sem termo de consentimento (são da família); anotações sem nome e idade em faixa.
  - 30 a 40 min, em lugar tranquilo; uma pessoa conduz; grava a tela com áudio só se a pessoa aceitar, e apaga depois de anotar.
  - 12 tarefas contadas como situações da vida, sem as palavras do app (adicionar digitando e falando, produto repetido, editar, tirar, Ops, voltar, riscar, Terminei, jogar fora). Riscados no lugar × no fim da seção (#32) por duas imagens.
  - Por tarefa: ✅ sozinha / 🟡 com ajuda / ❌; nota final de 1 a 5 com carinhas (sem SUS). Problema em 2 ou mais pessoas é corrigido antes do lançamento.
- **Sessões (2026-11-29):** o registro da primeira sessão saiu do repositório; as decisões tiradas dela continuam nas seções 1.1 e 3.3 e no guia de linguagem. Novos testes com pessoas só acontecem quando o dono do produto pedir: até lá, nada de planejar sessão nem esperar retorno de teste.

### 3.10 Pedido de avaliação na loja
- **Decidido (2026-12-04):** de vez em quando, o app pede para a pessoa avaliar o app na Play Store.
- **Como:** aviso do próprio app, no meio da tela e no estilo dele (o mesmo do fim da primeira semana): "Está gostando do app? Sua avaliação na Play Store ajuda outras pessoas a conhecer o app." · **Avaliar o app** · **Agora não**. **Avaliar o app** abre a página do app na Play Store, onde a pessoa dá as estrelas e pode escrever um comentário. O quadro de estrelas do Google (In-App Review) foi descartado: letra e estrelas pequenas para 60+, visual fora do estilo, e o Google decide sozinho se ele aparece, sem o app saber.
- **Quando:** depois do **Terminei**, quando a pessoa toca **Certo** no aviso "Pronto!" (nunca no **Desfazer** nem quando o aviso some sozinho). Nessa vez não vem anúncio.
- **Regras:** só com **14 dias** de uso e **3 compras terminadas** (Terminei sem Desfazer; o aviso que some sozinho também conta a compra). Depois de **Agora não**, volta só passados **60 dias** e mais 3 compras; no máximo **3 vezes** no total. Depois de **Avaliar o app**, nunca mais. Vale na versão grátis e na completa. Os dias contam como os dos anúncios: no build debug, um minuto vale um dia.
- **Implementação:** regras em `RatingUseCases` (`lib/src/domain/rating_use_cases.dart`), estado nas preferências simples (chaves `rating_*`). Só no Android por enquanto; no iPhone (fase 5), trocar o texto e o endereço para a App Store.

---

## 4. Tecnologia (decidido)

### 4.1 Decisão

**Flutter (Dart), um só código para Android e iPhone.**

**Revisto em 2026-12-01:** o app saiu de Kotlin Multiplatform + Jetpack Compose para Flutter, com o layout e a usabilidade idênticos aos da versão em Kotlin (comparados por screenshot). A versão Kotlin ficou guardada na branch `backup/kmp-compose`.

**Por quê:**
- **Android e iPhone juntos, já:** a interface e a lógica são as mesmas nas duas plataformas, sem a interface em SwiftUI da fase 5.
- **Uma linguagem só:** domínio, dados e interface em Dart, com testes rápidos.
- O estilo quadrinhos (contorno grosso, sombra sólida, retícula, letra com contorno) é desenhado por nós em Flutter, sem depender de componentes nativos.

**Decisões da migração (2026-12-01):**
- **Sai:** o suporte a leitor de tela (TalkBack e VoiceOver: rótulos, ações e avisos lidos) e a leitura em voz alta pelo app. O resto da acessibilidade fica: área de toque grande, letra grande até 200%, contraste e estado nunca só por cor (§1.7).
- **Fica:** ditado de produtos pelo microfone, compartilhar a lista, colar uma lista, compra da versão completa e anúncios.
- **Banco novo:** o app Kotlin ainda não tinha pessoas usando; o banco começa do zero (não migra o do Room).

**Antes (Kotlin Multiplatform + Jetpack Compose), decidido em 2026-11 e substituído:** acesso direto ao Android e lógica compartilhada com o iPhone no módulo `shared`. Descartados na época: React Native + Expo e Flutter.

### 4.2 Arquitetura

```
shopping-list/
├── lib/
│   ├── main.dart, app.dart       # Abertura e raiz do app
│   ├── src/                      # Sem Flutter de UI: regras, dados e integrações
│   │   ├── domain/               # Item, Lista, Compra, regras de negócio e casos de uso
│   │   ├── catalog/              # Modelo do catálogo, índice e busca (embedded_catalog.g.dart é gerado)
│   │   ├── normalization/        # Acentos, plural pt-BR, sinônimos, busca aproximada, leitura do texto
│   │   ├── prediction/           # Intervalo entre compras, sugestões
│   │   ├── premium/, ads/, voice/# Interfaces da compra, dos anúncios e da voz
│   │   ├── data/                 # Banco (Drift), preferências, repositórios
│   │   ├── platform/             # Loja (in_app_purchase), AdMob e voz (speech_to_text)
│   │   └── di/                   # Provedores do Riverpod
│   ├── ui/                       # Telas (theme, components, list, add, edit, history, full_version, settings)
│   └── l10n/                     # Textos (app_pt.arb) e as classes geradas
├── tool/                         # Catálogo e ícones: validar, gerar, baixar (Dart)
├── catalog/                      # Planilha mestre e SVG dos ícones
├── assets/                       # Fontes, ícones dos botões e imagens
├── test/                         # Testes e screenshots de referência (test/ui/goldens/)
├── android/, ios/                # Projetos de cada plataforma
```

- Padrão: camadas (UI → view model → casos de uso → repositório), com estado exposto por `Notifier`/`Stream` do Riverpod.
- Integrações de plataforma (voz, anúncios, loja) atrás de interfaces em `src`, implementadas em `src/platform` e ligadas na abertura do app (`main.dart`).
- **Injeção de dependências (2026-12-01):** Riverpod (antes, Koin). Repositórios são provedores que vivem o app todo; casos de uso são montados a cada leitura (`src/di/providers.dart`). Os testes trocam os provedores por fakes. Interfaces ficam no pacote de quem usa; implementações em `data` ou `platform`.
- **Modelo de domínio (2026-11-12, #35):** o produto canônico e a seção são os tipos do catálogo (`CatalogProduct`, `CatalogSection`); o domínio guarda só o `id` deles, que é o que vai para o banco (um `id` antigo leva ao produto que o absorveu). O item da lista (`ListItem`) guarda o nome que a pessoa usou, o produto (nulo se desconhecido), a seção (no próprio item, porque a pessoa pode trocar), quantidade e detalhe opcionais e se está riscado. A compra (`Purchase`) guarda a data e uma cópia dos itens comprados. Ids de item e de compra são UUID (o "Ops, voltar" devolve o mesmo item; a sincronização da fase 3 não depende de id do banco). Quantidade em `Double` com uma das unidades do §1.2; "2 leites" é 2 unidades.
- **Idioma do código (2026-11-11, #119):** nomes em inglês (classes, funções, variáveis, parâmetros, arquivos, pastas, recursos e testes). Comentários, KDoc, commits e documentos em português; texto exibido segue o [guia de linguagem](guia-de-linguagem.md). O pacote e o applicationId continuam `br.com.mentealerta.listadecompras` (identidade do app na Play Store).
- **Traduções (2026-11-11, #120):** o MVP é só pt-BR, mas o código fica pronto para outros idiomas:
  - Todo texto exibido fica em `lib/l10n/app_pt.arb` (pt-BR, com `flutter gen-l10n`); nunca fixo no código. Outro idioma ganha um `app_<idioma>.arb`.
  - Plural com ICU (`{count, plural, one{Falta {count}} other{Faltam {count}}}`); frases com marcadores (`{name}`), nunca montadas por concatenação.
  - O que fica em `src` devolve dados (ids, números, datas), nunca frase pronta; quem monta o texto é a UI.
  - Caixa alta, datas e números seguem o idioma do aparelho, sem pt-BR fixo.
  - O que depende do idioma em `src` (plural da normalização, voz) recebe o idioma por parâmetro ou interface.
  - Catálogo: os ids são neutros; `name` e os termos são pt-BR. Outro idioma ganha arquivos próprios com os mesmos ids.
  - O [guia de linguagem](guia-de-linguagem.md) vale para o pt-BR; cada idioma novo precisa do seu guia.

### 4.3 Componentes

| Necessidade | Escolha | Observação |
|---|---|---|
| Linguagem | Dart 3 / Flutter | Um código para Android e iPhone (2026-12-01) |
| Interface | Flutter, tema próprio (`ui/theme`) | Estilo quadrinhos desenhado por nós; fontes grandes e alto contraste |
| Banco local | Drift (SQLite) + SQLite embarcado pelo pacote `sqlite3` (2026-12-01) | Mesma versão do SQLite no Android e no iPhone. Banco novo (sem migrar o do Room). Migration nunca apaga os dados da pessoa; mudou tabela, suba o `schemaVersion` e escreva a migração com teste |
| Busca e normalização | Código Dart próprio em `src/normalization` e `src/catalog` | Coluna normalizada (sem acento, singular) + sinônimos + Levenshtein. O catálogo (~1.500 itens) cabe em memória — não precisa de FTS |
| Catálogo | Código Dart gerado a partir da planilha mestre (`dart tool/generate_catalog.dart`), guardado no git (2026-12-01; antes, Kotlin gerado no build, #21) | Facilita a curadoria; processo na seção 3.5. Sem leitura de arquivo nem parse ao abrir o app. A ferramenta valida a planilha e falha se houver erro ([catalog/README.md](../catalog/README.md)); um teste confere que o código gerado está em dia |
| Preferências | `shared_preferences` | |
| Assincronia | `Future` + `Stream` (com `rxdart` para combinar fluxos) | |
| Injeção de dependências | Riverpod | Também guarda o estado das telas |
| Navegação | Sem biblioteca: as telas abrem por cima da lista, por estado | Poucas telas; o "voltar" do celular passa por um registro próprio (`BackHandler`) |
| Ícones | Microsoft Fluent Emoji Color (MIT) + complemento próprio | Detalhes na seção 4.4 |
| Voz → texto | `speech_to_text` (pt-BR; `SpeechRecognizer` no Android, Apple Speech no iPhone) | O texto reconhecido nunca vai para log |
| Texto → voz | Fora do app (2026-12-01) | |
| Notificações | Notificações locais (`flutter_local_notifications` + `workmanager`, fase 4) | Sem servidor |
| Widget | Jetpack Glance | |
| Localização (fase 4) | Google Play Services Geofencing | Depende da análise da seção 3.1 |
| Backup | Android Auto Backup | |
| Compras no app | Google Play Billing (Billing Library), direto (2026-11-24, #86) | Como no app Mente Alerta: sem serviço de terceiros (só o Google vê a compra), só o produto no Play Console, loja falsa no build debug. A lógica (guardar a compra, confirmar à loja, pendente, restaurar) fica em `src/data` atrás da interface `BillingStore` (2026-12-01: o plugin `in_app_purchase` fala com o Google Play e com a App Store). Sem servidor, a compra não é conferida fora do celular. RevenueCat descartado por ora: reavaliar na fase 3, com a assinatura do Plano Família e o servidor. Passo a passo: [configurar-compras.md](configurar-compras.md) |
| Anúncios | Google Mobile Ads (AdMob) + UMP | Intersticiais nos momentos da seção 3.7, nunca durante a compra |
| Sincronização (fase 3) | Firebase ou Supabase com autenticação anônima | A decidir na fase 3 |
| Crashes | Firebase Crashlytics + Play Console Android Vitals | Detalhes na seção 4.5 |
| Uso (analytics) | Firebase Analytics, eventos anônimos | Detalhes na seção 4.5 |

### 4.4 Ícones

**Revisto (2026-12-06): os produtos não têm mais imagem.** Conversando com vários usuários, a imagem não fazia falta, e o ícone errado confundia: produto sem ícone próprio usava o da seção, e o pão de queijo congelado aparecia com um gelo, o pão de alho com uma carne. Saiu de todas as telas: lista, **Alterar a lista**, **O que já comprei**, opções e conferência do **Adicionar**, **Você costuma comprar**, sugestão do topo e edição. As seções continuam com o ícone Fluent ao lado do nome na edição (seção atual e **Mudar de seção**). Saíram também a coluna de ícone da planilha (`icon`, `icon_fit`), os ícones próprios (`catalog/own-icons/`), a fila (`own-icons-queue.csv`), os SVG Fluent dos produtos, a página de cobertura e o gerador dela; o app fica cerca de 2,8 MB menor. Tudo fica no histórico do git. O que vem abaixo é o registro do que valia até aqui.

**Problema:** emojis padrão cobrem frutas, verduras e comida pronta, mas não os básicos brasileiros em embalagem (arroz em pacote, feijão, óleo, açúcar, farinha, café em pacote, leite de caixinha, sabão em pó, desinfetante). Para o público 60+, o ícone deve parecer o produto na prateleira — e **sempre acompanha o nome, nunca o substitui**.

**Decisão:**
1. **Base:** Microsoft Fluent Emoji, variação **Color** (SVG → VectorDrawable). Licença MIT. Cobre ~150 produtos e todas as categorias.
2. **Complemento próprio:** ~50–100 ícones no mesmo estilo para os básicos brasileiros que faltam (a variação Color é a mais fácil de imitar).
3. **Fallback:** ícone da categoria quando o produto não tem ícone próprio.
4. **Alto contraste (opcional):** usar a variação High Contrast do Fluent quando o celular estiver em modo alto contraste.
5. **Fase 0:** mapear o catálogo contra os ícones e medir a cobertura real antes de produzir o complemento.

**Primeiro levantamento (2026-11-10)** — página [prototipos/icones.html](prototipos/icones.html), com os ícones reais do [repositório oficial](https://github.com/microsoft/fluentui-emoji):
- **99 produtos** com ícone Fluent: **78 fiéis** ao produto e **21 aproximados** (ex.: arroz em tigela, café como xícara, leite como copo).
- **43 lacunas** sem ícone, que usam o ícone da categoria até ganhar ícone próprio — concentradas nos **básicos em embalagem** (óleo, açúcar, farinha, café em pacote, leite de caixinha, margarina, requeijão, sabão em pó, detergente, água sanitária) e em regionais (mandioca/aipim, chuchu, quiabo, goma de tapioca).
- Cobertura boa em hortifrúti, padaria e açougue.
- **Primeira lista do complemento próprio:** as 43 lacunas + revisar os 21 aproximados (~64 ícones, dentro da estimativa de 50–100).

**Ícones próprios da Mercearia (2026-11-22, #25):** 13 ícones em `catalog/own-icons/`, no estilo Color do Fluent e sem marca. São eles: pacote de arroz, de feijão, de açúcar, de farinha de trigo, de farinha de mandioca, de fubá e de café; óleo, azeite, vinagre, molho de tomate, achocolatado e goma de tapioca. Cobrem 28 produtos, alguns como aproximado (ex.: açúcar mascavo usa o pacote de açúcar). Arroz, feijão e café trocam a tigela, os grãos e a xícara do Fluent pelo pacote. O resto da Mercearia espera a lista por prioridade da medição de cobertura (#23).

**Ícones próprios de Frios e laticínios (2026-11-22, #26):** 9 ícones em `catalog/own-icons/`, no mesmo estilo e sem marca: caixinha de leite, pote de margarina, copo de requeijão, pote de iogurte, presunto, mortadela, linguiça, pão de queijo e queijo coalho no espeto. Cobrem 23 produtos, alguns como aproximado (ex.: apresuntado e peito de peru usam o presunto; calabresa e salsichão usam a linguiça). Linguiça e pão de queijo ficam no Açougue e na Padaria, mas entraram nesta leva. O leite troca o copo do Fluent pela caixinha, e o queijo coalho troca o queijo amarelo pelo espeto. O copo de leite continua nas bebidas de soja e vegetal.

**Ícones próprios de Limpeza e higiene (2026-11-22, #27):** 10 ícones em `catalog/own-icons/`, no mesmo estilo e sem marca: caixa de sabão em pó, frasco de detergente, galão de água sanitária, frasco de desinfetante, frasco de amaciante, rolo de papel-toalha, tubo de creme dental, desodorante em spray, absorvente e fralda. Cobrem 18 produtos, alguns como aproximado (ex.: multiuso e desengordurante usam o detergente; sabão líquido usa o amaciante; pomada usa o tubo de creme dental). A fralda aparece aberta, não no pacote, para se reconhecer em 32 px; a geriátrica é fiel e a infantil, aproximada. O papel-toalha troca o rolo do papel higiênico pelo rolo alto. O resto das duas seções espera a lista por prioridade (#23).

**Ícones próprios de Hortifrúti (2026-11-22, #28):** 10 ícones em `catalog/own-icons/`, no mesmo estilo, os primeiros da fila de prioridade 1 (`catalog/own-icons-queue.csv`): mandioca, mamão, abóbora cabotiá, chuchu, beterraba, repolho, couve-flor, quiabo, goiaba e maracujá. Cobrem 13 produtos, três como aproximado: mandioca congelada usa a mandioca, repolho roxo usa o repolho verde (a variação roxa fica para depois) e goiabada usa a goiaba, até ter a lata própria. Mamão, goiaba e maracujá aparecem abertos, para se reconhecer pela polpa; o maracujá é o amarelo, o mais comum no mercado brasileiro.

**Ícones próprios de Açougue, Mercearia e laticínios (2026-11-22, #128):** 13 ícones em `catalog/own-icons/`, no mesmo estilo e sem marca, os seguintes da fila de prioridade 1: carne moída na bandeja, fígado, miúdos de frango (coração e moela na bandeja), manta de carne-seca, caixinha de creme de leite, lata de leite em pó, bisnaga de molho, pote de tempero, caldo em tablete, lata de fermento, adoçante conta-gotas, filtro de café e caixa de aveia. Cobrem 30 produtos, 16 como aproximado: fígado de frango usa o de boi; carne de sol usa a carne-seca; creme de leite fresco, a caixinha; farinha láctea, a lata de leite em pó; tempero pronto, o caldo; fermento biológico, a lata do fermento em pó. A bisnaga tem a cor da maionese, e o pote, um tempero laranja: ketchup, mostarda e os 8 temperos ficam como aproximado até ganharem as variações de cor.

**Ícones próprios de Limpeza, Higiene e farmácia e Outros (2026-11-22, #129):** 9 ícones em `catalog/own-icons/`, no mesmo estilo e sem marca, os últimos da fila de prioridade 1: frasco de álcool, palha de aço, pano de prato dobrado, caixa de papel-alumínio com o rolo, pilha de guardanapos, dentadura, frasco de fitas de glicemia, frasco âmbar de remédio e botijão de gás. Cobrem 21 produtos, 12 como aproximado: álcool em gel usa o frasco de álcool; pano de chão, pano multiuso e flanela, o pano de prato; filme plástico e papel-manteiga, o papel-alumínio; lenço de papel, o guardanapo; soro fisiológico, água oxigenada, antisséptico e soro de reidratação, o frasco de remédio (o xarope é o fiel). Fixador e limpador de dentadura usam a própria dentadura, como aproximado. Com esta leva, a prioridade 1 da fila acaba.

**Cobertura real do catálogo v1 (2026-11-22, #23)**, página [prototipos/icones.html](prototipos/icones.html), agora gerada por `dart tool/generate_icons_page.dart` a partir de `catalog/`:
- **662 produtos ativos:** **184 com ícone fiel** (28%; 141 Fluent e 43 próprios), **239 aproximados** (36%; 213 Fluent e 26 próprios) e **239 sem ícone** (36%), que usam o ícone da seção.
- As lacunas se concentram na Mercearia (57: temperos, molhos, misturas e salgadinhos), no Hortifrúti (53, quase só frutas e legumes regionais), em Higiene e farmácia (29) e na Limpeza (26: panos, rodo e utensílios). Padaria, Açougue e Bebidas têm poucas.
- **Fila do complemento próprio:** [`catalog/own-icons-queue.csv`](../catalog/own-icons-queue.csv). Cada linha é um desenho, que pode cobrir vários produtos (ex.: um pote de tempero serve para pimenta-do-reino, colorau, cominho e outros cinco). Os 239 produtos sem ícone viram **141 desenhos**:
  - **Prioridade 1** (compra de toda semana ou todo mês, conferida com a cesta básica do DIEESE e a POF): **32 desenhos, 64 produtos**. Exemplos: mandioca, mamão, abóbora, chuchu, carne moída, creme de leite, leite em pó, pote de tempero, bisnaga de molho, adoçante, filtro de café, álcool, palha de aço, pano, papel-alumínio, dentadura, fita de glicemia, frasco de remédio, botijão de gás.
  - **Prioridade 2** (compra comum): 57 desenhos, 103 produtos.
  - **Prioridade 3** (ocasional ou regional): 52 desenhos, 72 produtos, a maioria frutas regionais.
- A prioridade é uma estimativa, sem dado de compra real; quando houver analytics, revisar.
- A fila passa da estimativa de 50–100 ícones. Fazer a prioridade 1 e depois decidir até onde ir na 2; o resto continua com o ícone da seção.
- Os 239 aproximados ficam fora da fila: a revisão deles é a #24 (abaixo).

**Revisão dos aproximados (2026-11-26, #24).** Depois das levas #25–#129, o catálogo tem **271 aproximados** (213 Fluent e 58 próprios), não mais os 21 do primeiro levantamento. Cada um caiu num de três grupos:
- **Manter (197 produtos):** o ícone mostra a mesma coisa num tipo genérico, e o nome ao lado diz qual é. Exemplos: os cortes de carne com o bife, os queijos amarelos com o queijo, as folhas e as ervas, os comprimidos, os pães e os bolos, os peixes inteiros, as rações com a cara do bicho, e os aproximados dos ícones próprios (multiuso com o detergente, apresuntado com o presunto).
- **Desenhar (32 desenhos):** o ícone mostra outra coisa, não o que se pega na prateleira (um prato, um copo, um uso), e o produto é de compra frequente. Exemplos: pão francês (era baguete), pacote de macarrão (era o prato), pacote de biscoito (era o cookie), garrafa e galão de água (era a torneira), garrafa PET de refrigerante (era o copo), frango inteiro e peito na bandeja (era a coxa), pé de alface, salsichas, queijo minas, saco de lixo, colírio, pilha-botão.
- **Variação de cor (8 desenhos):** um SVG que já existe com outra cor, de custo baixo: feijão preto, ketchup, mostarda, açúcar escuro (mascavo e demerara), pote de tempero escuro (pimenta-do-reino, cominho, canela, cravo, noz-moscada), repolho roxo, cebola roxa (recolorida do Fluent, MIT) e caixa de cereal (da caixa de aveia).
- **Na fila:** os 40 desenhos novos cobrem 71 produtos, com **17 de prioridade 1**, 20 de prioridade 2 e 3 de prioridade 3. Lentilha, grão-de-bico e gim entraram em desenhos que já estavam na fila (pacote de grãos e garrafa de cachaça). A fila passa a ter **149 desenhos** (17, 77 e 55 por prioridade), e a prioridade 1 volta a ser a próxima leva.
- Colorau e páprica ficam com o pote laranja, que já é a cor deles; feijão vermelho, branco e fradinho ficam com o pacote carioca, por serem compra rara; a bebida de soja e a vegetal seguem com o copo de leite (#26).

**Ícones próprios dos aproximados de Mercearia, Padaria, Açougue e Frios (2026-11-26, #137):** 9 ícones em `catalog/own-icons/`, no mesmo estilo e sem marca, a primeira leva da revisão dos aproximados: pãezinhos franceses, pacote de espaguete, pacote de bolacha salgada, caixinha de leite condensado, pacote de feijão preto (o pacote carioca com o grão preto), frango assado inteiro, peito de frango na bandeja, salsichas e queijo minas. Cobrem 22 produtos, 9 como aproximado: macarrão parafuso, penne e para sopa usam o pacote de espaguete; biscoito maisena, recheado, wafer e integral, o pacote de bolacha salgada; peru, o frango inteiro; filé de frango, o peito na bandeja. A fila fica com **140 desenhos** (8, 77 e 55 por prioridade).

**Ícones próprios dos aproximados de Hortifrúti, Bebidas, Limpeza e Farmácia (2026-11-26, #138):** 8 ícones em `catalog/own-icons/`, no mesmo estilo e sem marca: pé de alface, batata-doce crua, abobrinha, garrafa de água, galão de 20 L, garrafa PET de refrigerante (líquido escuro e rótulo neutro), rolo de saco de lixo e frasco de colírio. Cobrem 11 produtos, todos como exato: água e água com gás usam a garrafa de água; refrigerante, guaraná e chá gelado, a garrafa PET. Com esta leva termina a prioridade 1, e a fila fica com **132 desenhos** (0, 77 e 55 por prioridade).

**Descartados:** Noto Emoji (mesmas lacunas, estilo mais simples), OpenMoji (CC BY-SA obriga adaptações na mesma licença; estilo menos atraente), conjunto 100% próprio (custo e prazo).

### 4.5 Privacidade, métricas e coleta de dados

**Promessa ao usuário:** *"Sua lista e seu histórico nunca saem do seu celular."*
(Não dá para prometer "nenhum dado sai do celular": a versão grátis usa AdMob, que coleta dados do aparelho.)

| Camada | Quando | Como | Regras |
|---|---|---|---|
| Crashes | **Fora da primeira publicação (2026-12-01, #76)**; depois | Firebase Crashlytics + Play Console Android Vitals | Sem dados pessoais nos logs |
| Uso do app | **Fora da primeira publicação (2026-12-01, #76)**; depois | Firebase Analytics com lista fechada de eventos | Nunca nome de produto; coleta automática de ID de publicidade desligada; opção para desativar nas configurações |
| Termos desconhecidos | Fase 2 | Envio agregado, sem identificador | Só com consentimento explícito ("Ajudar a melhorar o app"); filtrar termos de saúde (remédios, etc.) |
| Anúncios (só grátis) | Fase 2 | Google Mobile Ads (AdMob) + UMP | ID de publicidade só para anúncios; personalização desligável nos Ajustes ("Anúncios do meu interesse"); nada da lista vai para o anúncio (seção 3.7). O que entra na política e no formulário: [configurar-anuncios.md](configurar-anuncios.md) (#89) |
| Conteúdo da lista / histórico | Nunca | — | — |

**Eventos iniciais do analytics (lista fechada):**
- `item_adicionado { origem: voz | digitado | sugestao | colado }`
- `item_riscado`, `ops_voltar`
- `terminei { qtd_itens }`, `lista_jogada_fora`
- `sugestao_exibida`, `sugestao_aceita`
- `lista_compartilhada`

**Obrigações:**
- Política de privacidade publicada (exigência da Play Store). **Feito em 2026-12-01 (#75):** texto em [politica-de-privacidade.md](politica-de-privacidade.md); página gerada por `dart tool/generate_privacy_page.dart` em `hosting/privacidade/` e publicada no **Firebase Hosting** (projeto `lista-de-compras-mente-alerta`, conta da Josianni; `firebase deploy --only hosting`): https://lista-de-compras-mente-alerta.web.app/privacidade/, como a do Mente Alerta; link no app em **Ajustes** (**Política de privacidade**). Responsável e contato iguais aos do Mente Alerta. Base legal dos anúncios personalizados (legítimo interesse) ainda a validar.
- Formulário de Segurança dos Dados da Play Store preenchido conforme as camadas acima. **Decidido (2026-12-01, #76):** declara-se só o que o app faz hoje (AdMob, voz e compras da loja; sem Firebase até ele entrar no app) e o cadastro é atualizado quando algo novo for ligado. Respostas campo a campo, textos da ficha e capturas em [ficha-play-store.md](ficha-play-store.md).
- Informar que o reconhecimento de voz pode enviar áudio ao Google quando o modo offline não estiver disponível (desde 2026-11-22, só quando o app cai no serviço padrão; ver 3.3). É a única exceção à promessa (o app em si nunca envia a lista). O aviso aparece antes do primeiro uso, junto da explicação do microfone (seção 3.3, 2026-11-21, #29).
- Nomes de produtos podem revelar saúde (dado sensível pela LGPD) — por isso o conteúdo da lista nunca é enviado.

### 4.6 Qualidade e testes

| Tipo | Ferramenta | O que cobre |
|---|---|---|
| Unitários | `flutter_test` | Normalização, busca, previsão, regras da lista e dados (SQLite em memória) |
| Interface | `flutter_test` (widget tests) | Fluxos: adicionar, riscar, Terminei, jogar fora, voltar |
| Screenshots | Golden tests (`matchesGoldenFile`) | Cada tela com fonte do sistema em 100%, 150% e 200%, claro e escuro; referências em `test/ui/goldens/`. Gravar: `flutter test --update-goldens test/ui` |
| Acessibilidade | Área de toque mínima, contraste, escala de fonte até 200% e estado nunca só por cor | Sem leitor de tela (2026-12-01) |
| Estilo/estática | `flutter analyze` (`flutter_lints` + regras extras em `analysis_options.yaml`) | Sem baseline: aviso se corrige no código |
| CI | GitHub Actions | Catálogo em dia, análise, testes e build a cada push |

### 4.7 Plataforma

- **minSdk 26 (Android 8.0):** cobre a grande maioria dos aparelhos em uso, inclusive celulares mais antigos comuns nesse público.
- **targetSdk:** sempre a versão mais recente exigida pela Play Store.
- **iOS (2026-12-01):** o mesmo código do Android; iOS 17 ou mais novo (bundle id `br.com.mentealerta.listadecompras`). Falta o que é só do iPhone: receber lista pelo "Compartilhar" do WhatsApp (precisa de uma extensão de compartilhamento) e a conta da App Store para testar a compra.

### 4.8 Identidade visual

Decidida em 2026-11-10 a partir do protótipo [prototipos/cores-destaque.html](prototipos/cores-destaque.html).

| Elemento | Decisão |
|---|---|
| Estilo | **Quadrinhos:** contornos pretos grossos, sombras sólidas deslocadas, fundo com retícula (pontinhos) discreta. Os contornos também deixam botões e áreas de toque bem visíveis |
| Fundo | Papel creme (sem branco puro) |
| Texto | Tinta quase preta (`#141414`); riscado em cinza (`#66625A`) |
| Cor de destaque | **Verde-folha `#2E6B3A`** — única cor de destaque (topo, botões principais, marca de riscado). Descartadas: laranja-tijolo `#A8431F`, azul-caneta `#1F4E9C` |
| Fontes | **Bangers** só no logo, títulos de seção e botões principais; **Lexend Deca** (negrito) na lista e textos, com espaçamento entre letras um pouco maior (+0,04em) — feita para leitura fácil. Escolhida em 2026-11-10 no protótipo [prototipos/espacamento-letras.html](prototipos/espacamento-letras.html); descartadas Comic Neue, Atkinson Hyperlegible e Lexend Exa ([prototipos/fonte-lista.html](prototipos/fonte-lista.html)) |
| Caixa alta | Liberada em **textos curtos** — logo, títulos, botões, rótulos, avisos de poucas palavras e **nomes da lista** (como no protótipo) — para manter a cara de quadrinhos; o app não tem textos longos. Legibilidade a confirmar na fase 0 (ver 3.9). Texto escrito em caixa normal e maiúsculas aplicadas pelo estilo, para o TalkBack ler direito. Decidido em 2026-11-10 (#2) |
| Tamanho | Nome do produto ~28sp, linhas ≥ 72dp, botões principais ~88dp |
| Linha do produto | Marca de riscar → nome (a imagem do produto no fim da linha saiu em 2026-12-06, §4.4); quantidade só se informada, em letra menor. Ícones grandes, sempre ao lado do texto e nunca por cima dele. Nome com muitas palavras **quebra a linha** (sem cortar com reticências); a linha cresce em altura |
| Item riscado | Traço grosso por cima + texto cinza + marca preenchida com ✓ (estado nunca só por cor) |
| Logo | "Lista de Compras" em Bangers, branco com contorno preto, com "Mente Alerta" pequeno acima. **Na lista vazia (2026-11-23):** a arte do ícone do app (cantos arredondados, contorno e sombra de quadrinhos) e "Mente Alerta" em verde-folha logo acima do título **Lista de Compras** |
| Ícone do app | Arte da família Mente Alerta: casal 60+ com carrinho e prancheta de lista ([identidade/icone-original.png](identidade/icone-original.png)). **Decidido (2026-11-22, #10):** a arte inteira vale também no celular, sem versão simplificada. Ícone adaptativo com fundo azul-petróleo `#02979F` e a arte na área visível (72 de 108dp): no círculo, rostos, prancheta e carrinho ficam inteiros. Os cantos brancos da arte foram pintados com a cor da borda; na Play Store vai [identidade/icone-play-store.png](identidade/icone-play-store.png) (512 px, quadrado cheio). Sem versão de uma cor (ícone temático do Android 13+): a ilustração não vira silhueta, e o celular mostra o ícone colorido. Se no teste com pessoas 60+ o ícone não for reconhecido a 48 px, volta a ideia da versão simplificada ([prototipos/icone-tamanhos.html](prototipos/icone-tamanhos.html)). O logo fica para outra issue |
| Tela de abertura | **Decidido (2026-11-26, #74):** só o ícone do app no círculo azul-petróleo, sobre o fundo do app (creme no claro, escuro no escuro), sem texto; igual do Android 8 ao 16 (biblioteca `core-splashscreen`). Fica até a lista carregar, para não aparecer o fundo vazio. Conferência nos formatos de launcher: [prototipos/icone-launchers.html](prototipos/icone-launchers.html) |
| Modo escuro | Segue o sistema. **Paleta "papel invertido" (2026-11-26, #9)**, escolhida no protótipo [prototipos/modo-escuro.html](prototipos/modo-escuro.html): fundo quase preto quente `#14120F`, papel carvão `#26231E`, tinta creme `#F4EBD3` no texto **e nos contornos**, sombras sólidas em preto `#000000` (mais escuras que o fundo: dão profundidade sem efeito de brilho), riscado `#A9A291`, divisória `#433E35`, verde-folha clareado `#7CC08A` com texto `#141414` por cima (botões, topo e marca de riscado; o verde segue como única cor de destaque). "<" do "Voltar" na cor do botão. Retícula com pontinhos claros bem discretos. Contraste: todo texto ≥ 6:1, contornos ≥ 13:1. Os ícones do catálogo ficam legíveis no papel escuro, sem plaquinha. Descartadas: sombras creme (parecem brilho e cansam no escuro) e contornos em verde (o verde perde o papel de destaque). **Grátis (2026-11-24, #79):** modo escuro e a escolha manual de claro ou escuro nos Ajustes nunca são da versão completa |

---

## 5. Grátis × Premium

**Regra:** tudo que é essencial para fazer a lista e usar no mercado, e toda a acessibilidade, é grátis. O premium vende **conforto, família e inteligência extra**. Na interface, o premium se chama **Versão completa** ([guia de linguagem](guia-de-linguagem.md)).

Revisada em 2026-11-24 (#79), à luz do MVP. A tabela diz o que **vai ser** grátis ou pago; o que já está pronto se acompanha no board.

| Funcionalidade | Grátis | Versão completa |
|---|:---:|:---:|
| Lista única, por seção na ordem do mercado | ✅ | ✅ |
| Adicionar digitando, falando e por sugestão | ✅ | ✅ |
| Nomes do jeito da pessoa: sinônimos, regionalismos, busca aproximada | ✅ | ✅ |
| Riscar, Terminei, Desfazer | ✅ | ✅ |
| Alterar a lista: quantidade, detalhe, Tirar da lista, Jogar a lista fora | ✅ | ✅ |
| Mudar a seção de um produto (o app lembra) | ✅ | ✅ |
| Letras grandes, alto contraste, tela que não apaga durante a compra | ✅ | ✅ |
| Modo escuro (segue o celular ou escolhido nos Ajustes) | ✅ | ✅ |
| Mandar a lista e Colar a lista (WhatsApp), com a conferência "Lista recebida" | ✅ | ✅ |
| Backup automático (Android Auto Backup) | ✅ | ✅ |
| O que já comprei (últimos 30 dias) | ✅ | ✅ |
| Sugestões dentro do app: "Está faltando?" e "Você costuma comprar" | ✅ | ✅ |
| **Sem anúncios** | — | ✅ |
| O que já comprei sem limite de tempo | — | ✅ |
| Lembretes fora do app (lista grande, produto atrasado) | — | ✅ |
| "Os de sempre" (pôr os produtos fixos na lista com um toque) | — | ✅ |
| Atalho na tela do celular (widget) | — | ✅ |
| Ordem das seções do meu mercado | — | ✅ |
| Temas decorativos: cores e estilos de papel | — | ✅ |
| "Quanto gastei" e estatísticas de gastos | — | ✅ |
| Aviso ao chegar perto do mercado (fase 4) | — | ✅ |
| Lista compartilhada em tempo real com a família (fase 3) | — | Plano Família |

**Fronteiras decididas (2026-11-24, #79):**
- **Sugestões:** o grátis sugere **dentro do app**, quando a pessoa abre, e ela põe **um a um**. A versão completa avisa **fora do app** (notificação) e tem a **lista fixa da pessoa**, que entra toda de uma vez. As sugestões do grátis usam o **histórico inteiro**, não só os 30 dias que a tela mostra: a inteligência básica não piora para quem não paga.
- **Histórico:** as compras antigas ficam no celular (e no backup); quem compra a versão completa vê tudo na hora. Feito em 2026-11-25 (#90): na versão grátis, quando há compras de mais de 30 dias, o fim de "O que já comprei" diz que elas continuam guardadas, com o botão **Conhecer a versão completa**; sem compras antigas, nada de recado. Na versão completa, o botão "O que já comprei" aparece com qualquer compra.
- **Temas:** todos com contraste de pelo menos 4,5:1, os mesmos tamanhos e o estado nunca só por cor. Tema **mais fácil de ler** que o padrão vai para o grátis: a versão completa vende enfeite, nunca legibilidade.
- **Atalho na tela do celular:** sem versão grátis (o ícone do app já abre direto na lista). O app oferece um botão que põe o atalho sozinho, sem a pessoa procurar o widget (#97).
- **Ordem das seções:** uma ordem personalizada; a ordem por mercado fica para a fase 4 (seções 3.1 e 3.8).
- **Quanto gastei:** o app só pede o valor a quem tem a versão completa; o Terminei do grátis fica simples como é (#84).
- **Anúncios:** a versão grátis tem intersticiais em momentos de pausa, nunca durante a compra; a versão completa não tem nenhum (2026-11-24, #82, seção 3.7).

### Modelo de cobrança (híbrido)

| Produto | Tipo | Fase | Quem paga | O que libera |
|---|---|---|---|---|
| **Premium para sempre** (na interface: **Versão completa**) | Compra única | 2 | O próprio usuário | Tudo da coluna Versão completa, de hoje e do futuro, exceto a lista compartilhada |
| **Plano Família** | Assinatura (mensal/anual) | 3 | Filho/neto | Lista compartilhada em tempo real + versão completa liberada em todos os celulares pareados |

**Por quê:**
- O público 60+ desconfia de assinatura; sem backend não há custo recorrente que a justifique.
- A sincronização (fase 3) gera custo recorrente — a assinatura entra junto com ela, voltada a quem a aceita melhor (filhos/netos).
- O Google Play não permite presentear compras dentro do app; o "Dar de presente" só fica viável com celulares pareados (Plano Família).
- Quem comprou a versão completa mantém tudo o que comprou e ganha o que entrar nela depois, menos o que precisa de servidor (família) — "para sempre" tem que ser para sempre (2026-11-24, #79).
- "Premium para sempre" é o nome interno; no Play Console, o produto é `versao_completa` (compra única, não consumível; 2026-11-24, #86). O nome do Plano Família na interface, e como falar da cobrança mensal sem "assinar", fica para a fase 3.
- Meios de pagamento no Google Play Brasil a confirmar (Pix, operadora, vale-presente) — relevantes para quem não tem cartão.

**Ideias de comercialização:**
- "Dar de presente" via Plano Família: filhos/netos pagam e liberam a versão completa dos pais.
- Anúncios só na versão grátis, nos momentos de pausa e nunca durante a compra (seção 3.7, #82). Na primeira semana, sem anúncio; no 7º dia, um aviso diz que o app continua de graça, com anúncios.

---

## 6. Fases sugeridas

| Fase | Escopo |
|---|---|
| **0 — Fundação** | Decidir stack, montar catálogo inicial e ícones, protótipo navegável, teste com 3–5 pessoas 60+ |
| **1 — MVP Android (grátis)** | Seção 1 completa, publicação na Play Store |
| **2 — Monetização** | Anúncios + versão completa (sem anúncios, histórico completo, lembretes, atalho na tela do celular, "Os de sempre", ordem das seções) |
| **3 — Família** | Backend com login anônimo, lista compartilhada em tempo real |
| **4 — Localização** | Aviso perto do mercado (após análise da seção 3.1) |
| **5 — iPhone** | Publicação na App Store |

## Ajustes de 2026-12-01 (uso no tablet)

- **Enviar:** a mensagem termina com "Mente Alerta - Lista de Compras" e o link da Play Store (`lib/src/core/app_links.dart`). **Rever o link ao terminar o teste fechado** (e pôr o da App Store). Ao colar uma lista, o app ignora essas duas linhas.
- **Teste da versão completa:** botão "Testar a versão completa" (14 dias, uma vez) e build de teste fechado com compra simulada; ver [configurar-compras.md](configurar-compras.md).
- **Ajustes:** tamanho da letra (Pequeno 75%, Normal 100%, Grande 125%, Muito grande 150% sobre o do sistema, máximo 200% no total) e cor do app (verde, laranja ou azul, do protótipo `cores-destaque.html`), **grátis**: decisão desta data, as cores ficam fora da lista de temas pagos por enquanto. "Anúncios do meu interesse" virou Ligado/Desligado, com o texto em trechos, e some com a versão completa.
- **O que já comprei:** subtítulo "Toque no + para voltar para a lista."; o botão é só o **+** e, com o produto já na lista, só o ✓ (exceção à regra "ícone com nome", como a lixeira de "Adicionados").
- **Lixeira** de "Jogar a lista fora" e "Tirar da lista" no mesmo estilo de traço dos outros ícones (era o cesto colorido).
- **Terminei:** aviso em blocos ("Pronto!", "Ficaram N na lista", "para a próxima vez."), sem o número de produtos comprados.
- **Botões leves** (Alterar a lista, O que já comprei, Versão completa): menos espaço dentro e nome em letra minúscula.
