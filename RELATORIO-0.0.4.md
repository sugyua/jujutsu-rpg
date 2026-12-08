# Relatório — Jujutsu RPG 0.0.4 (só local)

Data: 2026-12-07. Repo base: sugyua/jujutsu-rpg, versão 0.0.3. Nova versão local: **0.0.4**.
Pasta: `~/workspace/jujutsu-rpg-0.0.4/` — **41 arquivos, 268 KB**.
**Nada publicado no GitHub nem na loja. Nada executado, compilado ou testado rodando o jogo. Tudo conferido só por leitura.**

## Resumo por item (pronto / pendente)

| Item | Estado local | O que falta de verdade |
|---|---|---|
| 1. Limpar o repo | Pronto no código | Decisão do Marcio sobre releases/histórico no GitHub |
| 2. Arrumar docs p/ 0.0.4 | Pronto | Nada — só manter sincronizado |
| 3. Confirmar o iOS | Pronto no código, **NÃO provado** | Run verde no Actions + teste no iPhone; não há IPA 0.0.4 |
| 4. Pixel art | Pronto (6 sprites) | Ver no jogo se fica legível e se cobre a barra de vida |
| 5. Mais mapas (1→3) | Pronto no código | Jogar os 3 mapas no iPhone/PC |
| 6. Chefões (2) | Pronto no código | Lutar com Mahito e Jogo de verdade |
| 7. Missões e NPCs | Pronto no código | Aceitar/entregar missões, comprar/vender |
| 8. Cross-save Drive | Pronto só a estrutura, **NÃO funciona sem conta** | Projeto Google Cloud/OAuth, plugin iOS, teste ida-e-volta |
| 9. Mais feitiços (até 8) | Pronto no código | Testar atalhos no controle de verdade |
| 10. Som e música | Pronto no código, desligado | Ouvir no iPhone — nunca foi ouvido |

## O que mudou

### 1–3 — Limpeza, docs e iOS
- Card Collector fora: NÃO copiados `card-collector-ios.yml`, `fix-published-ios-privacy.yml`, `card-collector/CardCollectorApp.swift`; entrada do Card Collector removida da `source.json` (só Jujutsu RPG listado, validado como JSON).
- Atenção: `fix-published-ios-privacy.yml` na verdade repara o IPA do Jujutsu 0.0.1→0.0.2, não é código do Card Collector — não foi copiado por instrução, e a mesma limpeza já existe no `native-ios.yml`. Decidir no repo se apaga ou mantém.
- Docs para 0.0.4: README (42 linhas), CONTINUAR (74), CHANGELOG (25, com 0.0.2 e 0.0.3 que faltavam), VERSION `0.0.4`, AGENTS (14), project.godot só com `config/version` 0.0.3→0.0.4, export_presets.cfg (50, `short_version` 0.0.4, ícone 1024x1024), docs/IOS_TEST (48), docs/LIMPEZA-0.0.4.md (57).
- iOS: causa da falha de 02/12 (run 46883054864, log em branco) identificada como falta de `textures/vram_compression/import_etc2_astc=true` no commit 5ea414c — o exportador invalida o preset sem mensagem. A opção já estava no project.godot atual e a 0.0.3 gerou IPA validado (04/12, 22.940.376 bytes). Na 0.0.4, pre-flight novo no `native-ios.yml` (160 linhas) que falha com mensagem clara se faltar ETC2/ASTC, Team ID, bundle ID, ícone ou templates. **Não provado: só um run verde + teste no iPhone provam.**

### 4 — Pixel art (original, nada extraído)
- 6 PNGs 48×48 em `art/` (2.575 bytes no total): yuji.png, enemy_1.png (Bolha sombria), enemy_2.png (Capuz cinza), enemy_3.png (Soldado azul), boss_1.png (Rei Sombra), boss_2.png (General Carmesim). Desenhados do zero com Python+PIL, só retângulos.
- `scripts/pixel_art.gd` (87 linhas): carrega os 6, desenha com fallback para o desenho geométrico antigo se um PNG faltar — o jogo nunca trava por causa da arte.
- Docs: `docs/ARTE.md` (48 linhas), `docs/ARTE-INTEGRACAO.md` (85 linhas, trecho para ligar na arena — arena.gd NÃO foi editada por este grupo).

### 5–7 — Mapas, chefões, missões e NPCs
- `scripts/arena.gd` 508→701 linhas (portal de troca de mapa, chefe, NPCs, menu Missões; combate antigo intacto), `scripts/rpg.gd` 127→143 linhas (`map_id`, `quests`, `bosses_defeated`; `ensure_progress()` preenche saves antigos sem apagar nada; cap 20 mantido).
- 3 mapas: Treino, Floresta Amaldiçoada e Cidade em Ruínas (`scripts/maps.gd` 105 linhas; `scenes/map_forest.tscn` e `map_city.tscn` novas; 33 inimigos no total, 3 novos tipos para chegar aos 6 da meta).
- 2 chefões (`scripts/bosses.gd` 83 linhas): Mahito (600 HP, Floresta) e Jogo (900 HP, Cidade); recompensa grande só na 1ª vitória, depois volta para farmar.
- 6 missões em cadeia (`scripts/quests.gd` 120 linhas), 4 NPCs (`scripts/npcs.gd` 57 linhas) incluindo Takuma, o Vendedor (comerciante). Doc: `docs/MAPAS-MISSOES.md` (89 linhas).
- É Action RPG clássico, não arena/luta.

### 8 — Cross-save Google Drive (só estrutura)
- `scripts/cloud_save.gd` (848 linhas): wrapper sobre o save local v1, revisão por número + SHA-256, fila offline persistente, conflito guarda os DOIS saves e pede escolha do jogador (`resolve_conflict`), nunca sobrescreve em silêncio, nunca mescla moedas/itens. OAuth PC com PKCE (loopback 127.0.0.1:8765); iOS recebe tokens por `set_tokens()` do SDK nativo.
- Docs: `docs/CROSS_SAVE.md` (132 linhas), `docs/CROSS_SAVE_SETUP.md` (125 linhas, só placeholders `SEU_CLIENT_ID_AQUI`).
- **NÃO está pronto de verdade:** sem projeto Google Cloud/OAuth real, sem teste ida-e-volta, sem teste de conflito real, sem plugin iOS do Google Sign-In, tokens ficam em `user://` até existir Keychain/Credential Manager. Sem `cloud_save_config.json`, fica desligado e o jogo usa só o save local.
- Conferido: busca por credencial real (API key, `GOCSPX-`) — nenhum valor real; só nomes de variáveis e placeholders.

