# Publicação da 0.0.5 do Jujutsu RPG — material pronto (só leitura, nada publicado)

Documento preparado em 2026-12-07 ~18:49. **Nada foi publicado, nenhuma release criada, nenhum arquivo do GitHub editado.** Este documento é só o material para o agente principal publicar pelo navegador, logado como sugyua.

---

## 1. Build que passou — conferido de forma independente

- Run **#8 (`47908540297`)**, workflow `native-ios.yml`, merge **4c36d97** ("Merge pull request #3", PR #3), na main.
- Página do run conferida em 2026-12-07 18:49 -03: **Status Success**, total **12m34s**, job `test-and-build` **2m30s**, todos os passos verdes.
- Artefatos (2):
  - `JujutsuRPG-iOS-0.0.5-unsigned` — **21,9 MB**, digest `sha256:e937c79d6cfa2acac0d3a7c05909e15a9d89aa80e459cbd85a42d05379e71aac`
  - `JujutsuRPG-iOS-build-logs` — 3,77 KB
- ⚠️ **O digest `e937c79d…` é do ZIP do artefato, NÃO do IPA.** Na 0.0.4 o ZIP tinha 22.920.475 bytes e o IPA dentro tinha 23.001.092 bytes, com SHA256 diferente (`cc6f123a…`). **Não confunda os dois:** o tamanho e o SHA256 que vão para a release e para a loja são os do IPA extraído, conferidos contra o `SHA256SUMS.txt` de dentro do ZIP.
- Tag `jujutsu-rpg-v0.0.5` **não existe** ainda (conferido: 404 em 2026-12-07 18:49). Nenhuma release 0.0.5 criada.
- Não há IPA 0.0.5 local: `~/workspace/jujutsu-rpg-0.0.4/` só tem o IPA da 0.0.4 (23.001.092 bytes). O download do artefato exige login — `gh` não está logado aqui e a API pública não lista artefatos sem autenticação. Por isso o download é pelo navegador.

## 2. Como a 0.0.4 foi publicada (para replicar igual)

Fonte: release `jujutsu-rpg-v0.0.4` e `PUBLICACAO-0.0.4-PRONTA.md`.

- Release criada manualmente pelo navegador (não existe `publish-jujutsu-004.yml` nem `publish-jujutsu-005.yml` no repo).
- Tag: `jujutsu-rpg-v0.0.4`, título `Jujutsu RPG 0.0.4 — mapas, chefes, missões, feitiços, som e cross-save`, **prerelease, `--latest=false`**, alvo commit `3886472`.
- Arquivos: `JujutsuRPG-iOS-0.0.4-unsigned.ipa` (23.001.092 bytes, SHA256 `cc6f123aa7293065c748181270f9146052d99a1b5e0eb77ad4fb5e66573d6311`) + `SHA256SUMS.txt` (117 bytes).
- Loja: 0.0.4 no topo, 0.0.3 abaixo, 0.0.2 removida, outros apps intactos. Link cru do IPA conferido de forma independente (200, 23.001.092 bytes, mesmo SHA256).
- Lição da 0.0.4: o navegador **não aceita enviar um arquivo que ele mesmo baixou** — é preciso extrair o ZIP localmente e **conceder o IPA exato do workspace** à tarefa do navegador para ele subir à release.

## 3. Entrada atual do Jujutsu RPG na loja (source.json, repo `sugyua/sugyua-store`)

Conferida em 2026-12-07 18:49 (raw da main):

- Jujutsu RPG **0.0.4, build 4, size 23001092**, SHA256 `cc6f123aa7293065c748181270f9146052d99a1b5e0eb77ad4fb5e66573d6311`, downloadURL `https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.4/JujutsuRPG-iOS-0.0.4-unsigned.ipa`
- Abaixo dela: **0.0.3, build 3, size 22940376** (esta sai quando a 0.0.5 entrar — a loja só guarda 2 versões).
- Outros apps no mesmo arquivo (conferido agora, **não mexer**): Card Collector **0.1.5**, Destinia **0.5.7.42**, CompanionStudio **0.2.1**.

## 4. Entrada NOVA da 0.0.5 para a source.json (pronta para colar)

**`size` e `sha256` estão como A PREENCHER — não inventar: só preencher depois de baixar e extrair o IPA.**

### 4a. Novo item no topo do array `versions` (antes do item 0.0.4)

```json
{
  "version": "0.0.5",
  "buildVersion": "5",
  "size": 0,
  "minOSVersion": "16.0",
  "downloadURL": "https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.5/JujutsuRPG-iOS-0.0.5-unsigned.ipa",
  "localizedDescription": "Gráficos melhorados: pixel art completa com 13 sprites e barra de vida fora do sprite.",
  "date": "2026-12-07",
  "sha256": "A PREENCHER"
}
```

### 4b. Campos de nível do app que mudam (o resto fica igual)

| Campo | Valor novo |
|---|---|
| `version` | `"0.0.5"` |
| `versionDate` | `"2026-12-07"` |
| `versionDescription` | `"Gráficos melhorados: pixel art completa com 13 sprites e barra de vida fora do sprite."` |
| `downloadURL` | `"https://github.com/sugyua/jujutsu-rpg/releases/download/jujutsu-rpg-v0.0.5/JujutsuRPG-iOS-0.0.5-unsigned.ipa"` |
| `size` | **A PREENCHER** (tamanho real em bytes do IPA extraído) |

