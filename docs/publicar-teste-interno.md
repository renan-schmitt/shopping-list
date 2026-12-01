# Publicar no teste interno (Play Console)

Primeira publicação do MVP grátis ([plano §6](plano-implementacao.md#6-fases-sugeridas), #78). Versão do app: `version` em `pubspec.yaml` (`nome+código`).

## Versão

- **Nome** (`0.1.0`): o que a pessoa vê. Sobe a cada versão nova.
- **Código** (`+1`): sobe **1 a cada envio** ao Play Console, mesmo que o nome fique igual. A loja recusa código repetido.

## Chave de upload (uma vez)

Guarde o arquivo **fora do repositório** e faça backup. Não compartilhe as senhas.

```sh
mkdir -p ~/chaves
keytool -genkey -v -keystore ~/chaves/lista-de-compras-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Crie `android/key.properties` (já está no `.gitignore`):

```properties
storePassword=<senha do keystore>
keyPassword=<senha da chave>
keyAlias=upload
storeFile=/Users/<você>/chaves/lista-de-compras-upload.jks
```

Sem esse arquivo, o build de release assina com a chave de debug (serve só para testar, nunca para publicar). Com o Play App Signing o Google guarda a chave final; perdendo a de upload, dá para pedir a troca no Play Console.

## Antes de gerar o build

- [ ] IDs reais do AdMob: `admob.appId` já está em `android/gradle.properties` e o `ADMOB_INTERSTITIAL_ID` vai no comando abaixo ([configurar-anuncios.md](configurar-anuncios.md)). Sem eles o app usa os de teste: **não publicar assim**.
- [ ] Produto da versão completa criado: [configurar-compras.md](configurar-compras.md)
- [ ] Política de privacidade publicada e ficha da loja preenchida ([ficha-play-store.md](ficha-play-store.md))
- [ ] Formulário de Segurança dos Dados e classificação de conteúdo
- [ ] Link da Play Store em `lib/src/core/app_links.dart` conferido
- [ ] `flutter analyze` e `flutter test` sem erro
- [ ] Código da versão maior que o do último envio

## Gerar e conferir

```sh
flutter build appbundle --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-8379664365815841/4041519373
```

O arquivo sai em `build/app/outputs/bundle/release/app-release.aab`. Para ver com que chave foi assinado:

```sh
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

O R8 está ligado no release. Teste o release num aparelho (`flutter run --release`): abrir, adicionar produto, terminar, Ajustes. Crash só no release costuma ser regra faltando em `android/app/proguard-rules.pro`.

## No Play Console

1. **Criar o app** (nome, idioma português, grátis) e aceitar o **Play App Signing** no primeiro envio.
2. **Testar e lançar → Teste interno → Criar versão**, subir o `.aab`, escrever as notas em português.
3. **Testadores:** criar uma lista de e-mails (até 100) e salvar.
4. Revisar e iniciar o lançamento; copiar o **link de participação** e abrir no celular de cada testador.
5. Conferir que o app instala e abre pelo link.