### 9–10 — Feitiços e som
- `scripts/spells.gd` (226 linhas): 8 feitiços — Punho Divergente, Reforço e Black Flash (mesmos números da 0.0.3) + Técnica Reversa, Ataque à Alma, Manipulação de Sangue, Santuário Malevolente, Expansão de Domínio. 4 atalhos (L1/R1/L2/R2); domínio é L2+R2 (janela 0,25 s).
- `scripts/audio.gd` (206 linhas): 12 efeitos + trilha em acordes Lá menor–Fá–Dó–Sol, tudo gerado em código (`AudioStreamGenerator`), sem arquivo de áudio e sem música com copyright. **Desligado por padrão.**
- `tests/test_spells_audio.gd` (143 linhas): 67 verificações de lógica. Doc: `docs/FEITICOS-SOM.md` (194 linhas) com trecho de integração.
- Atenção: hoje poções usam L1/R1 — ao ligar os feitiços, mover as poções para o D-pad.

## Arquivos restaurados pelo coordenador (base da 0.0.3, sem alteração)
- `scripts/controls.gd`, `scripts/save_store.gd`, `tests/test_rpg.gd`, `.gitignore` — lidos pelo conector GitHub e copiados verbatim. O `.gitignore` já bloqueia `.env` e `credentials*.json`.

## Conferido por leitura de volta (coordenador)
- 41 arquivos na pasta; 14 arquivos `.gd`, 2.836 linhas de GDScript no total.
- Versão `0.0.4` em VERSION, project.godot e export_presets.cfg; nenhum `0.0.3` nesses 3 arquivos.
- `source.json` válido, só Jujutsu RPG listado.
- "Card Collector" só aparece em docs/LIMPEZA-0.0.4.md e no registro curto da remoção em README/AGENTS/CHANGELOG/CONTINUAR — nenhum arquivo de código, workflow ou config o menciona, e nenhum arquivo do Card Collector foi copiado.
- Nenhuma credencial real encontrada (só placeholders e nomes de variáveis OAuth).
- Arte: 6 PNGs existem, todos 48×48 e >0 bytes.

## Faltando na pasta local (gap, não escondido)
- `GAME_DESIGN.md`, `docs/STORE_MIGRATION.md`, `.github/workflows/native-windows.yml`, `audit-ios-permissions.yml`, `publish-jujutsu-003.yml`, `publish-jujutsu-ios.yml` — estavam no repo base e nenhum grupo os copiou. Não afetam rodar o jogo, mas a pasta local NÃO é uma cópia completa do repo. Antes de publicar, completar ou decidir o que fica.

## Integração — ligada em 2026-12-07
Marcio disse "ligue tudo" em 2026-12-07 13:42. Coordenação em dois trabalhadores, um dono por arquivo, só local, nada publicado, nada executado/rodado/compilado — verificado só por leitura e contagem. Versão continua 0.0.4.

### O que foi ligado, por arquivo/linha
- **scripts/controls.gd — 34 → 55 linhas.** `spell_1` tecla 1/L1, `spell_2` tecla 2/R1, `spell_3` tecla 3/L2, `spell_4` tecla 4/R2. Poções movidas: `hp` D-pad cima, `ea` D-pad baixo, sem tecla de teclado. `divergent` (tecla 3 / analógico direito esquerda) e `reinforce` (tecla 4 / analógico direito direita) NÃO foram removidos — combate antigo continua.
- **scripts/rpg.gd — 143 → 147 linhas.** `fresh()` ganhou `"audio_on": false, "music_on": false`; `ensure_progress()` preenche os dois com `false` em saves antigos sem apagar nada; `valid()` não precisou de ajuste (ignora chaves extras).
- **scripts/arena.gd — 701 → 916 linhas (+215).**
  - *Pixel art:* preloads `PixelArt`/`Spells`/`AudioBank`/`CloudSave` (linhas 9-12); `pixel_art = PixelArt.new()` + `preload_all()` no `_ready()` (159-161, esperado 6/6). Herói em `_draw()` com `draw_sprite_flipped` + fallback `sprite()` (766-770); inimigos com `enemy_texture(kind)` + fallback (736-740); chefões por id — `mahito`→0, `jogo`→1 — com fallback (747-753). NPCs continuam geométricos.
  - *Feitiços:* `spell_cooldowns`/`spell_slots` carregados no `_ready()`; `_cast_slot()` (441) e `_cast_spell()` (446) com golpe/área, buff, cura 50% do HP máx, sangramento (golpe imediato + TODO de dano contínuo, sem variável inventada) e domínio (`domain_time` marcado + TODO do buff 2.0x/10 s, sem variável inventada). `Spells.tick_cooldowns` antes de `update_enemies(dt)`.
  - *Som:* `audio = AudioBank.new()` + `add_child(audio)` no `_ready()` (nasce DESLIGADO; só liga se `s.audio_on` for true, e música só se `s.music_on` for true). Efeitos em ataque, pesado, Black Flash, esquiva, derrota de inimigo/chefe, poção, level up, feitiço, cura, domínio e erro — todos com guarda `audio != null`. HUD inferior atualizado: "L1/R1/L2/R2 Feitiços • D-pad ↑↓ Poções".
  - *Menu de pausa (10 linhas):* 0 Continuar, 1 Inventário, 2 Atributos, 3 Missões, 4 Feitiços, 5 Salvar localmente, 6 Som: ligado/desligado, 7 Música: ligada/desligada, 8 Sincronizar (Drive), 9 Voltar ao acampamento. Som/música salvam `s.audio_on`/`s.music_on` no save. Ao religar o som com a música ligada, a trilha recomeça (`start_music()` no item 6).
  - *Cross-save:* `cloud = CloudSave.new()` + `add_child(cloud)` no `_ready()`; `sync_now()` na entrada, em `save_game()` via `notify_local_save_changed(s)`, em `_notification()` ao pausar/fechar, em `travel_to_map()` (checkpoint), e no botão manual do pause (item 8, com `cloud_manual_sync` para só avisar no sync manual). Status na linha de baixo do HUD via `cloud.status_text()`. Menu `conflict` (3 linhas: manter deste aparelho / usar do outro / decidir depois) aberto pelo sinal `conflict_detected` e ao entrar se `has_conflict()`; `resolve_conflict("local"/"remote")` — ao escolher remoto, recarrega o save e chama `setup_map()`. Nunca sobrescreve em silêncio, nunca mescla moedas/itens. Nenhuma credencial criada, nenhum `cloud_save_config.json`. Sem config, fica em NOT_CONFIGURED e o jogo segue só local.