### 4c. O que fica igual / o que sai

- `name`, `bundleIdentifier` (`br.sugyua.jujutsurpg`), `developerName`, `subtitle`, `localizedDescription`, `iconURL`, `tintColor`, `appPermissions` — sem mudança.
- O item **0.0.4 fica abaixo do 0.0.5** no array `versions`, intacto.
- **O item 0.0.3 sai** (a loja só guarda 2 versões do Jujutsu RPG).
- Card Collector, Destinia e CompanionStudio ficam intactos.

## 5. Passo a passo exato para publicar (ordem certa)

### Passo 1 — Baixar o IPA UMA vez (navegador, logado como sugyua)

1. Abrir https://github.com/sugyua/jujutsu-rpg/actions/runs/47908540297 e baixar **uma vez** o artefato `JujutsuRPG-iOS-0.0.5-unsigned` (ZIP, ~21,9 MB, digest `e937c79d…`).
2. **Não baixar de novo.** Extrair o ZIP localmente em `~/workspace/jujutsu-rpg-0.0.4/` — deve conter `JujutsuRPG-iOS-0.0.5-unsigned.ipa` + `SHA256SUMS.txt`.
3. Validar o IPA igual ao workflow da 0.0.3: ZIP íntegro, 1 `Payload/*.app/Info.plist`, `CFBundleIdentifier` = `br.sugyua.jujutsurpg`, `CFBundleShortVersionString` = `0.0.5`, `CFBundleVersion` = `5`, executável Mach-O arm64, `*UsageDescription` não vazias.
4. Anotar o tamanho real em bytes (`stat -c %s`) e o SHA256 do IPA, e conferir com o `SHA256SUMS.txt` de dentro do ZIP. **São esses valores que vão para a release e para a source.json — não o digest do ZIP.**

### Passo 2 — Criar a release `jujutsu-rpg-v0.0.5`

Só se a tag ainda não existir. Com os arquivos **concedidos do workspace** (o navegador não sobe arquivo que ele mesmo baixou):

```bash
gh release create jujutsu-rpg-v0.0.5 JujutsuRPG-iOS-0.0.5-unsigned.ipa SHA256SUMS.txt \
  --repo sugyua/jujutsu-rpg \
  --target 4c36d970fe48d0e44d877a95d7180f8bd3e3ae89 \
  --title 'Jujutsu RPG 0.0.5 — gráficos melhorados' \
  --notes 'Pixel art completa: 13 sprites originais 48x48 (herói, 6 inimigos, 2 chefões, 4 NPCs) e barra de vida fora do sprite. IPA sem assinatura; teste físico pendente.' \
  --prerelease --latest=false
```

### Passo 3 — Editar a `source.json` no repo `sugyua/sugyua-store`

1. No app **Jujutsu RPG**, inserir o item da seção 4a no **topo** do array `versions`, com `size` e `sha256` reais.
2. Atualizar os 5 campos da seção 4b.
3. Remover o item **0.0.3** do array `versions` (manter só 0.0.5 + 0.0.4).
4. Não tocar em nada fora do app Jujutsu RPG.
5. Conferir que o JSON continua válido (`python3 -m json.tool source.json > /dev/null`).
6. Commit na `main` do `sugyua-store`.

### Passo 4 — Verificação final (lista de verificação)

- [ ] Release `jujutsu-rpg-v0.0.5` existe em https://github.com/sugyua/jujutsu-rpg/releases/tag/jujutsu-rpg-v0.0.5
- [ ] Release é **Pre-release** (`prerelease: true`) e **não** é a latest (`--latest=false`)
- [ ] Título: `Jujutsu RPG 0.0.5 — gráficos melhorados`
- [ ] 2 arquivos na release: `JujutsuRPG-iOS-0.0.5-unsigned.ipa` + `SHA256SUMS.txt`
- [ ] Link cru do IPA devolve **HTTP 200** e o tamanho bate com o `size` da source.json
- [ ] SHA256 do IPA baixado = SHA256 do `SHA256SUMS.txt` da release
- [ ] `source.json`: app Jujutsu RPG com **0.0.5 no topo** e **0.0.4 abaixo** (0.0.3 removido)
- [ ] `source.json`: campos de nível do app apontando para a 0.0.5
- [ ] `source.json`: **outros apps intactos** (Card Collector 0.1.5, Destinia 0.5.7.42, CompanionStudio 0.2.1)
- [ ] `source.json` é JSON válido

## 6. Referências

- Build 0.0.5 que passou: run #8 (`47908540297`), merge 4c36d97, artefato `JujutsuRPG-iOS-0.0.5-unsigned`, válido até ~21/12/2026 (prazo do artefato; baixar logo)
- Release 0.0.4: https://github.com/sugyua/jujutsu-rpg/releases/tag/jujutsu-rpg-v0.0.4
- Loja: `sugyua/sugyua-store` → `source.json`
- Detalhes da 0.0.5 local: `~/workspace/jujutsu-rpg-0.0.4/RELATORIO-0.0.4.md` e `CHANGELOG.md`
