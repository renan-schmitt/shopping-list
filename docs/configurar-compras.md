# Configurar a compra da versão completa

Compra única **"Premium para sempre"** (na interface: **Versão completa**), direto pela loja do celular (Google Play Billing no Android e StoreKit no iPhone, pelo plugin `in_app_purchase`) ([plano §4.3](plano-implementacao.md#43-componentes) e [§5](plano-implementacao.md#5-grátis--premium)). Não há servidor nem serviço de terceiros: só o produto no Play Console.

## Como o código funciona

- `lib/src/premium/billing_store.dart`: a interface da loja; `premium_repository.dart` diz se a pessoa tem a versão completa.
- `lib/src/data/store_premium_repository.dart`: guarda a compra nas preferências (funciona sem internet), confirma cada compra à loja (sem isso o Google devolve o dinheiro em 3 dias), libera o pagamento pendente (Pix, boleto) só quando a loja confirma e restaura em silêncio quando o app abre.
- `lib/src/platform/in_app_billing_store.dart`: a loja de verdade, usada no build **release**.
- `lib/src/platform/debug_billing_store.dart`: loja falsa do build **debug**. Comprar libera na hora; limpar os dados do app volta para a versão grátis.

## No Play Console (uma vez)

1. Enviar um build **release** assinado para a faixa de **teste interno** (o Play Console só deixa criar produtos depois de um app com a permissão de cobrança, que vem da Billing Library).
2. **Monetizar com o Play → Produtos → Produtos únicos → Criar produto:**
   - ID do produto: `versao_completa` (não muda depois de criado; é o `fullVersionProductId` do código)
   - Nome: "Versão completa"; descrição curta, seguindo o [guia de linguagem](guia-de-linguagem.md)
   - Opção de compra: **comprar**, não consumível; preço do item 3 da [seção 2 do plano](plano-implementacao.md#2-pontos-em-aberto) (enquanto não decidido, um preço provisório; pode mudar depois)
   - Ativar o produto
3. **Configuração → Teste de licença:** pôr as contas Google de quem vai testar e deixar a resposta como `RESPOND_NORMALLY`.
4. Na faixa de teste interno, pôr as mesmas contas como testadores e abrir o link de participação no celular.

## Testar em sandbox

Com a conta de teste no celular e o app instalado pela Play Store (faixa de teste interno):

| Teste | Como | Esperado |
|---|---|---|
| Comprar | "Comprar a versão completa" → cartão de teste "sempre aprovado" | Versão completa liberada na hora |
| Cancelar | Fechar a janela do Google Play | Continua a versão grátis, sem mensagem de erro |
| Pagamento pendente | Cartão de teste "aprovado com atraso" | Não libera; libera sozinha quando o pagamento cai (alguns minutos) |
| Pendente recusado | Cartão de teste "recusado com atraso" | Continua a versão grátis |
| Restaurar | Desinstalar, instalar de novo e tocar "Já comprei" (ou só abrir o app) | Versão completa de volta |
| Sem internet | Modo avião depois de comprar e abrir o app | Continua liberada |
| Reembolso | Play Console → Pedidos → reembolsar (com "remover direito") e abrir o app | Volta para a versão grátis |
| Confirmação | Play Console → Pedidos, depois de 5 min | Pedido sem reembolso automático (compra confirmada) |

As compras de teste não são cobradas. Na sandbox, o reembolso automático por falta de confirmação acontece em minutos, não em 3 dias: é o que mostra se a confirmação funciona.

## Teste da versão completa (2026-12-01)

- **Teste grátis para quem usa:** na tela "Versão completa", **Testar a versão completa** libera tudo por 14 dias, uma vez só; depois volta para a grátis (a compra continua disponível durante e depois do teste). Os dias vêm de `--dart-define=TRIAL_DAYS=N` no build (padrão 14). No debug, cada minuto conta como um dia. Código: `lib/src/premium/full_version_trial.dart` e `lib/src/data/preferences_full_version_trial.dart`.
- **Teste fechado (Play Console, 14 dias):** compilar com `--dart-define=FAKE_BILLING=true` (ex.: `flutter build appbundle --dart-define=FAKE_BILLING=true`). O release usa a loja falsa do debug: "Comprar a versão completa" libera na hora, sem pagar, como no Mente Alerta. **Nunca enviar esse build para produção**; o build de produção é feito sem o `FAKE_BILLING`.
