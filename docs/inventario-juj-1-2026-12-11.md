# JUJ-1 — Inventário e estado real do jujutsu-rpg (2026-12-11)

Relatório de inventário (só leitura; nenhum código alterado). Evidência:
clone da `main` em 2026-12-11 (`ec2ef46`, 2026-12-08), árvore e arquivos
lidos diretamente; issues/PRs conferidos via API. Itens não verificados
estão marcados **[a confirmar]**.

## Resumo

Protótipo jogável de action RPG 2D em **Godot 4.4.1 / GDScript**, versão
**0.0.5** no código, iPhone prioritário e Windows secundário. O repositório
já é bem documentado (18 arquivos `.md`) e já tem CI de build/teste — o
backlog partia de detalhes "[a confirmar]" que este inventário resolve:
**JUJ-3 (CI headless) e JUJ-7 (.gitignore) já existem em grande parte**;
JUJ-5 (aviso de fan game) já está no topo do README; JUJ-6 (duplicação do
Card Collector) foi resolvida no código na 0.0.4, restando só as releases
antigas. O gargalo real continua sendo: **0.0.5 sem build publicado nem
teste físico no iPhone** (segundo o próprio README).

## Repositório

- Público, GDScript, descrição presente, sem licença (nenhum `LICENSE` na
  árvore — verificado). Criado em 2026-12-02 (primeiro commit); último push
  na `main`: 2026-12-08 (`ec2ef46`, só docs).
- 80 commits na `main`, 60 arquivos versionados. Tamanho: árvore de
  trabalho 312.370 bytes (~305 KiB); pack git 226,5 KiB. (A auditoria
  citava 286 KB — mesma ordem de grandeza, diferença de método/data.)