### Decisões de conflito (documentadas no código)
- **D-pad / movimento / menu:** `JOY_BUTTON_DPAD_UP/DOWN` removidos dos binds de movimento `up`/`down` (mover continua com WASD/setas + analógico esquerdo; D-pad esquerda/direita continua movendo). No menu, `handle_menu()` trata `hp` como cima e `ea` como baixo; o menu retorna antes do teste de poção, então navegar no menu não bebe poção.
- **Tecla 3/4 — duplo lançamento:** tecla 3 é `spell_3` (Técnica Reversa) E `divergent` legado (Punho Divergente); tecla 4 é `spell_4` (Ataque à Alma) E `reinforce` legado (Reforço). Resolvido com `elif` + guarda: `spell_1`/`spell_2` são ramos `elif` na cadeia de ataque, e os blocos legados só disparam se `spell_3`/`spell_4` NÃO foram apertados no mesmo quadro. Botões PUNHO/REF do toque e analógico direito continuam lançando Punho/Reforço pelo caminho legado.
- **Domínio L2+R2:** `spell_3`/`spell_4` não lançam na hora — armam `pending_slot` e só lançam depois de 0,25 s sem acorde. Se L2+R2 chegarem juntos (janela 0,25 s), o pendente é cancelado e só o Domínio sai. Sem isso, L2+R2 lançaria 3 feitiços (Reversa + Alma + Domínio). Custo: L2 ou R2 sozinho tem 0,25 s de atraso.
- **Barra de vida x sprite 48x48:** sprite ocupa `pos ±24`; barra do inimigo em y −25..−18 cobre os 6 px de cima do sprite, mas a barra é desenhada DEPOIS, então continua visível — é o topo do sprite que fica escondido. No chefe, sobreposição de só 1 px (barra em −30..−23). Barra NÃO foi movida; para zero sobreposição, subir a barra do inimigo de −25 para −32.

### Conferido por leitura de volta (coordenador)
- Contagens: arena.gd 916, controls.gd 55, rpg.gd 147, spells.gd 226, audio.gd 206, pixel_art.gd 87, cloud_save.gd 848 linhas. Total GDScript na pasta subiu de 2.836 para 3.076 linhas (arena +215, controls +21, rpg +4, resto igual).
- Todos os nomes usados em arena.gd existem: `Spells.cast/domain_chord/fresh_cooldowns/fresh_slots/tick_cooldowns`, `audio.play_sfx/toggle/set_music_enabled/is_on/start_music`, `cloud.sync_now/status_text/resolve_conflict/has_conflict/notify_local_save_changed`, `pixel_art.get_texture/enemy_texture/boss_texture/preload_all`, `PixelArt.draw_sprite/draw_sprite_flipped`. Nenhuma variável duplicada; título "CONFLITO DE SAVE" adicionado ao dicionário de títulos do menu; índices do pause conferidos (0-9) e dos outros menus intactos.
- Mapas, portais, chefões, missões, NPCs, loja e combate antigo intactos (só o `elif`/guarda acima). Inimigos kind 3, 4 e 5 não têm textura e continuam no desenho geométrico (fallback).
- Nenhuma credencial real: só placeholders e nomes de variáveis OAuth (busca por `GOCSPX-` vazia; `cloud_save_config.json` não existe na pasta).

### O que ficou pendente (só o teste no iPhone/PC pode provar)
- Som e música **nunca foram ouvidos** — volume, chiado, atraso, trilha repetitiva só no iPhone.
- Atalhos no controle de verdade (DualSense / GameSir X5 Lite): L1/R1/L2/R2 lançam os feitiços certos? L2+R2 abre o Domínio sem disparar Reversa/Alma? O atraso de 0,25 s atrapalha?
- Pixel art carrega 6/6 e fica legível na tela? A sobreposição de 6 px da barra no sprite do inimigo incomoda?
- Botões PUNHO/REF do toque e analógico direito ainda lançam Punho/Reforço.
- Cross-save real: sem projeto Google Cloud/OAuth, sem plugin iOS — sync, conflito e vai-e-volta PC/iPhone NÃO testados e nem dá para testar sem configurar.
- TODOs no código: dano contínuo de sangramento e buff 2.0x do Domínio por 10 s (só o tempo de início está marcado em `domain_time`).
- iOS continua não provado: sem run verde no Actions nem IPA 0.0.4; pasta local completada em 2026-12-07 (ver "Publicação — pasta completada em 2026-12-07").

## O que precisa do Marcio
1. **Aprovar ou não publicar** a 0.0.4 no GitHub e na loja — nada foi enviado.
2. **Testar no iPhone** (instalar por cima, sem apagar): mapas, chefões, missões, comerciante, atalhos no controle, e ouvir o som — ele nunca foi ouvido.
3. **Decidir no GitHub:** apagar/mover as releases card-collector-v0.0.1/v0.0.2 e o histórico com arquivos do Card Collector; promover 0.0.3 ou 0.0.4 na loja (a source.json local ainda oferece a 0.0.1).
4. **Cross-save:** criar o projeto Google Cloud / OAuth (só com as instruções em docs/CROSS_SAVE_SETUP.md) — sem isso, o cross-save fica desligado.

## Publicação — build 0.0.4 em 2026-12-07 (TRAVADA — falta completar o ramo antes do merge)

**Status: PR aberta, NÃO mergeada. Build NÃO rodou. Não há IPA 0.0.4. Nada publicado na loja.**

- Ramo: `update/0.0.4`, criado do `main` 7d651d6 em 2026-12-07. HEAD: `082a7c5ab6edc6634d23d7361c482942bb75426c`.
- PR: **#1** — https://github.com/sugyua/jujutsu-rpg/pull/1 (aberta 2026-12-07 ~17:41). **Merge bloqueado de propósito**: o PR está incompleto (ver abaixo).
- Enviado ao ramo e conferido por leitura de volta (SHA-1 de blob igual ao local): **42 dos 43 arquivos de texto** da pasta local, em 32 commits (ex.: docs/ARTE.md 0895810, .gitignore 01fe48a, scripts/arena.gd aeabcf6, source.json 963e0f6, tests/test_spells_audio.gd 6b1e285). **Nenhuma credencial enviada**; `cloud_save_config.json` não existe, como previsto.
- Removidos do ramo (2 commits): `card-collector/CardCollectorApp.swift` (9bb7030) e `.github/workflows/card-collector-ios.yml` (082a7c5). `fix-published-ios-privacy.yml` mantido (é do Jujutsu). Releases antigas `card-collector-v0.0.1/v0.0.2` NÃO foram apagadas, só registradas aqui.

