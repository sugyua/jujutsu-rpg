# Publicação da 0.0.4 do Jujutsu RPG — material pronto (só leitura, nada publicado)

Documento preparado em 2026-12-07 ~16:00. **Nada foi publicado, nenhuma release criada, nenhum arquivo do GitHub editado.** Este documento é só o material para quando o Marcio (ou o agente com aprovação) for publicar.

---

## 1. Como a 0.0.3 foi publicada (para replicar igual)

Fonte: workflow `.github/workflows/publish-jujutsu-003.yml` (repo `sugyua/jujutsu-rpg`, HEAD `3886472`) + release pública conferida na API do GitHub em 2026-12-07.

- **Workflow:** `publish-jujutsu-003.yml` — dispara por `workflow_dispatch` ou push na `main` que toque o próprio arquivo. Permissões: `actions: read`, `contents: write`.
- **Origem do IPA:** baixa o artefato `JujutsuRPG-iOS-0.0.3-unsigned` do run `47241502253` (`actions/download-artifact@v4`), procura o `*.ipa` dentro e copia para `publish/JujutsuRPG-iOS-0.0.3-unsigned.ipa`.
- **Validação antes de publicar (dentro do workflow):** ZIP íntegro; existe 1 `Payload/*.app/Info.plist`; `CFBundleIdentifier` = `br.sugyua.jujutsurpg`; `CFBundleShortVersionString` = `0.0.3`; `CFBundleVersion` = `3`; executável Mach-O arm64 (`0x100000c`); toda chave `*UsageDescription` com texto não vazio.
- **SHA256SUMS.txt:** gerado com `(cd publish && sha256sum *.ipa > SHA256SUMS.txt)`.
- **Release criada por `gh release create`:**
  - Tag: `jujutsu-rpg-v0.0.3`
  - Título: `Jujutsu RPG 0.0.3 — controles`
  - Notas: `Protótipo nativo, controles multitouch e controle físico. IPA sem assinatura; teste físico pendente.`
  - Flags: `--prerelease --latest=false`
  - Alvo (target): commit `290b5631f2c359b9f938118374745d25e8609506`
  - Arquivos: `publish/JujutsuRPG-iOS-0.0.3-unsigned.ipa` + `publish/SHA256SUMS.txt`
  - Só cria se a tag ainda não existir (`if ! gh release view "$TAG" ...`).
- **Verificação dentro do workflow:** baixa o IPA de volta pelo link cru da release (`https://github.com/$GITHUB_REPOSITORY/releases/download/$TAG/...`) e compara byte a byte com `cmp`.
- **Release 0.0.3 conferida (API pública):**
  - id `468579068`, `prerelease: true`, `draft: false`, publicada em `2026-12-04T01:48:03Z` por `github-actions[bot]`.
  - Arquivo 1: `JujutsuRPG-iOS-0.0.3-unsigned.ipa`, 22.940.376 bytes, SHA256 `8650668f787221af900a6c4d7bb7e78fa3a403d26b3c924adb5ede715e4e49ea`, 6 downloads.
  - Arquivo 2: `SHA256SUMS.txt`, 100 bytes, SHA256 `18cc145d8eae418e28a8518a3afa1ac957259393f503b3911e5fdf0267d0e8b3`, 1 download.
  - URL da release: https://github.com/sugyua/jujutsu-rpg/releases/tag/jujutsu-rpg-v0.0.3

### Diferença para a 0.0.4 — atenção

