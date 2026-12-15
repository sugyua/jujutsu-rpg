# Dados do jogo — onde vivem e como adicionar

Guia de JUJ-12 (2026-12-15), conferido contra a `main` da 0.0.5.
Não há banco de dados nem arquivos de dados separados (JSON/CSV/.tres):
**todos os dados do jogo são constantes GDScript** nos módulos de
`scripts/`, e `scripts/arena.gd` só lê essas tabelas e monta a cena.
Editar dado = editar a constante no módulo certo, sem tocar na arena.

> **Não existem cartas neste jogo.** O Card Collector foi removido na
> 0.0.4 e vive no repositório `card-collector`. Aqui, "item" é luva
> (ver §2) e poção; não há tabela de cartas para documentar.

## 1. Mapa rápido: dado → arquivo

| Dado | Arquivo | Constante |
|---|---|---|
| Atributos, nível/XP, HP/EA, dano, itens, poções, save novo | `scripts/rpg.gd` | `MAX_LEVEL`, `ATTRS`, `RARITIES`/`WEIGHTS`/`NAMES`, `fresh()` |
| Mapas (tamanho, paredes, spawns, portais, NPCs, chefe) | `scripts/maps.gd` | `MAPS`, `ORDER` |
| Inimigos comuns (tipos 0–5, nomes, cores) | `scripts/arena.gd` | `CATEGORIES`, `COLORS` (+ fórmulas, §4) |
| Chefões | `scripts/bosses.gd` | `BOSSES` |
| Missões | `scripts/quests.gd` | `QUESTS` |
| NPCs (posição, falas, loja, missões oferecidas) | `scripts/npcs.gd` | `NPCS` |
| Feitiços | `scripts/spells.gd` | `SPELLS`, `DEFAULT_SLOTS` |
| Sprites | `art/*.png` + `scripts/pixel_art.gd` | `enemy_1..6.png`, `boss_1..2.png`, `npc_*.png`, `yuji.png` |
| Cenas | `scenes/*.tscn` | `arena.tscn`, `map_forest.tscn`, `map_city.tscn` (casca fina; a lógica é `arena.gd`) |

Os ids são a cola entre as tabelas: mapa referencia NPC e chefe por id
(`"npcs": ["gojo", "takuma"]`, `"boss": "mahito"`), missão referencia
NPC (`"giver"`), mapa (`"target_map"`), chefe (`"target_boss"`) e a
missão anterior (`"requires"`), e o NPC lista as missões que oferece
(`"quests"`). Renomear um id exige atualizar todas as referências —
não há verificação automática disso além dos testes existentes.

## 2. Stats do jogador e itens (`scripts/rpg.gd`)

- Nível máximo 20 (`MAX_LEVEL`); 5 atributos (`ATTRS`): força,
  agilidade, vitalidade, energia, controle — todos começam em 3
  (`fresh()`), HP 115 / EA 65, 3 poções de cada, bolsa vazia.
- Fórmulas (funções estáticas, não tabela): `max_hp = 70 +
  vitalidade*15 + (nível-1)*8`; `max_ea = 35 + energia*10 +
  (nível-1)*4`; `xp_needed(nível) = (nível+2+nível²/10)² + 20`;
  `damage = 8 + força*2 + nível*2 + power da luva equipada`.
  Subir de nível dá +3 pontos de atributo e +1 ponto de feitiço e
  restaura HP/EA (`grant_xp`).
- **Itens são só luvas**, geradas por sorteio, não catalogadas:
  6 raridades (`RARITIES`: Comum…Grau especial) com pesos
  `WEIGHTS = [5500, 2500, 1200, 600, 180, 20]` em 10.000 e nomes em
  `NAMES` ("Luvas simples" … "Punhos de grau especial"). Um item no
  save é só `{"tier": 0–5, "power": n}`; `roll_item()` sorteia o tier
  e `power = nível + tier*3 + 1..3`. Bolsa máxima 40 itens
  (`valid()`), venda `5 + power*2` G (`sell()`).
- Poções: HP cura 60, EA restaura 40 (`consume()`); comprar custa
  15 G cada, teto 999 (`buy()`).
- `fresh()` é o save novo e `ensure_progress()` completa saves
  antigos com os campos novos sem apagar nada. **Campo novo no save
  entra nos dois lugares** (e em `valid()` se precisar de trava).

Adicionar uma raridade nova é a mudança mais invasiva daqui:
`RARITIES`, `WEIGHTS` (somando 10.000) e `NAMES` crescem juntos,
`valid_item()` trava `tier` em 0–5 e `min_tier` dos chefões/missões
passa a poder usar o tier novo. Saves antigos continuam válidos.

## 3. Mapas (`scripts/maps.gd`)