### O que travou (2 itens, causa raiz única no conector GitHub)

1. **`.github/workflows/native-ios.yml` NÃO atualizado** — continua a versão 0.0.3 no ramo (CFBundle 0.0.3, artefato `JujutsuRPG-iOS-0.0.3-unsigned`). A versão local 0.0.4 (CFBundle 0.0.4, artefato `JujutsuRPG-iOS-0.0.4-unsigned`, pre-flight) não entrou. Motivo: `create_or_update_file` devolve `403 Resource not accessible by integration` em PUT para `.github/workflows/*` (testado 2x, criar e atualizar; o teste `_test-004.yml` também deu 403). Apagar workflow FUNCIONA (foi assim que saiu o `card-collector-ios.yml`), mas apagar + recriar não resolve porque a criação também dá 403 — o ramo ficaria sem o workflow. `push-files` também dá 403 (`POST .../git/trees`), por isso os 43 arquivos foram enviados um a um.
2. **Os 6 PNGs em `art/` NÃO enviados** — `yuji.png`, `enemy_1.png`, `enemy_2.png`, `enemy_3.png`, `boss_1.png`, `boss_2.png`. Motivo: o `push-files` rejeita binário ("snapshot file art/boss_1.png is not UTF-8") e o `create_or_update_file` corrompe (teste com `yuji.png`: local 396 bytes, no GitHub ficou 543 bytes, blob diferente — apagado em seguida, commit 4da607b). O jogo tem fallback para desenho geométrico sem os PNGs, então o build não quebraria por isso, mas a pixel art (item 4) ficaria fora.

### O que falta fazer (próximo agente, pela interface web do GitHub)

1. No ramo `update/0.0.4`, pela web: editar `.github/workflows/native-ios.yml` com o conteúdo local (ou subir o arquivo) e subir os 6 PNGs de `art/` (Add file > Upload files). `gh` não está logado neste VM e o guia do conector proíbe iniciar `gh auth login`.
2. Conferir leitura de volta (blob SHAs iguais ao local, PNGs com os tamanhos: yuji 396, enemy_1 316, enemy_2 392, enemy_3 444, boss_1 484, boss_2 543 bytes).
3. Só então mergear o PR #1. O workflow "Native iPhone prototype" deve disparar pelo push no `main` e gerar o artefato `JujutsuRPG-iOS-0.0.4-unsigned`.
4. Alternativa (se o Marcio preferir): conceder a permissão "Workflows" à instalação do app Muse no GitHub e reenviar o workflow pelo conector.

## Publicação — pasta completada em 2026-12-07

Trabalho só local: nada enviado ao GitHub nem à loja. Origem: ramo `main` do repo `sugyua/jujutsu-rpg`, commit de referência `7d651d63d8b198b3d853c8f0f83a8c84a0e15737` (lido via conector GitHub).

### Arquivos copiados (verbatim do GitHub, conferência por SHA-1 de blob Git)

| Arquivo | Tamanho | SHA-1 do blob (igual ao do GitHub) |
|---|---|---|
| `GAME_DESIGN.md` | 16.082 bytes | `ca91a33747c86e87d0dd0f7fa332e6240409a340` |
| `docs/STORE_MIGRATION.md` | 1.983 bytes | `e12bfa6ca20927725eb5c26febe3366f6e7a37b7` |
| `.github/workflows/native-windows.yml` | 2.087 bytes | `a68508cf4d96aed3d3e6009d1268febd3b0852b9` |
| `.github/workflows/audit-ios-permissions.yml` | 1.373 bytes | `cb6ea1b7711e35fddd193014b674cea1f21b95f4` |
| `.github/workflows/publish-jujutsu-003.yml` | 2.659 bytes | `dcfc0877a107cb79946f7ad2688a35552fba8a88` |
| `.github/workflows/publish-jujutsu-ios.yml` | 5.855 bytes | `ba5bfc4a670cc888aea927d1d14a5e1fcb723382` |
| `.github/workflows/fix-published-ios-privacy.yml` | 3.133 bytes | `eb01a7de8e70b983de48912892cefa369f245ad7` |

O 7º arquivo (`fix-published-ios-privacy.yml`) não estava na lista da tarefa, mas existe no `main` e é do Jujutsu (corrige o IPA 0.0.1/0.0.2, bundle `br.sugyua.jujutsurpg`) — por isso também foi copiado. A pasta passou de 42 para **49 arquivos**.

### Arquivos que não existiam mais no GitHub

Nenhum. Os 6 arquivos da lista existiam no `main` com os nomes exatos (hífens, maiúsculas e minúsculas conferidos). Nada precisou ser inventado.

### O que NÃO foi copiado (Card Collector, conforme AGENTS.md)

- `card-collector/CardCollectorApp.swift` (7.212 bytes no repo) — fora.
- `.github/workflows/card-collector-ios.yml` (7.258 bytes no repo) — fora.
- A `source.json` local não foi alterada nesta etapa (outro agente cuidará da loja com dados reais do IPA).
- Observação: `docs/STORE_MIGRATION.md`, copiado verbatim, menciona o Card Collector — é o documento do próprio repo que descreve a migração dele para o repositório próprio; não é código nem workflow do Card Collector.

### Sincronia da versão 0.0.4 — nenhuma divergência para corrigir

Conferido em 2026-12-07, tudo já em **0.0.4 (build 4)**:

- `VERSION`: `0.0.4`
- `project.godot`: `config/version="0.0.4"`
- `export_presets.cfg`: `application/short_version="0.0.4"`, `application/version="4"`
- `README.md`: título e texto em 0.0.4
- `CONTINUAR.md`: "Versão atual: 0.0.4"
- `CHANGELOG.md`: seção 0.0.4 no topo
- `.github/workflows/native-ios.yml`: pre-flight exige `short_version="0.0.4"`, grava `CFBundleShortVersionString="0.0.4"` e `CFBundleVersion="4"` no Info.plist, artefato `JujutsuRPG-iOS-0.0.4-unsigned.ipa`

