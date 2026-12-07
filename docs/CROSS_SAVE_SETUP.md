# Cross-save — como configurar (Google Cloud + OAuth)

Passo a passo para ligar o cross-save de verdade. Sem estes passos, o
jogo funciona só com o save local e o cross-save fica desligado.

> **Regra de ouro: NENHUMA credencial entra no repositório.**
> Client ID, client secret e tokens ficam FORA do repo, no arquivo
> `cloud_save_config.json` (que nunca é commitado). Neste documento só
> há placeholders como `SEU_CLIENT_ID_AQUI`. Se uma credencial real
> vazar para o GitHub, revogue-a no Google Cloud e crie outra.

## 1. Criar o projeto no Google Cloud

1. Abra <https://console.cloud.google.com/> e faça login com a conta
   Google do projeto.
2. Crie um projeto novo (ex.: `jujutsu-rpg-cross-save`).
3. No menu, vá em **APIs e serviços → Biblioteca**.
4. Procure **Google Drive API** e clique em **Ativar**.

## 2. Configurar a tela de consentimento OAuth

1. Em **APIs e serviços → Tela de consentimento OAuth**, clique em
   **Começar**.
2. Nome do aplicativo: `Jujutsu RPG` (o jogador vê este nome).
3. Tipo de usuário: **Externo** (qualquer conta Google pode usar).
4. Em **Escopos**, adicione só o escopo mínimo:
   `https://www.googleapis.com/auth/drive.appdata`
   (só a pasta privada do aplicativo — o jogo não enxerga os arquivos
   do Drive do jogador).
5. Adicione a sua conta Google como **usuário de teste** enquanto o
   aplicativo estiver em modo de teste.
6. Salve. (Publicar o aplicativo é um passo posterior, só quando for
   distribuir para outras pessoas.)

## 3. Criar o cliente OAuth para PC (desktop)

1. Em **APIs e serviços → Credenciais**, clique em
   **Criar credenciais → ID do cliente OAuth**.
2. Tipo de aplicativo: **Aplicativo para computador**.
3. Nome: `Jujutsu RPG — PC`.
4. Anote o **ID do cliente** e o **segredo do cliente** que aparecerem.
   O segredo é opcional no fluxo PKCE, mas guarde-o mesmo assim.

## 4. Criar o cliente OAuth para iOS

1. Em **Credenciais**, clique novamente em
   **Criar credenciais → ID do cliente OAuth**.
2. Tipo de aplicativo: **iOS**.
3. Nome: `Jujutsu RPG — iOS`.
4. **ID do pacote (bundle ID):** o mesmo do projeto Godot/iOS
   (ex.: `com.sugyua.jujutsurpg` — confirme no `project.godot` e no
   Xcode antes de criar).
5. Anote o **ID do cliente iOS** e o **ID do cliente invertido**
   (o "reversed client ID", algo como
   `com.googleusercontent.apps.SEUNUMERO`). O ID invertido vai no
   `Info.plist` do app iOS quando o SDK do Google for integrado.

> O login no iOS usa o SDK nativo do Google (Google Sign-In) através
> de um plugin Godot. Esse plugin ainda não existe neste projeto —
> o `cloud_save.gd` já tem a função `set_tokens()` pronta para
> receber os tokens do SDK quando ele existir.

## 5. Colocar as credenciais FORA do repositório

1. Na pasta do projeto (ao lado do `project.godot`), crie o arquivo
   `cloud_save_config.json` com este conteúdo — trocando os
   placeholders pelos valores reais anotados nos passos 3 e 4:

```json
{
  "client_id": "SEU_CLIENT_ID_AQUI",
  "client_secret": "SEU_CLIENT_SECRET_AQUI",
  "ios_client_id": "SEU_CLIENT_ID_IOS_AQUI"
}
```

2. **Nunca commite este arquivo.** Adicione no `.gitignore` do
   repositório (se ainda não estiver lá):

```
cloud_save_config.json
```

3. Confira antes de cada commit: `git status` não pode mostrar o
   `cloud_save_config.json`. Se aparecer, não commite — e se já
   tiver commitado por engano, revogue as credenciais no Google
   Cloud e crie outras.

4. Para testar no iPhone: o mesmo arquivo precisa estar presente na
   exportação iOS (ele é lido de `res://`). Ele viaja dentro do IPA
   de teste — por isso o IPA de teste nunca deve ser distribuído
   para outras pessoas. Na versão final, o ideal é embutir o
   client ID via variável de build, não num arquivo solto.

## 6. Testar

1. Rode o jogo no PC com o `cloud_save_config.json` no lugar.
2. Faça login no Google (o navegador abre sozinho).
3. Jogue um pouco e feche o jogo.
4. Confira no Google Cloud (ou pelo jogo) que o arquivo
   `jujutsu-save-v1.json` foi criado na `appDataFolder`.
5. Abra o jogo no iPhone com a mesma conta Google e veja se o
   progresso aparece.
6. Teste os casos de `CROSS_SAVE.md`: jogar offline e sincronizar
   depois, conflito (jogar offline nos dois aparelhos), falha de
   rede, troca de conta e restauração.

## Se uma credencial vazar

1. No Google Cloud, em **Credenciais**, exclua o cliente OAuth
   vazado.
2. Crie um cliente novo e atualize o `cloud_save_config.json`
   (fora do repo).
3. Avise quem usa o jogo para fazer login novamente.

## Links oficiais

- Pasta privada do aplicativo (appDataFolder):
  <https://developers.google.com/workspace/drive/api/guides/appdata>
- OAuth para aplicativos instalados (desktop, PKCE):
  <https://developers.google.com/identity/protocols/oauth2/native-app>
- Login do Google no iOS:
  <https://developers.google.com/identity/sign-in/ios/api-access>
- Exportação iOS no Godot:
  <https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html>
