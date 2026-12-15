# JUJ-10 — Export presets documentados e sem segredos (2026-12-15)

Aceite da tarefa: doc reproduzível de build iOS/Android/PC e nenhum
certificado/chave no repositório. Este documento é o roteiro; a trava
automática é `tools/check_export_presets.py`, que roda no job `lint` do
`.github/workflows/validar.yml` a cada PR e push na `main`.

## Estado atual dos presets (`export_presets.cfg`)

| Preset | Plataforma | Saída | Assinatura |
|---|---|---|---|
| `Windows Desktop` | Windows x86_64, PCK embutido | `builds/windows/JujutsuRPG.exe` | `codesign/enable=false` |
| `iOS` | iOS arm64, iOS mínimo 16.0, só projeto Xcode (`export_project_only=true`) | `builds/ios/JujutsuRPG.ipa` (na prática gera `JujutsuRPG.xcodeproj`) | identidades vazias; IPA final **não assinado** |
| — | **Android: não existe preset** (ver seção própria) | — | — |

Detalhes que importam:

- Os dois presets excluem `tests/*` da exportação e usam
  `script_export_mode=2` (scripts compilados).
- iOS: `application/bundle_identifier="br.sugyua.jujutsurpg"`,
  `application/short_version="0.0.5"`, `application/version="5"` —
  coerentes com `config/version="0.0.5"` do `project.godot` (a trava
  confere isso). **Não trocar o bundle identifier**: é a identidade do
  app e dos saves no aparelho.
- iOS: `application/app_store_team_id="0000000000"` é **placeholder**,
  não é um Team ID real. Ele só precisa ser não-vazio para o Godot não
  recusar a exportação; a compilação no CI desliga a assinatura
  (`CODE_SIGNING_ALLOWED=NO`, `DEVELOPMENT_TEAM=""`). Assinar de verdade
  é passo manual no Mac/PC do Marcio com a conta dele — o Team ID real
  não é segredo, mas também não precisa entrar no repo.
- O ícone iOS (`res://ios-test-icon.png`) é gerado pelo workflow antes
  de exportar e está no `.gitignore`; num clone limpo ele não existe até
  o workflow (ou você) gerá-lo.

## Pré-requisitos comuns

1. **Godot 4.4.1, editor padrão (sem .NET)** — versão fixada no
   `project.godot` e nos workflows. Templates de exportação precisam
   ser exatamente da mesma versão.
2. Templates: no editor, **Editor → Manage Export Templates → Download
   and Install**, ou baixe `Godot_v4.4.1-stable_export_templates.tpz` de
   `https://github.com/godotengine/godot-builds/releases/download/4.4.1-stable/`
   e instale pelo mesmo menu. Os workflows fazem isso na mão (extraem o
   `.tpz` para `export_templates/4.4.1.stable/`).
3. Importar o projeto uma vez antes de exportar:
   `godot --headless --path . --editor --import --quit`

## Build PC (Windows)

Roteiro idêntico ao `.github/workflows/native-windows.yml` (manual,
`workflow_dispatch`, roda em Ubuntu e faz cross-export):

```sh
mkdir -p builds/windows
godot --headless --path . --export-release "Windows Desktop" builds/windows/JujutsuRPG.exe
test -s builds/windows/JujutsuRPG.exe
```

O `.exe` sai com o PCK embutido (`embed_pck=true`), sem assinatura de
código — o Windows SmartScreen pode avisar na primeira execução. Isso é
esperado enquanto não houver certificado de code signing (que, se um
dia existir, fica fora do repo: ver "Segredos").

## Build iOS (IPA não assinado)

Roteiro idêntico ao `.github/workflows/native-ios.yml` (push na `main`
com paths de código, ou manual; runner `macos-15` com Xcode):

1. Gerar `ios-test-icon.png` (1024×1024) na raiz — o workflow gera um
   ícone provisório em Python; localmente, qualquer PNG 1024×1024 com
   esse nome serve.
2. Conferir o pré-flight: `textures/vram_compression/import_etc2_astc=true`
   no `project.godot` (sem isso o Godot 4.4.1 falha **em silêncio** na
   exportação iOS — run 46883054864), bundle identifier e versão no
   preset, ícone presente, templates instalados.
3. Exportar o projeto Xcode:
   `godot --headless --path . --export-release iOS builds/ios/JujutsuRPG.ipa`
   (com `export_project_only=true`, o resultado é
   `builds/ios/JujutsuRPG.xcodeproj`, não um IPA).