As menções a 0.0.1/0.0.2/0.0.3 que restam são históricas (entradas antigas do CHANGELOG, workflows de publicação daquelas versões, `source.json` oferecendo a 0.0.1) — de propósito, não são divergência. Detalhe: o `GAME_DESIGN.md` copiado do repo traz na 1ª linha "Status: v0.0.1" — é o conteúdo original do GitHub, copiado verbatim, e não faz parte da lista de arquivos de sincronia; foi deixado como está.

### Referências do workflow `native-ios.yml` conferidas

Disparo: só `push` para `main` com alteração em `project.godot`, `scenes/**`, `scripts/**`, `tests/**`, `export_presets.cfg` ou no próprio `.github/workflows/native-ios.yml` — ou `workflow_dispatch` manual. Push de outros arquivos (docs, workflows novos) **não** dispara este build.

| Referência no workflow | Situação |
|---|---|
| `project.godot` (pre-flight: `import_etc2_astc=true`) | OK — existe, opção presente |
| `scenes/**` | OK — `arena.tscn`, `map_city.tscn`, `map_forest.tscn` |
| `scripts/**` | OK — 11 arquivos `.gd` |
| `tests/**` e `tests/test_rpg.gd` | OK — `test_rpg.gd`, `test_spells_audio.gd` |
| `export_presets.cfg` (pre-flight: Team ID não vazio, bundle `br.sugyua.jujutsurpg`, `short_version="0.0.4"`, ícone) | OK — Team ID `0000000000`, bundle e versão certos, ícone já registrado |
| `ios-test-icon.png` | OK — gerado pelo passo anterior do próprio workflow (ícone 1024x1024 desenhado em Python); o pre-flight só verifica depois |
| `builds/ios/JujutsuRPG.xcodeproj` | OK — gerado pela exportação Godot no passo anterior (`export_project_only=true`); o passo verifica com `test -d` |
| Templates Godot 4.4.1 (`ios.zip`) e binário Godot | OK — baixados pelo 1º passo do workflow (URLs externas `github.com/godotengine/godot-builds`); não conferível offline |
| `res://cloud_save_config.json` | Não é referência do workflow. O código (`cloud_save.gd`) trata a falta como `NOT_CONFIGURED` e o jogo segue só com save local — ausência intencional, sem credencial criada |

**Referências quebradas do workflow: nenhuma.** As duas únicas ausências aparentes (`ios-test-icon.png` e `builds/ios/JujutsuRPG.xcodeproj`) são geradas dentro do próprio run, antes de serem usadas.

## Correção do build 0.0.4 — 2026-12-07

Build "Native iPhone prototype" run #6 (47883563566, merge c7cc8ba) FALHOU com exit code 1 no passo "Import and validate RPG scripts" (job test-and-build, 18 s). Sem IPA, sem release, sem loja.

### Log exato — NÃO obtido por completo (honesto)
A página do run só mostra "Process completed with exit code 1" (mais avisos de Node.js 20 depreciado e capacidade macOS). A API de jobs confirma: passos 1–5 OK, passo 6 falhou, passos 7–8 pulados. O download do log (`/actions/jobs/.../logs`) devolve HTTP 403 sem token, e o conector GitHub não tem ferramenta de Actions/logs. Nenhuma linha de erro do log foi inventada. O que o passo faz: `godot --editor --import` + grep por `SCRIPT ERROR:` / `Parse Error:` no import.log; depois roda `tests/test_rpg.gd` e smoke com o mesmo grep. Existe artefato `JujutsuRPG-iOS-build-logs` com import.log/smoke.log/export.log — só baixável com autenticação, pelo navegador.

### Erro 1 — controls.gd linhas 39–40 (parse, provado pela doc oficial do Godot 4.4)
```gdscript
bind("spell_3",[KEY_3],[JOY_BUTTON_LEFT_TRIGGER])
bind("spell_4",[KEY_4],[JOY_BUTTON_RIGHT_TRIGGER])
```
`JOY_BUTTON_LEFT_TRIGGER` e `JOY_BUTTON_RIGHT_TRIGGER` NÃO existem no enum `JoyButton` do Godot 4.4 (só A/B/X/Y, ombros, D-pad, Start/Back etc.). L2/R2 são eixos `JOY_AXIS_TRIGGER_LEFT = 4` e `JOY_AXIS_TRIGGER_RIGHT = 5`. Como `arena.gd` dá preload em `controls.gd`, a cena principal também falhava ao carregar.
Correção aplicada:
- `scripts/controls.gd`: `bind("spell_3",[KEY_3],[],[[JOY_AXIS_TRIGGER_LEFT,1.0]])` e `bind("spell_4",[KEY_4],[],[[JOY_AXIS_TRIGGER_RIGHT,1.0]])` — gatilhos vão no 4º parâmetro `axes` do `bind()`; o limiar real é o deadzone 0.38 do `InputMap.add_action`. spell_1 (tecla 1/L1), spell_2 (tecla 2/R1), poções no D-pad, divergent/reinforce no analógico direito: intocados.
- `scripts/arena.gd`: gatilho é eixo analógico, não botão — novas `l2_down`/`r2_down` e só vale o primeiro quadro do aperto (borda de subida). Sem isso, segurar L2 rearmaria o pendente sem parar e qualquer R2 depois viraria Domínio. Acorde L2+R2 em 0,25 s e pendente de 0,25 s continuam iguais. Comportamento mantido: segurar L2 e só depois apertar R2 NÃO vira Domínio (mudança de regra, não correção).

### Erro 2 — cloud_save.gd linha 821 (parse, provado pela doc oficial do Godot 4.4)
```gdscript
var digest: PackedByteArray = verifier.sha256()
```
`String.sha256()` não existe no Godot 4.4 — existia no Godot 3 e foi renomeado. Correção: `verifier.sha256_buffer()` (devolve PackedByteArray). Linha 178 (`JSON.stringify(state).sha256_text()`) está CORRETA e não foi mexida — `sha256_text()` existe e devolve a string hexadecimal esperada.

### Erro 3 — cloud_save.gd linha 231 (runtime, não parse)
`code = _read_loopback_code(peer)` sem `await` — a função contém `await`, então sem ele devolvia um `GDScriptFunctionState`, não a String do código OAuth, e o login no PC sempre falharia. Correção: `code = await _read_loopback_code(peer)`. Auditoria completa: nenhuma outra chamada sem `await` a função async restou em `cloud_save.gd`.