- **Não existe workflow `publish-jujutsu-004.yml`** no repo (conferido em 2026-12-07: a pasta `.github/workflows/` só tem `audit-ios-permissions.yml`, `fix-published-ios-privacy.yml`, `native-ios.yml`, `native-windows.yml` e `publish-jujutsu-003.yml`).
- O build 0.0.4 que passou foi o run **#7 (`47895313892`)** do workflow `native-ios.yml`, artefato `JujutsuRPG-iOS-0.0.4-unsigned` (~22,9 MB, válido até 21/12/2026).
- Ou seja, para a 0.0.4 há duas opções (escolher uma na hora de publicar):
  - **Opção A (recomendada, igual à 0.0.3):** criar `publish-jujutsu-004.yml` copiando o `publish-jujutsu-003.yml` e trocando `0.0.3 → 0.0.4`, `3 → 4`, `run-id: '47241502253' → '47895313892'`, tag `jujutsu-rpg-v0.0.4`, título e notas novos, e `--target` para o commit da main (`3886472cabdf5dc50dccc0be8f2782f8f71cce75`, merge do PR #2). Depois rodar o workflow por `workflow_dispatch`.
  - **Opção B (manual):** baixar o artefato do run #7, validar o IPA (mesmos testes do workflow), gerar `SHA256SUMS.txt` e criar a release com `gh release create` com os mesmos parâmetros da 0.0.3 (ver passo a passo abaixo).

---

## 2. Entrada atual do Jujutsu RPG na loja (source.json, repo `sugyua/sugyua-store`)

Arquivo inteiro lido em 2026-12-07 (SHA `729b6bfb486d9947228cf250564da7016b36ba38`). A loja guarda **só 2 versões** do Jujutsu RPG (0.0.3 e 0.0.2). Outros apps na mesma `source.json`: Card Collector (0.1.4 no topo), Destinia (0.5.7.41 no topo) e CompanionStudio (0.2.1 no topo) — **não mexer neles**.

Entrada completa atual (copiada exatamente como está no arquivo):

```json
{
  "name": "Jujutsu RPG",
  "bundleIdentifier": "br.sugyua.jujutsurpg",
  "developerName": "Sugyua",
  "subtitle": "Action RPG — protótipo",
  "localizedDescription": "Protótipo de fã não oficial, com arena, combate, progressão e gráficos provisórios. Teste de instalação e controle no iPhone.",
  "iconURL": "https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.2/icon.png",
  "tintColor": "#9B7DE5",
  "versions": [
    {
      "version": "0.0.3",
      "buildVersion": "3",
      "size": 22940376,
      "minOSVersion": "16.0",
      "downloadURL": "https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.3/JujutsuRPG-iOS-0.0.3-unsigned.ipa",
      "localizedDescription": "Controles multitouch, joystick virtual, ataques, esquiva, habilidades, itens e suporte a controle físico.",
      "date": "2026-12-03"
    },
    {
      "version": "0.0.2",
      "buildVersion": "2",
      "date": "2026-12-03T23:56:52Z",
      "localizedDescription": "Correção de privacidade: removidas as três permissões vazias não utilizadas do IPA nativo.",
      "downloadURL": "https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.2/JujutsuRPG-iOS-0.0.2-unsigned.ipa",
      "size": 22905855,
      "minOSVersion": "16.0"
    }
  ],
  "version": "0.0.3",
  "versionDate": "2026-12-03",
  "versionDescription": "Controles multitouch, joystick virtual, ataques, esquiva, habilidades, itens e suporte a controle físico.",
  "downloadURL": "https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.3/JujutsuRPG-iOS-0.0.3-unsigned.ipa",
  "size": 22940376,
  "appPermissions": {
    "entitlements": [],
    "privacy": []
  }
}
```

---

## 3. Entrada NOVA da 0.0.4 para a source.json (pronta para colar)

Igual à 0.0.3, só com os campos da 0.0.4. **`size` e SHA256 estão como A PREENCHER — não inventar: só preencher depois de baixar o IPA da release.**

### 3a. Novo item no topo do array `versions` (antes do item 0.0.3)

```json
{
  "version": "0.0.4",
  "buildVersion": "4",
  "size": 0,
  "minOSVersion": "16.0",
  "downloadURL": "https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.4/JujutsuRPG-iOS-0.0.4-unsigned.ipa",
  "localizedDescription": "Limpeza do repositório e correção da exportação iOS: Card Collector removido do repo, versão alinhada em build 4 e falha silenciosa da exportação corrigida.",
  "date": "2026-12-07"
}
```

> ⚠️ Trocar `"size": 0` pelo tamanho real em bytes do IPA baixado, e conferir com o SHA256 do `SHA256SUMS.txt` da release antes de publicar a loja.

### 3b. Campos de nível do app que mudam (o resto fica igual)

| Campo | Valor novo |
|---|---|
| `version` | `"0.0.4"` |
| `versionDate` | `"2026-12-07"` |
| `versionDescription` | `"Limpeza do repositório e correção da exportação iOS: Card Collector removido do repo, versão alinhada em build 4 e falha silenciosa da exportação corrigida."` |
| `downloadURL` | `"https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.4/JujutsuRPG-iOS-0.0.4-unsigned.ipa"` |
| `size` | **A PREENCHER** (tamanho real em bytes do IPA) |

### 3c. O que fica igual

- `name`, `bundleIdentifier` (`br.sugyua.jujutsurpg`), `developerName`, `subtitle`, `localizedDescription`, `iconURL` (continua apontando para a release v0.0.2), `tintColor`, `appPermissions` — sem mudança.
- O item **0.0.3 fica abaixo do 0.0.4** no array `versions`, intacto.
- **O item 0.0.2 sai** (a loja só guarda 2 versões do Jujutsu RPG — mesmo padrão da 0.0.3, que manteve 0.0.3 + 0.0.2).

---

## 4. Passo a passo exato para publicar (ordem certa)

### Passo 1 — Criar a release v0.0.4 no repo `sugyua/jujutsu-rpg`

Escolher a Opção A ou B da seção 1. Se for a **Opção B (manual)**:

1. Baixar o artefato `JujutsuRPG-iOS-0.0.4-unsigned` do run #7 (`47895313892`) do workflow `native-ios.yml` e extrair o IPA.
2. Validar o IPA igual ao workflow da 0.0.3: ZIP íntegro, 1 `Payload/*.app/Info.plist`, `CFBundleIdentifier` = `br.sugyua.jujutsurpg`, `CFBundleShortVersionString` = `0.0.4`, `CFBundleVersion` = `4`, executável Mach-O arm64, `*UsageDescription` não vazias.
3. Renomear para `JujutsuRPG-iOS-0.0.4-unsigned.ipa` e gerar o checksum:
   ```bash
   sha256sum JujutsuRPG-iOS-0.0.4-unsigned.ipa > SHA256SUMS.txt
   ```
4. Anotar o tamanho em bytes (`stat -c %s JujutsuRPG-iOS-0.0.4-unsigned.ipa`) e o SHA256 — **são os valores que vão para a source.json**.
5. Criar a release (só se a tag `jujutsu-rpg-v0.0.4` ainda não existir):
   ```bash
   gh release create jujutsu-rpg-v0.0.4 JujutsuRPG-iOS-0.0.4-unsigned.ipa SHA256SUMS.txt \
     --repo sugyua/jujutsu-rpg \
     --target 3886472cabdf5dc50dccc0be8f2782f8f71cce75 \
     --title 'Jujutsu RPG 0.0.4 — limpeza e correção da exportação' \
     --notes 'Limpeza do repositório (Card Collector removido) e correção da exportação iOS. IPA sem assinatura; teste físico pendente.' \
     --prerelease --latest=false
   ```
6. Verificar o download de volta:
   ```bash
   curl -fsSL --retry 4 "https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.4/JujutsuRPG-iOS-0.0.4-unsigned.ipa" -o verified.ipa
   cmp JujutsuRPG-iOS-0.0.4-unsigned.ipa verified.ipa
   ```

### Passo 2 — Editar a `source.json` no repo `sugyua/sugyua-store`

1. No app **Jujutsu RPG** (primeiro da lista `apps`), inserir o item da seção 3a no **topo** do array `versions`.
2. Atualizar os 5 campos da seção 3b (`version`, `versionDate`, `versionDescription`, `downloadURL`, `size` com o valor real).
3. Remover o item **0.0.2** do array `versions` (manter só 0.0.4 + 0.0.3).
4. Não tocar em nada fora do app Jujutsu RPG: Card Collector, Destinia e CompanionStudio ficam intactos.
5. Conferir que o JSON continua válido (ex.: `python3 -m json.tool source.json > /dev/null`).
6. Commit na `main` do `sugyua-store` (mesma forma das publicações anteriores: commit direto com a `source.json` atualizada).

### Passo 3 — Verificação final (lista de verificação)

- [ ] Release `jujutsu-rpg-v0.0.4` existe em https://github.com/sugyua/jujutsu-rpg/releases/tag/jujutsu-rpg-v0.0.4
- [ ] Release é **Pre-release** (`prerelease: true`) e **não** é a latest (`--latest=false`)
- [ ] Título: `Jujutsu RPG 0.0.4 — limpeza e correção da exportação`
- [ ] 2 arquivos na release: `JujutsuRPG-iOS-0.0.4-unsigned.ipa` + `SHA256SUMS.txt`
- [ ] Link cru do IPA devolve **HTTP 200** e o tamanho bate com o `size` da source.json:
  `https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.4/JujutsuRPG-iOS-0.0.4-unsigned.ipa`
- [ ] SHA256 do IPA baixado = SHA256 do `SHA256SUMS.txt` da release
- [ ] `source.json`: app Jujutsu RPG com **0.0.4 no topo** e **0.0.3 abaixo** (0.0.2 removido)
- [ ] `source.json`: campos de nível do app (`version`, `versionDate`, `versionDescription`, `downloadURL`, `size`) apontando para a 0.0.4
- [ ] `source.json`: **outros apps intactos** (Card Collector 0.1.4, Destinia 0.5.7.41, CompanionStudio 0.2.1 no topo de cada um)
- [ ] `source.json` é JSON válido

---

## 5. Referências

- Workflow da 0.0.3: `sugyua/jujutsu-rpg` → `.github/workflows/publish-jujutsu-003.yml` (HEAD `3886472`)
- Release 0.0.3: https://github.com/sugyua/jujutsu-rpg/releases/tag/jujutsu-rpg-v0.0.3 (id `468579068`)
- Loja: `sugyua/sugyua-store` → `source.json` (SHA `729b6bfb486d9947228cf250564da7016b36ba38`)
- Build 0.0.4 que passou: run #7 (`47895313892`), artefato `JujutsuRPG-iOS-0.0.4-unsigned`, válido até 21/12/2026
- Detalhes da 0.0.4 local: `~/workspace/jujutsu-rpg-0.0.4/RELATORIO-0.0.4.md` e `CHANGELOG.md`