4. Compilar sem assinatura e empacotar o IPA:
   `xcodebuild -project builds/ios/JujutsuRPG.xcodeproj -target JujutsuRPG -configuration Release -sdk iphoneos -arch arm64 CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" DEVELOPMENT_TEAM="" build`,
   depois zipar `Payload/JujutsuRPG.app` como
   `JujutsuRPG-iOS-<versão>-unsigned.ipa` + `SHA256SUMS.txt`.

O IPA não assinado serve para a loja própria/assinatura pessoal do
Marcio (ver `docs/IOS_TEST.md` e o checklist físico). Publicar na App
Store exigiria conta Apple Developer, certificado e provisioning
profile — nada disso entra no repositório.

## Android (não configurado — como criar quando for a hora)

Hoje **não há preset Android nem workflow Android**: o jogo é
Windows + iPhone, e criar o preset sem testar num aparelho geraria
configuração morta. Quando o Marcio quiser Android, o caminho é:

1. Instalar OpenJDK 17 e o Android SDK (platform-tools, build-tools,
   platform android-34+ e NDK conforme a doc do Godot 4.4) e apontar os
   caminhos em **Editor Settings → Export → Android** (configuração da
   máquina, não do repo).
2. No editor: **Project → Export → Add → Android**, nome `Android`,
   package `br.sugyua.jujutsurpg` (mesma identidade do iOS), versão
   igual à do `project.godot`. Isso grava o preset no
   `export_presets.cfg` — esse arquivo pode e deve ser versionado.
3. Keystore: gerar **fora** do repositório (ex.:
   `keytool -genkeypair -v -keystore ~/jujutsu-release.keystore -alias jujutsu -keyalg RSA -keysize 2048 -validity 10000`)
   e guardar cópia de segurança fora do PC — perder a keystore de
   release impede atualizar o app na Play Store. Senhas e caminhos que
   o editor pedir vão para `.godot/export_credentials.cfg` (ignorado
   pelo git); no CI, usar as variáveis
   `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`,
   `GODOT_ANDROID_KEYSTORE_RELEASE_USER` e
   `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` vindas de secrets do
   GitHub Actions.
4. Exportar: `godot --headless --path . --export-release Android builds/android/JujutsuRPG.apk`
   (ou `.aab` para a Play Store, conforme o preset).
5. Rodar `python3 tools/check_export_presets.py` — a trava passa a
   cobrir o preset novo automaticamente (ela reprova qualquer campo de
   senha/keystore preenchido no arquivo versionado).

## Segredos: auditoria de 2026-12-15

- Árvore da `main` (77 entradas): **nenhum** arquivo de certificado,
  chave, keystore, provisioning profile ou `.env`. Os únicos binários
  são os PNGs de `art/`.
- `export_presets.cfg`: nenhuma senha, caminho de keystore ou
  identidade de assinatura preenchidos (conferido pela trava).
- Workflows: nenhum segredo literal; só referências a
  `${{ secrets.* }}`/`${{ github.token }}` nos workflows de publicação.
- No Godot 4, opções confidenciais de exportação (senhas, chave de
  criptografia do PCK) vivem em `.godot/export_credentials.cfg`, que
  **não** pode ser versionado. O `.gitignore` já ignora `/.godot/`
  inteiro; nesta tarefa ganhou também `*.key`, `*.cer` e
  `export_credentials.cfg` explícitos, somando aos que já existiam
  (`*.keystore`, `*.jks`, `*.p12`, `*.pem`, `*.mobileprovision`,
  `*.provisionprofile`, `.env`, `.env.*`, `credentials*.json`).
- Limite da auditoria: nomes de arquivo e campos conhecidos do preset;
  não é um scanner de conteúdo do histórico inteiro. Se um segredo um
  dia vazar num commit, apagar o arquivo não basta — é preciso revogar
  o segredo e reescrever o histórico (decisão do Marcio, fora do ciclo
  automático).

## Ao subir a versão do jogo

Atualizar juntos, senão a trava ou o pré-flight reprovam:

1. `project.godot` → `config/version`
2. `export_presets.cfg` → `application/short_version` e
   `application/version` (número do build, sempre crescente)
3. Workflows `native-ios.yml`/`publish-*.yml` têm a versão escrita em
   nomes de artefato e checagens (`0.0.5`) — conferir com
   `grep -rn "0\.0\.5" .github/` antes de publicar.