### O que NÃO é erro de parse (deixado como está)
`arena.gd` chama `cloud.sync_now()` e `cloud.resolve_conflict()` sem `await` — é GDScript válido (fire-and-forget, sincronização em segundo plano, valor descartado). Não derruba o import. Vale avaliar depois se alguma delas deveria esperar o resultado.

### Conferido por leitura de volta
- Grep em todos os `.gd`: nenhum `JOY_BUTTON_*_TRIGGER` e nenhum `.sha256()` restantes; nenhum outro `JOY_BUTTON_*`/`JOY_AXIS_*` inexistente.
- `scripts/controls.gd`, `scripts/arena.gd` (916 linhas) e `scripts/cloud_save.gd` (848 linhas) relidos por inteiro após a edição; todas as constantes e funções usadas existem.
- Só esses 3 arquivos mudaram nesta correção.

### O que ainda só o build prova
Que o passo "Import and validate RPG scripts" passa no Godot 4.4.1, que L2/R2 disparam por eixo no iPhone + GameSir, que o Domínio só sai com os dois juntos em 0,25 s, e que o login PKCE funciona com o `code_challenge` corrigido (sem credencial Google, sem teste real). PR de correção aberto (ver abaixo); NÃO mergeado — merge pelo navegador, como na 0.0.4.

## Publicação final — build passou, IPA pendente de download (2026-12-07 16:01)

**Build PASSOU — confirmado de forma independente:** run #7 (47895313892), job `test-and-build` "succeeded Dec 7, 2026 in 1m 30s", duração total 6m 44s (~5 min na fila + 1m30s), commit 3886472 na main ("Merge pull request #2 from sugyua/update/0.0.4-fix", 2026-12-07T18:50:11Z). Todos os 10 passos verdes, incluindo "Import and validate RPG scripts", que tinha falhado no run #6. PR #2 mergeado; tag `jujutsu-rpg-v0.0.4` ainda NÃO existe; nenhuma release 0.0.4 criada; nada publicado na loja ainda.

**Artefato NÃO reconfirmado de forma independente:** o valor 22.920.475 bytes (~21,9 MB), expiração 21/12/2026, e logs 3.481 bytes continuam sendo só o relato anterior. O conector GitHub não tem ferramenta de Actions/artefatos, a API pública estava com rate limit, e a página do run servia um snapshot em cache das 18:56 UTC ("In progress", sem artefatos). Não inventar esses números como conferidos — confirmar no download, pelo navegador logado como sugyua.