- Issues abertas: **0**. PRs abertos: **0** (conferidos via API em
  2026-12-11). Histórico de PRs existe (ex.: PR #3, merge da 0.0.5).
- Branches remotas: `main`, `update/0.0.4`, `update/0.0.4-fix`,
  `update/0.0.5` (as três de 2026-12-07, já mergeadas na prática — limpeza
  é decisão do Marcio, não feita aqui).
- Tags: `jujutsu-rpg-v0.0.1` … `v0.0.5` e `card-collector-v0.0.1/v0.0.2`
  (7 tags). Se cada tag tem release com IPA anexado: **[a confirmar]** via
  página de releases — o README/CONTINUAR afirmam IPA publicado até a
  0.0.4 (23.001.092 bytes) e **nenhum IPA da 0.0.5**.

## Godot / projeto (de `project.godot`)

- `config_version=5`, `config/features=PackedStringArray("4.4", "GL Compatibility")`
  → projeto Godot **4.4**; README e workflows fixam o editor **4.4.1**
  (padrão, sem .NET).
- Nome `Jujutsu RPG`, `config/version="0.0.5"` (alinhado com `VERSION`,
  preset iOS e README).
- **Cena principal:** `res://scenes/arena.tscn`.
- **Autoloads: nenhum** (sem seção `[autoload]`). Sem InputMap no
  `project.godot` — os controles são registrados em código
  (`scripts/controls.gd`).
- Display: viewport 640×360, override 1280×720, stretch `canvas_items`,
  aspect `keep`. Rendering: GL Compatibility no PC, Mobile/Metal no iOS,
  `import_etc2_astc=true` (linha cuja ausência quebrava o export iOS —
  causa raiz documentada no `CONTINUAR.md`).
- Sem ícone configurado no `project.godot`; o preset iOS referencia
  `res://ios-test-icon.png`, gerado pelo workflow antes da exportação
  (não versionado).

## Estrutura

| Pasta | Conteúdo | Tamanho |
|---|---|---|
| `scripts/` | 12 GDScript, ~2.936 linhas | 114.344 B |
| `docs/` | 9 docs (arte, cross-save, iOS test, mapas/missões…) | 42.435 B |
| `.github/workflows/` | 6 workflows | 23.193 B |
| `tests/` | 2 testes headless (183 linhas) | 8.661 B |
| `tools/` | `make_sprites.py` (gerador da pixel art) | 9.985 B |
| `art/` | 13 PNGs 48×48 | 5.044 B |
| `scenes/` | 3 cenas `.tscn` de 6 linhas cada | 504 B |

- Cenas: `arena.tscn` (TrainingGround), `map_city.tscn` (RuinedCity),
  `map_forest.tscn` (CursedForest) — as três são só um `Node2D` com
  `scripts/arena.gd`; o jogo é praticamente todo desenhado/montado em
  código. Maiores scripts: `arena.gd` (932 linhas), `cloud_save.gd`
  (848), `spells.gd` (226), `audio.gd` (206).
- Raiz ainda tem muitos docs de processo da 0.0.4/0.0.5
  (`RELATORIO-0.0.4.md` 41.682 B — maior arquivo do repo —,
  `PUBLICACAO-0.0.4-PRONTA.md`, `PUBLICACAO-0.0.5-PRONTA.md`,
  `CHECKLIST-IPA-0.0.4.md`, `CONTINUAR.md`, `GAME_DESIGN.md`,
  `CHANGELOG.md`, `AGENTS.md`).
- `source.json`: fonte SideStore/AltStore, 1 app listado — mas ainda na
  **versão 0.0.1** (versionDate 2026-12-03), ou seja, defasada em relação
  às releases 0.0.3/0.0.4 citadas no README. **[a confirmar]** se a loja
  real usa esta fonte ou outra (a Sugyua Store é outro repo, fora de
  escopo).
- `.gitignore` já existe e é adequado: `/.godot/`, `/builds/`, `/export/`,
  `*.ipa`, `*.pck`, `*.exe`, `*.keystore`, `*.p12`, `*.mobileprovision`,
  `.env`, `credentials*.json`. Nenhum `.import` versionado (o Godot os
  regenera no import; o CI importa headless antes de testar/exportar).
- Nenhum arquivo `.env`/credencial/certificado versionado (varredura por
  nome de arquivo). `cloud_save.gd` referencia endpoints públicos do
  Google (accounts/oauth2/www.googleapis.com) — client ID/segredo não
  auditados nesta tarefa (só existência; JUJ-10 cobre isso).

## Assets e IP

- `art/`: 13 sprites PNG 48×48 RGBA (herói `yuji.png`, 6 inimigos,
  2 chefões, 4 NPCs: aoi, gojo, nanami, takuma), 331–504 B cada,
  **gerados por `tools/make_sprites.py`** (pixel art desenhada com
  retângulos, Python+PIL). `docs/ARTE.md` declara arte 100% original,
  nada extraído de anime/jogo. Áudio idem: `scripts/audio.gd` sintetiza
  tudo em código (desligado por padrão, nunca ouvido em aparelho segundo
  o próprio arquivo).
- Ressalva: `make_sprites.py` cita backup em `tools/backup-0.0.4-art/`
  ("não apagar"), mas essa pasta **não existe** na árvore atual.
- IP de terceiros: nomes/personagens de Jujutsu Kaisen (Yuji Itadori,
  Gojo, Nanami…) e inspiração declarada em Destinia, em repo público sem
  licença. O README já traz o aviso no topo: "Projeto de fã, não
  oficial. Não contém APK, biblioteca ARM, sprites ou áudio extraídos
  dos jogos/anime." — ou seja, a metade "aviso" do JUJ-5 está feita;
  falta a proposta de licença (decisão do Marcio) e o `THIRD_PARTY.md`
  do JUJ-4 (a origem já está documentada em `docs/ARTE.md`, falta
  consolidar).

## CI e testes

Seis workflows, todos com Godot 4.4.1 fixado quando aplicável:

- `native-ios.yml` — push na `main` com paths de código
  (`project.godot`, `art/**`, `scenes/**`, `scripts/**`, `tests/**`,
  `export_presets.cfg`, o próprio workflow) + manual. macOS-15: import
  headless, `tests/test_rpg.gd`, smoke `--quit-after 120`, export iOS e
  tentativa de IPA unsigned. **Mudança só em docs não dispara** (foi o
  caso deste PR).
- `native-windows.yml` — só manual (`workflow_dispatch`). Ubuntu: import,
  `test_rpg.gd`, smoke headless, export Windows.
- `publish-jujutsu-ios.yml` / `publish-jujutsu-003.yml` — publicação de
  release a partir de artefato de run fixo; disparam em push só se o
  próprio arquivo mudar, ou manual. `contents: write`.
- `audit-ios-permissions.yml` / `fix-published-ios-privacy.yml` —
  auditoria/correção de metadados de privacidade do IPA publicado;
  mesmo gatilho restrito.
- Testes: `tests/test_rpg.gd` (progressão, loot, economia, save/backup)
  roda nos dois workflows de build; `tests/test_spells_audio.gd`
  (feitiços/som, 67 checks) **não roda em nenhum workflow** — só manual
  (`godot --headless -s tests/test_spells_audio.gd`, conforme
  `docs/FEITICOS-SOM.md`).
- Último status verde/vermelho dos runs: **[a confirmar]** (não consultado
  via API nesta tarefa; o README afirma build 0.0.4 verde no run #7 e
  0.0.5 ainda sem build — mas a 0.0.5 entrou na `main` em 2026-12-07 com
  paths de código, então algum run de `native-ios.yml` deve existir).

## Exports

`export_presets.cfg` com 2 presets, sem segredos:

- **Windows Desktop**: `builds/windows/JujutsuRPG.exe`, x86_64, PCK
  embutido.
- **iOS**: `builds/ios/JujutsuRPG.ipa`, arm64, bundle
  `br.sugyua.jujutsurpg`, short_version 0.0.5, version 5, iOS mínimo
  16.0, `export_project_only=true`, team ID placeholder `0000000000`,
  identidades de assinatura vazias (IPA unsigned, assinatura pessoal via
  SideStore).
- Sem preset Android/Web — coerente com a decisão registrada no
  `CONTINUAR.md` (sem versão web/PWA/WebView).

## README vs realidade

O README (46 linhas) é melhor do que o backlog supunha: versão exata do
Godot (4.4.1), como rodar no PC (importar `project.godot`, F5), controles
(WASD/setas, J/espaço, K, L; DualSense/GameSir), estado por versão e aviso
de fan project. Divergências encontradas:

1. "Instale pela loja… versão 0.0.5" × logo abaixo "A 0.0.5 ainda NÃO
   está publicada: não existe IPA desta versão" — contradição interna.
2. `CONTINUAR.md` (07/12) diz que a 0.0.5 "existe só no código, local…
   Nada foi publicado no GitHub" — desatualizado: ela está na `main`
   desde 2026-12-07 (PR #3) e tem tag `jujutsu-rpg-v0.0.5`.
3. `source.json` parado na 0.0.1 (ver acima).
4. JUJ-2 fica reduzido a corrigir essas contradições e talvez screenshots
   (nenhum no repo) — não é escrever do zero.

## Como rodar

- PC: Godot 4.4.1 (sem .NET) → importar `project.godot` → F5. Testes:
  `godot --headless --path . --script res://tests/test_rpg.gd` (e
  `tests/test_spells_audio.gd`).
- iPhone: IPA unsigned do GitHub Actions + assinatura pessoal
  (SideStore); roteiro em `docs/IOS_TEST.md`. A 0.0.5 ainda não tem IPA
  publicado nem teste físico, segundo o README.

## Próximos passos sugeridos (reordenando o backlog com este inventário)

1. **JUJ-2 (reduzido)**: corrigir as contradições README/CONTINUAR/
   source.json sobre o estado da 0.0.5.
2. **JUJ-3 (reduzido)**: CI já existe; falta incluir
   `test_spells_audio.gd` nos workflows e confirmar o status do run da
   0.0.5 **[a confirmar]** — e o teste físico (JUJ-11) segue sendo o
   gargalo real.
3. **JUJ-4/JUJ-5 (reduzidos)**: consolidar `THIRD_PARTY.md` a partir de
   `docs/ARTE.md`; licença é proposta/decisão do Marcio.
4. **JUJ-6 (quase fechado)**: Card Collector saiu do código na 0.0.4;
   restam as tags/releases `card-collector-v0.0.1/v0.0.2` neste repo —
   apagar/mover é decisão do Marcio.
5. Limpeza opcional: branches `update/0.0.4*`/`update/0.0.5` já
   mergeadas; docs de processo da 0.0.4 na raiz poderiam ir para
   `docs/` (só com aprovação, muda links).
