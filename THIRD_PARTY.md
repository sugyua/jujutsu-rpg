# Terceiros, assets e IP — Jujutsu RPG

Auditoria JUJ-4, feita em 2026-12-14 sobre a `main`
(`2489d7f`): árvore completa do repositório (62 arquivos,
331.382 bytes), conteúdo dos documentos de arte, gerador de sprites,
código de áudio, workflows e lista de releases. Este arquivo
classifica a origem de cada pasta/asset. Ele **não** é uma licença:
o repositório segue sem arquivo de licença, por decisão do Marcio
(opção A, 2026-12-12 — todos os direitos reservados sobre o material
original, decisão reversível). Manter o repositório público também
é decisão do Marcio; nada foi removido ou tornado privado aqui.

## Resumo

- **Nenhum asset de terceiro versionado**: não há sprite, áudio,
  fonte, modelo ou biblioteca extraídos de anime, jogo ou internet.
  Os únicos binários na árvore são 13 PNGs gerados por código deste
  próprio repositório.
- **IP de terceiro presente é conceitual**: nomes de personagens e
  técnicas de *Jujutsu Kaisen* (detalhes abaixo), com aviso de
  projeto de fã não oficial no topo do `README.md`.
- **Desconhecidos**: nenhum asset versionado sem origem
  identificada. As ressalvas (interior dos IPAs de release e
  histórico git) estão no fim.

## Classificação por pasta

| Pasta/arquivo | Conteúdo | Origem |
|---|---|---|
| `art/` | 13 PNGs 48×48 (5.044 B) | **Original, gerado por código** — ver abaixo |
| `scripts/` | 12 GDScript (114.344 B) | Original deste projeto; áudio sintetizado em código (`audio.gd`), desenho geométrico de reserva em `arena.gd`/`pixel_art.gd` |
| `scenes/` | 3 cenas `.tscn` mínimas | Original; só referenciam `scripts/arena.gd` |
| `tools/` | `make_sprites.py` | Original; usa Pillow (PIL) só para gerar os PNGs — não vai no jogo |
| `tests/` | 2 testes GDScript | Original |
| `docs/` e `.md` da raiz | Documentação | Original; cita nomes de *Jujutsu Kaisen* ao descrever o jogo |
| `.github/workflows/` | 7 workflows | Original; baixam o Godot oficial e usam actions do GitHub (abaixo) |
| `project.godot`, `export_presets.cfg`, `source.json`, `VERSION`, `.gitignore` | Configuração | Original; `source.json` aponta para releases deste repositório |

Não há pastas de fontes, música, efeitos sonoros, modelos 3D,
vídeos ou bibliotecas vendorizadas. A fonte de texto exibida no
jogo é a fonte padrão embutida do Godot (nenhum arquivo de fonte
neste repositório).

## Arte (`art/`)

Os 13 sprites — `yuji.png`, `enemy_1.png` a `enemy_6.png`,
`boss_1.png`, `boss_2.png`, `npc_gojo.png`, `npc_takuma.png`,
`npc_nanami.png`, `npc_aoi.png` — são pixel art desenhada do zero
com retângulos por `tools/make_sprites.py` (Python + Pillow),
documentada em `docs/ARTE.md` e no cabeçalho de
`scripts/pixel_art.gd`: nada extraído, traçado ou baixado.
Conferência nesta auditoria: todos 48×48, 331–504 bytes, PNG só com
chunks `IHDR`/`IDAT`/`IEND` (sem metadados de texto/autoria).
Regenerar: `python3 tools/make_sprites.py`.

Ressalva de IP: o **desenho** é original, mas alguns sprites
**representam personagens de terceiros** (Yuji, Gojo, Nanami) —
ver a seção de IP abaixo. Inimigos, chefões, Takuma e Aoi são
criações genéricas deste projeto.

## Áudio