**Local, conferido em 2026-12-07:** nenhum `.ipa` nem `.zip` em ~/workspace/jujutsu-rpg-0.0.4/; 14 arquivos `.gd`, 3.092 linhas (+16 vs 3.076 da integração: arena.gd 916→928, controls.gd 55→59, da correção do run #6); pasta com 49 arquivos, VERSION 0.0.4.

**Material preparado (só local, nada publicado):**
- [PUBLICACAO-0.0.4-PRONTA.md](sandbox://workspace/jujutsu-rpg-0.0.4/PUBLICACAO-0.0.4-PRONTA.md) — padrão da 0.0.3 replicado (workflow publish-jujutsu-003.yml, release jujutsu-rpg-v0.0.3 prerelease, --latest=false, IPA + SHA256SUMS.txt), entrada atual da loja, entrada nova da 0.0.4 com size e SHA256 como A PREENCHER, passo a passo da release e da source.json. Atenção: não existe publish-jujutsu-004.yml no repo — criar copiando o da 0.0.3 (run-id 47895313892, alvo 3886472cabdf5dc50dccc0be8f2782f8f71cce75) ou criar a release manualmente com `gh release create`.
- [CHECKLIST-IPA-0.0.4.md](sandbox://workspace/jujutsu-rpg-0.0.4/CHECKLIST-IPA-0.0.4.md) — tamanho esperado, como conferir SHA256, limite de 25 MB do upload web (22,9 MB está ABAIXO, então o upload web deve funcionar, diferente do Card Collector de 71 MB), e teste no iPhone.

**O que falta (precisa do navegador logado como sugyua — subagente genérico não pode fazer):**
1. Baixar o artefato `JujutsuRPG-iOS-0.0.4-unsigned` do run #7 UMA vez, guardar em ~/workspace/jujutsu-rpg-0.0.4/, conferir tamanho e SHA256 contra o SHA256SUMS.txt do artefato. Não baixar de novo à toa.
2. Criar a release `jujutsu-rpg-v0.0.4` (prerelease) com o IPA + SHA256SUMS.txt.
3. Editar `sugyua/sugyua-store/source.json`: 0.0.4 no topo, 0.0.3 mantida abaixo, 0.0.2 sai (loja só guarda 2 versões), outros apps intactos (Card Collector 0.1.4, Destinia 0.5.7.41, CompanionStudio 0.2.1).
4. Verificar de forma independente: link cru do IPA retorna 200 com o tamanho certo; source.json mostra 0.0.4 no topo.
5. Marcio no iPhone: atualizar a fonte na SideStore, instalar por cima da 0.0.3 sem apagar, testar mapas/chefões/missões/atalhos L1/R1/L2/R2 e domínio, e ouvir o som (nunca foi ouvido).

## Gráficos melhorados — 2026-12-07

Trabalho só local, nada publicado no GitHub nem na loja. Nada executado,
compilado ou rodado — verificado só por leitura, contagem e uma montagem
visual dos sprites ampliados (legíveis: herói, 6 inimigos, 2 chefes, 4 NPCs).

### O que mudou
- **7 artes novas, 48×48, originais** (nada copiado de Jujutsu Kaisen ou
  Destinia): `art/enemy_4.png` (Maldição voadora, tipo 3), `art/enemy_5.png`
  (Maldição gigante, tipo 4), `art/enemy_6.png` (Feiticeiro de grau
  especial, tipo 5), `art/npc_gojo.png` (Gojo, o Mentor),
  `art/npc_takuma.png` (Takuma, o Vendedor), `art/npc_nanami.png`
  (Nanami, veterano) e `art/npc_aoi.png` (Aoi, moradora).
- **6 artes antigas refeitas no mesmo estilo e tamanho** (yuji, enemy_1/2/3,
  boss_1/2): mais detalhe — sombra no chão, luz e sombra nas roupas,
  olhos e armas mais legíveis. Originais da 0.0.4 guardados em
  `tools/backup-0.0.4-art/` (dá para voltar atrás). Gerador de todas as
  13 em `tools/make_sprites.py` (Python + PIL, só retângulos).
- **Total: 13 PNGs em `art/` (5.044 bytes)**, todos 48×48 RGBA, com
  687 a 1.205 pixels opacos cada — nenhum vazio, nenhum quadrado em volta
  (fundo transparente).
- **Ligado no código:** `scripts/pixel_art.gd` 87→111 linhas — PATHS com
  as 13, `ENEMY_TEXTURES` com 6 tipos, `npc_texture(id)` novo,
  `preload_all()` agora espera 13. `scripts/arena.gd` 928→933 linhas —
  NPCs desenham a textura com fallback geométrico, `print` no `_ready`
  virou "%d/13 sprites".
- **Barra de vida não cobre mais o sprite:** inimigo de y −25 para −32,
  chefe de −30 para −32. O sprite vai até −24 e a barra tem 7 px, então
  ela fica de −32 a −25, com 1 px de folga. Antes cobria 6 px do inimigo
  e 1 px do chefe.

### O que ainda ficou geométrico (nada de personagem)
- Só os desenhos que não são personagens: chão xadrez, paredes, portais,
  acampamento, gotas de loot, botões de toque e o herói quando a textura
  falha (fallback de segurança). **Nenhum personagem ficou geométrico.**
- `rpg.gd`, mapas, feitiços, som e save: intocados. Gameplay não mudou.

### Conferido por leitura de volta
- Delimitadores `()`, `[]`, `{}` equilibrados em todos os 12 `.gd` de
  `scripts/`; sem mistura de espaço com tab.
- As 13 entradas de PATHS existem em `art/`; os 4 ids de `npcs.gd`
  (gojo, takuma, nanami, aoi) estão cobertos por `NPC_TEXTURES`; os 6
  tipos de inimigo dos mapas (0–5) estão cobertos por `ENEMY_TEXTURES`.
- Trechos alterados relidos: `pixel_art.gd` inteiro e o `_draw()` da
  arena (NPCs, inimigos, chefes, barras).

### Pronto para virar 0.0.5? Sim, só local
- O código e a arte estão prontos para uma 0.0.5 — mas a versão nos
  arquivos continua **0.0.4** (VERSION, project.godot, export_presets,
  README etc. não foram mexidos). Subir para 0.0.5, gerar o build e
  publicar na loja é o próximo passo, e precisa da aprovação do Marcio.
- O que só o iPhone prova: se os sprites ficam legíveis na tela pequena,
  se a barra fora do sprite ficou boa, e se algum NPC/inimigo novo
  aparece no mapa certo.

## Publicação — 0.0.5 com os gráficos novos (2026-12-07)

Marcio aprovou "Sim, gera a 0.0.5 com os gráficos novos" em 2026-12-07
17:03. Base: main em 3886472 (merge do PR #2, 0.0.4 publicada na loja).

### Versão subida para 0.0.5 (build 5)
- `VERSION` 0.0.5; `project.godot` `config/version="0.0.5"`;
  `export_presets.cfg` `short_version="0.0.5"`, `version="5"`.
- Workflow `.github/workflows/native-ios.yml`: pre-flight exige
  `short_version="0.0.5"`, `CFBundleShortVersionString="0.0.5"`,
  `CFBundleVersion="5"`, artefato `JujutsuRPG-iOS-0.0.5-unsigned`.
  Gatilho ganhou `art/**` — antes, mudar só a arte não disparava o
  build (só project.godot, scenes, scripts, tests, export_presets e o
  próprio workflow disparavam).
- HUD em `scripts/arena.gd`: `v0.0.5`. Docs: README, CONTINUAR,
  CHANGELOG (seção 0.0.5 no topo; seção 0.0.4 corrigida para
  "publicada na loja", run #7, IPA 23.001.092 bytes), AGENTS.md
  (versão atual 0.0.5), docs/IOS_TEST.md (teste 0.0.5) e docs/ARTE.md
  (título 0.0.5).
- Menções a 0.0.4 que restam são históricas (entradas do CHANGELOG,
  docs de limpeza, comentários "item 9 da 0.0.4" nos scripts) — de
  propósito, não são divergência. A `source.json` do repo continua
  oferecendo a 0.0.1 (a loja Sugyua Store é outro repo e oferece a
  0.0.4); nada fictício foi colocado nela.

### Conferido por leitura de volta
- 13 PNGs em `art/`, todos 48×48 RGBA: yuji 504, enemy_1 331,
  enemy_2 362, enemy_3 389, enemy_4 401, enemy_5 388, enemy_6 416,
  boss_1 345, boss_2 415, npc_aoi 356, npc_gojo 351, npc_nanami 400,
  npc_takuma 386 bytes (total 5.044). As 13 entradas de PATHS em
  `scripts/pixel_art.gd` existem em `art/`; ENEMY_TEXTURES cobre os
  6 tipos; os 4 ids de `npcs.gd` (gojo, takuma, nanami, aoi) estão
  cobertos; barras de vida em y −32 no inimigo e no chefe.
- Delimitadores equilibrados em `scripts/arena.gd` (933 linhas) e
  `scripts/pixel_art.gd` (111 linhas); sem mistura de espaço com tab.
- Referências do workflow conferidas: project.godot (com
  `import_etc2_astc=true`), scenes/*.tscn (3), scripts/*.gd (12),
  tests/test_rpg.gd e test_spells_audio.gd, export_presets.cfg —
  todos existem. `ios-test-icon.png` e `builds/ios/JujutsuRPG.xcodeproj`
  são gerados dentro do próprio run, como na 0.0.4.

### Envio ao GitHub — ramo update/0.0.5, PR #3 aberta, NÃO mergeada
- Ramo `update/0.0.5` criado da main 3886472 em 2026-12-07.
- Arquivos de TEXTO enviados pelo conector em UM commit
  (c16fad46459897e297e93696dc0051e05ff8a2b3, +461 −46, conferido por
  leitura de volta: VERSION 0.0.5 no ramo, pixel_art.gd com os 13
  sprites, commit com os 13 arquivos): VERSION, project.godot,
  export_presets.cfg, README.md, CONTINUAR.md, CHANGELOG.md,
  AGENTS.md, docs/ARTE.md, docs/IOS_TEST.md, scripts/arena.gd,
  scripts/pixel_art.gd, tools/make_sprites.py (novo no repo),
  RELATORIO-0.0.4.md. Diferença da 0.0.4: o `push-files` funcionou
  desta vez (na 0.0.4 deu 403 em git/trees e foram 33 commits um a
  um); o 403 continua só para `.github/workflows/*`.
- PR **#3** — https://github.com/sugyua/jujutsu-rpg/pull/3 (aberta
  2026-12-07, estado open, merged:false, head c16fad46, base main),
  com aviso de NÃO mergear ainda no corpo.
- **NÃO enviados pelo conector (binário / workflow, lição da 0.0.4):**
  os 13 PNGs de `art/` e `.github/workflows/native-ios.yml` (o
  conector devolve 403 em `.github/workflows/*` e corrompe PNG).
  Vão pelo navegador, como na 0.0.4.
- **NÃO enviados de propósito:** `tools/backup-0.0.4-art/*.png`
  (backup local da arte antiga), `JujutsuRPG-iOS-0.0.4-unsigned.ipa`
  e `SHA256SUMS.txt` (o IPA vai para a release, não para o repo),
  `PUBLICACAO-0.0.4-PRONTA.md` e `CHECKLIST-IPA-0.0.4.md` (notas
  locais de publicação), `source.json` (sem alteração).

### O que falta (próximo passo, pelo navegador logado como sugyua)
1. No ramo `update/0.0.5`, pela web: editar/subir
   `.github/workflows/native-ios.yml` com o conteúdo local e subir
   os 13 PNGs de `art/` (Add file > Upload files), conferindo os
   tamanhos da lista acima.
2. Conferir leitura de volta (workflow com 0.0.5/build 5/artefato
   0.0.5 e gatilho `art/**`; PNGs com os tamanhos exatos).
3. Só então mergear o PR. O workflow "Native iPhone prototype" deve
   disparar pelo push no `main` e gerar o artefato
   `JujutsuRPG-iOS-0.0.5-unsigned`.
4. Depois: baixar o IPA uma vez, release `jujutsu-rpg-v0.0.5` e loja
   (0.0.5 no topo, 0.0.4 abaixo, 0.0.3 sai — a loja só guarda 2
   versões). Não existe `publish-jujutsu-005.yml` no repo — criar
   copiando o da 0.0.3 ou criar a release manualmente, como na 0.0.4.

## Publicação final — build passou, IPA pendente de download (2026-12-07 18:49)

### Build PASSOU — conferido de forma independente

- Run **#8 (47908540297)**, workflow `native-ios.yml`, merge **4c36d97** (PR #3), na main.
- Página do run conferida em 2026-12-07 18:49 -03: **Status Success**, total **12m34s**, job `test-and-build` **2m30s**.
- Artefatos: `JujutsuRPG-iOS-0.0.5-unsigned` (21,9 MB, digest do ZIP `sha256:e937c79d6cfa2acac0d3a7c05909e15a9d89aa80e459cbd85a42d05379e71aac`) e `JujutsuRPG-iOS-build-logs` (3,77 KB).
- ⚠️ O digest `e937c79d…` é do **ZIP do artefato, não do IPA** — na 0.0.4 o ZIP tinha 22.920.475 bytes e o IPA 23.001.092 bytes, com SHA256 diferente. Não preencher a loja com esse digest.
- Tag `jujutsu-rpg-v0.0.5` **não existe** ainda (404 conferido); nenhuma release 0.0.5 criada.
- Loja conferida agora: Jujutsu RPG ainda na **0.0.4** (build 4, 23.001.092 bytes) com a 0.0.3 abaixo; outros apps intactos (Card Collector 0.1.5, Destinia 0.5.7.42, CompanionStudio 0.2.1).
- Não há IPA 0.0.5 local. O download do artefato exige login (`gh` não está logado aqui, API pública não lista artefatos sem autenticação) — por isso o download é pelo navegador.

### O que foi preparado (só local, nada publicado)

- [PUBLICACAO-0.0.5-PRONTA.md](sandbox://workspace/jujutsu-rpg-0.0.4/PUBLICACAO-0.0.5-PRONTA.md) — padrão da 0.0.4 replicado, entrada nova da 0.0.5 para a source.json com `size` e `sha256` marcados como **A PREENCHER**, e o passo a passo da release + loja. **Não existe `publish-jujutsu-005.yml` no repo** — a release é manual, como na 0.0.4.

### O que FALTA — e precisa do navegador (bloqueio para o agente principal)

Eu, como subagente genérico, não posso operar o navegador nem lançar tarefa de navegador. Para o agente principal arranjar a delegação ao navegador, com login sugyua:

1. **Baixar o IPA UMA vez**, do run #8 (47908540297, https://github.com/sugyua/jujutsu-rpg/actions/runs/47908540297), artefato `JujutsuRPG-iOS-0.0.5-unsigned`, logado como sugyua. Extrair o ZIP local em `~/workspace/jujutsu-rpg-0.0.4/` e **não baixar de novo à toa**. Conferir tamanho real do IPA e SHA256 contra o `SHA256SUMS.txt` de dentro do ZIP (não usar o digest do ZIP).
2. **Criar a release `jujutsu-rpg-v0.0.5`** (prerelease, `--latest=false`, alvo 4c36d97, título "Jujutsu RPG 0.0.5 — gráficos melhorados") com `JujutsuRPG-iOS-0.0.5-unsigned.ipa` + `SHA256SUMS.txt`, **concedendo os arquivos exatos do workspace** à tarefa do navegador (o navegador não sobe arquivo que ele mesmo baixou — lição da 0.0.4).
3. **Editar `sugyua/sugyua-store/source.json`:** 0.0.5 no topo (build 5, size e SHA256 reais), 0.0.4 mantida abaixo, 0.0.3 sai (a loja só guarda 2 versões), outros apps intactos.
4. **Verificar de forma independente:** link cru do IPA retorna 200 com o tamanho certo; source.json mostra 0.0.5 no topo.
5. **Marcio no iPhone:** atualizar a fonte na SideStore, instalar por cima da 0.0.4 sem apagar, testar os gráficos novos (13 sprites, barra de vida fora do sprite).

Nada foi criado, editado ou publicado no GitHub ou na loja nesta fase — só leitura e arquivos locais preparados.