3 mapas em `MAPS`, na ordem de `ORDER`: `training` (Campo de Treino,
1120×720, 9 inimigos), `forest` (Floresta Amaldiçoada, 1280×800,
12 inimigos, chefe `mahito`) e `city` (Cidade em Ruínas, 1280×800,
12 inimigos, chefe `jogo`). Cada mapa declara `name`, `scene`,
`size`, `spawn`, `camp`, `ground` (cor), `walls` (lista de `Rect2`),
`enemies` (lista de `{"type", "x", "y"}`), `portals`
(`{"to", "pos", "label", "min_level"}`), `npcs` (ids) e `boss` (id
ou `""`). Portal só bloqueia por nível mínimo (`travel_to()`):
floresta pede nível 2, cidade nível 5; voltar é sempre livre.

A cena é sempre `arena.gd` lendo `s.map_id` — o `.tscn` de cada mapa
é só a casca. Mapa novo precisa de: entrada em `MAPS` + `ORDER`,
um `.tscn` novo (cópia de um existente apontando para `arena.gd`),
portal de ida num mapa existente e de volta no novo, e NPC/chefe
referenciados existindo em `npcs.gd`/`bosses.gd`.

## 4. Inimigos comuns (`scripts/arena.gd` + spawns em `maps.gd`)

Não há tabela de inimigos: o **tipo é um número de 0 a 5** no spawn
do mapa, e tudo deriva dele por fórmula em `arena.gd`:

| Tipo | Nome (`CATEGORIES`) | HP `45+tipo*25` | Dano `7+tipo*4` | Velocidade `48+tipo*12` | XP `18+tipo*12` |
|---|---|---|---|---|---|
| 0 | Espírito amaldiçoado | 45 | 7 | 48 | 18 |
| 1 | Usuário de maldições | 70 | 11 | 60 | 30 |
| 2 | Feiticeiro hostil | 95 | 15 | 72 | 42 |
| 3 | Maldição voadora | 120 | 19 | 84 | 54 |
| 4 | Maldição gigante | 145 | 23 | 96 | 66 |
| 5 | Feiticeiro de grau especial | 170 | 27 | 108 | 78 |

Cor em `COLORS[tipo]`, sprite em `art/enemy_<tipo+1>.png` (via
`pixel_art.enemy_texture()`; sem PNG, desenha o retângulo provisório).
Ao morrer: XP da tabela, drop de ouro `8..16 + tipo*5`, 55% de chance de
luva (`roll_item`) e 25% de poção HP ou EA; renasce no ponto de origem após
8 s. **Tipo 6 não existe**: criá-lo exige nome em `CATEGORIES`, cor
em `COLORS`, sprite `enemy_7.png` e conferir as fórmulas — os spawns
atuais usam os 6 tipos (treino 0–2, floresta 0/1/3/4, cidade 1/2/5).

## 5. Chefões (`scripts/bosses.gd`)

2 chefões em `BOSSES`: `mahito` (floresta, HP 600, dano 18, XP 400,
ouro 300, loot mínimo tier 3/Épico) e `jogo` (cidade, HP 900,
dano 24, XP 800, ouro 600, tier mínimo 4/Lendário). Campos: `name`,
`title`, `map`, `pos`, `hp`, `damage`, `speed`, `xp`, `gold`,
`min_tier`, `attacks` (nomes exibidos) e `color`. Recompensa grande
só na 1ª vitória por save (`s.bosses_defeated`); depois, XP 120 /
ouro 80 por farm. Chefe novo: entrada em `BOSSES`, `"boss": "<id>"`
no mapa dele, sprite `art/boss_<n>.png` se quiser arte própria — e,
se tiver missão, `target_boss` em `quests.gd`.

## 6. Missões e NPCs (`scripts/quests.gd`, `scripts/npcs.gd`)

6 missões em `QUESTS` (`q1_treino` … `q6_cacador`), em cadeia por
`requires` (q1→q2→q3→q4→q5; q6 solta). Campos: `id`, `name`,
`giver` (id do NPC), `map`, `kind` (`kills` = derrotar N num mapa,
`boss` = derrotar o chefe, `total_kills` = N em qualquer mapa),
`target`, `target_map`, `target_boss`, `xp`, `gold`, `item_tier`
(-1 = sem item; senão raridade mínima da luva), `requires` e `text`.
Estado no save: `s.quests[id]` = `locked`/`active`/`done`/`claimed`
e `s.quest_progress[id]` = contador.