Nenhum arquivo de áudio. `scripts/audio.gd` sintetiza efeitos e
trilha em tempo de execução (`AudioStreamGenerator`, ondas
senoidais/quadradas e ruído com semente fixa). Nenhuma música ou
efeito de terceiro.

## Ícone

Não há ícone versionado. O ícone do IPA é gerado por código dentro
dos workflows (`native-ios.yml` cria `ios-test-icon.png` temporário;
`publish-jujutsu-ios.yml` gerou o `icon.png` das releases
0.0.1/0.0.2, referenciado pelo `source.json`). Origem: desenho
procedural deste projeto, não asset externo.

## Motor e ferramentas (não versionados, entram no build)

| Item | Uso | Observação |
|---|---|---|
| Godot 4.4.1 (editor + export templates) | Motor do jogo; baixado de `godotengine/godot-builds` nos workflows | O runtime do Godot vai dentro dos IPAs/executáveis exportados; a licença do motor acompanha a distribuição dele |
| Pillow (PIL) | Só rodar `tools/make_sprites.py` localmente | Não é dependência do jogo |
| `actions/checkout@v4`, `actions/upload-artifact@v4`, `actions/download-artifact@v4` | CI/publicação | Só no GitHub Actions |
| Endpoints do Google (`accounts.google.com`, `oauth2.googleapis.com`, `www.googleapis.com`) | Cross-save em `scripts/cloud_save.gd` | Serviço externo chamado em tempo de execução; nenhum asset ou código de terceiro versionado |

## IP de terceiros (conceitual)

Este é um **projeto de fã, não oficial, sem fins comerciais**, como
diz o aviso no topo do `README.md`. Pertencem aos respectivos
detentores de *Jujutsu Kaisen*:

- Personagens citados/representados: Yuji Itadori (herói), Gojo
  Satoru e Nanami Kento (NPCs em `scripts/npcs.gd`), Mahito e Jogo
  (chefes citados nas missões), Sukuna (citado no `GAME_DESIGN.md`).
- Nomes de técnicas/conceitos usados como feitiços em
  `scripts/spells.gd`: Punho Divergente, Black Flash, Técnica
  Reversa, Manipulação de Sangue, Santuário Malevolente, Expansão
  de Domínio, energia amaldiçoada/maldições.
- O próprio nome do projeto remete à obra.

Nenhum material da obra (imagem, áudio, texto, logo) foi copiado;
os diálogos dos NPCs e as descrições dos feitiços são texto
original deste projeto. A inspiração em Destinia, citada no
README, é projeto do próprio Marcio.

## Releases

As releases `jujutsu-rpg-v0.0.1` a `v0.0.5` contêm IPAs unsigned
(~23 MB, majoritariamente o runtime do Godot) e `SHA256SUMS.txt`;
0.0.1/0.0.2 também têm o `icon.png` procedural acima. As releases
`card-collector-v0.0.1/v0.0.2` são de outro projeto do Marcio que
vivia neste repositório (removido do código na 0.0.4; ver
`docs/LIMPEZA-0.0.4.md` e JUJ-6) — não é material de terceiro, mas
está fora do lugar.

## Ressalvas e desconhecidos

- **Interior dos IPAs não aberto** nesta auditoria: a classificação
  vale para a árvore versionada e para o processo de build
  descrito nos workflows (Godot oficial + arquivos deste repo).
- **Histórico git não varrido arquivo a arquivo**: vale a árvore
  atual da `main`. Um asset removido em commit antigo continuaria
  no histórico.
- `tools/make_sprites.py` cita um backup em
  `tools/backup-0.0.4-art/` ("não apagar"), mas essa pasta **não
  existe** na árvore atual — se existe só no PC do Marcio, a origem
  dela não foi auditada.
- Se um asset novo entrar no repositório, registre a origem aqui no
  mesmo PR; asset sem origem conhecida deve ser marcado como
  **desconhecido** até ser identificado.