4 NPCs em `NPCS`: `gojo` (mentor, treino, oferece q1+q6), `takuma`
(comerciante, treino, `shop: true` — usa `buy`/`sell` de `rpg.gd`),
`nanami` (floresta, q2+q3) e `aoi` (cidade, q4+q5). Campos: `id`,
`name`, `role`, `map`, `pos`, `shop`, `quests` (ids oferecidos) e
`lines` (falas). O NPC aparece no mapa pelo campo `map` dele **e**
precisa estar listado em `npcs` do mapa em `maps.gd` — os dois
lados têm de concordar.

## 7. Feitiços (`scripts/spells.gd`)

8 feitiços em `SPELLS`: `divergent`, `reinforce`, `black_flash`,
`reverse`, `soul`, `blood`, `shrine`, `domain` (desbloqueio por
nível 1, 2, 3, 4, 5, 7, 9, 12). Campos: `id`, `nome`, `descricao`,
`ea` (custo), `recarga` (s), `nivel`, `tipo` (`golpe`, `buff`,
`timing`, `cura`, `sangramento`, `area`, `dominio`), `mult`,
`alcance`, `duracao`, `cura`, `dano_dot` e `atalho`. Os 4 slots
equipáveis (L1/R1/L2/R2) começam em `DEFAULT_SLOTS`; domínio é o
acorde L2+R2 e Black Flash é timing — nenhum dos dois ocupa slot
(`equip_slot()` recusa). A tabela só descreve a regra: quem aplica o
efeito é `arena.gd` a partir do dicionário de `Spells.cast()`, então
**tipo de efeito novo exige código novo na arena**, não só a linha
na tabela. Detalhes em `docs/FEITICOS-SOM.md`.

## 8. Exemplo completo: adicionar uma missão nova

Missão "q7_farm": derrotar 15 inimigos na floresta, dada pelo Gojo
depois da q6, recompensa 350 XP + 180 G + luva tier mínimo 2.
São **duas edições**, nenhuma na arena:

1. Em `scripts/quests.gd`, acrescentar ao fim de `QUESTS`:

```gdscript
{
    "id": "q7_farm",
    "name": "Farm na Floresta",
    "giver": "gojo",
    "map": "training",
    "kind": "kills",
    "target": 15,
    "target_map": "forest",
    "target_boss": "",
    "xp": 350,
    "gold": 180,
    "item_tier": 2,
    "requires": "q6_cacador",
    "text": "Derrote 15 inimigos na Floresta Amaldicoada."
},
```

2. Em `scripts/npcs.gd`, no NPC `gojo`, incluir o id na lista que ele
   oferece: `"quests": ["q1_treino", "q6_cacador", "q7_farm"]`.
   Sem isso a missão existe mas ninguém a oferece.

Nada mais: o estado nasce `locked` (ausente em `s.quests`), o
progresso conta sozinho em `progress_on_kill()` porque `kind` é
`kills` com `target_map` válido, e a recompensa sai de `complete()`.
Save antigo não quebra — missão nova simplesmente não está no save.
Para conferir: `godot --headless --path . --script
res://tests/test_rpg.gd` e o smoke de cenas (comandos no README),
mais `gdlint`/`gdformat --check` do CI. Jogar até aceitar/entregar a
missão continua sendo conferência manual no aparelho.

O mesmo padrão vale para os outros dados: inimigo novo no mapa é
uma linha `{"type": 3, "x": 500, "y": 200}` em `enemies` do mapa
(posição dentro de `size` e fora das `walls`); NPC novo é uma
entrada em `NPCS` + o id em `npcs` do mapa; feitiço de tipo já
existente é uma entrada em `SPELLS` (e, se for padrão, em
`DEFAULT_SLOTS`).

## 9. Armadilhas conhecidas

- Id digitado errado não dá erro na abertura: `get_map()` cai para
  `training`, `get_boss()`/`get_npc()`/`get_quest()` devolvem `{}` e
  o conteúdo some em silêncio. Conferir ids ao editar.
- `arena.gd` ainda guarda constantes antigas do mapa de treino
  (`MAP_SIZE`, `CAMP`, `WALLS`) usadas como valor inicial antes de
  `setup_map()` ler `maps.gd` — a fonte que vale em jogo é
  `maps.gd`; não editar só as constantes da arena esperando efeito.
- Texto de dado (nomes, falas, descrições) está em português sem
  acento em vários módulos antigos (`bosses.gd`, `maps.gd`,
  `npcs.gd`, `quests.gd`) e com acento em `spells.gd`/`arena.gd`.
  Seguir o estilo do arquivo editado; padronizar é tarefa separada.
- Balanceamento não tem teste: os testes cobrem regras
  (`tests/test_rpg.gd`, `tests/test_spells_audio.gd`) e abertura das
  cenas (`tests/test_cenas.gd`), não se o número novo é justo.
  Número novo se prova jogando.
