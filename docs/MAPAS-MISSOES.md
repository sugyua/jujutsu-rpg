# Mapas, chefões, missões e NPCs — Jujutsu RPG 0.0.4

Action RPG clássico estilo Destinia: visão superior, explorar, missão, loot
e voltar para farmar. Não é arena nem jogo de luta.

## Os 3 mapas

| Mapa | Cena | Tamanho | Inimigos | Portal | Nível p/ entrar |
|---|---|---|---|---|---|
| 1. Campo de Treino | `scenes/arena.tscn` | 1120×720 | 9 (tipos 0–2, os 3 de sempre) | Leste → Floresta | 1 (começo) |
| 2. Floresta Amaldiçoada | `scenes/map_forest.tscn` | 1280×800 | 12 (tipos 0, 1, 3, 4) | Oeste → Treino; Leste → Cidade | 2 (Floresta), 5 (Cidade) |
| 3. Cidade em Ruínas | `scenes/map_city.tscn` | 1280×800 | 12 (tipos 1, 2, 5) | Oeste → Floresta | 5 |

Como trocar de mapa: andar até o círculo azul do portal e apertar o botão
de interagir (E / Y / △). Se o nível for baixo demais, o jogo avisa qual
nível falta. Dá para voltar sempre, para farmar. O mapa atual fica salvo
(`s.map_id`) e o HUD mostra o nome do mapa.

Tipos de inimigos (a meta é 6): 0 Maldição, 1 Usuário, 2 Feiticeiro (os 3
que já existiam) + 3 Voadora, 4 Gigante, 5 Especial (novos, na Floresta
e na Cidade). O combate é o mesmo: ataque leve/pesado, esquiva, Black
Flash, Punho Divergente e Reforço não mudaram.

## Os 2 chefões (`scripts/bosses.gd`)

| Chefe | Onde | HP | Dano | Ataques | Recompensa (1ª vitória) |
|---|---|---|---|---|---|
| Mahito | Floresta | 600 | 18 | Golpe distorcido, Transfiguração, Onda de maldição | 400 XP, 300 G, item Épico+ |
| Jogo | Cidade | 900 | 24 | Chama amaldiçoada, Meteoro de lava, Erupção | 800 XP, 600 G, item Lendário+ |

O chefe persegue o jogador, prepara o golpe (aviso na tela) e bate forte
de perto. Ele volta a aparecer ao entrar no mapa dele, para farmar — mas
a recompensa grande só vale na 1ª vitória de cada save. Depois disso, a
vitória dá só 120 XP e 80 G. Derrotar o chefe conta para a missão dele.

## As 6 missões (`scripts/quests.gd`)

Em cadeia: cada missão pede a anterior entregue, menos a 1 e a 6.

| Missão | Quem dá | Objetivo | Recompensa |
|---|---|---|---|
| 1. Treino de Yuji | Gojo (Treino) | Derrotar 5 inimigos no Treino | 100 XP, 50 G |
| 2. Limpar a Floresta | Nanami (Floresta) | Derrotar 10 inimigos na Floresta | 250 XP, 120 G, item Raro+ |
| 3. O Chefe da Floresta | Nanami (Floresta) | Derrotar Mahito | 400 XP, 300 G, item Épico+ |
| 4. Socorro na Cidade | Aoi (Cidade) | Derrotar 8 inimigos na Cidade | 300 XP, 150 G, item Raro+ |
| 5. O Vulcão Vivo | Aoi (Cidade) | Derrotar Jogo | 800 XP, 600 G, item Lendário+ |
| 6. Caçador de Maldições | Gojo (Treino) | Derrotar 30 inimigos no total | 500 XP, 200 G, item Raro+ |

Como funciona: fale com o NPC, aceite a missão, jogue, e volte ao mesmo
NPC para entregar quando estiver pronta. O progresso aparece no menu
pausa → Missões. A recompensa respeita o nível máximo 20 e a bolsa de
40: com a bolsa cheia, o item vira ouro.

## Os 4 NPCs (`scripts/npcs.gd`)

| NPC | Onde | Papel |
|---|---|---|
| Gojo Satoru | Campo de Treino | Mentor; dá as missões 1 e 6 |
| Takuma, o Vendedor | Campo de Treino | **Comerciante**: compra poções HP/EA por 15 G e vende os itens da bolsa (mesmo comércio de antes) |
| Nanami Kento | Floresta Amaldiçoada | Feiticeiro veterano; dá as missões 2 e 3 |
| Aoi, moradora | Cidade em Ruínas | Conta a história da cidade; dá as missões 4 e 5 |

Perto de um NPC, o botão de interagir abre a conversa em vez da bolsa.
Na conversa dá para ler as falas, aceitar e entregar missões, e (só com
o Takuma) abrir o comércio.

## O que mudou no código antigo

- `scripts/arena.gd` (508 → 702 linhas): base copiada do GitHub e estendida.
  O combate, a progressão, o save e os controles não foram apagados — só
  ganharam troca de mapa, chefe, NPC e menu de missões.
- `scripts/rpg.gd` (127 → 143 linhas): `fresh()` ganha `map_id`, `quests`,
  `quest_progress`, `bosses_defeated` e `boss_kills`; função nova
  `ensure_progress()` preenche esses campos em saves antigos sem apagar
  nada. Nível máximo 20, 5 atributos e 6 raridades não mudaram.
- `scenes/arena.tscn`: cópia exata da base (mapa 1, treino).
- Arquivos novos: `scripts/maps.gd`, `scripts/bosses.gd`,
  `scripts/quests.gd`, `scripts/npcs.gd`, `scenes/map_forest.tscn`,
  `scenes/map_city.tscn` e este documento.

## Falta testar (iPhone/PC, jogando de verdade)

Nada aqui foi executado nem compilado — só lido de volta e conferido.
No iPhone/PC, testar: entrar na Floresta no nível 2 e na Cidade no
nível 5 (e ver o aviso de nível baixo); voltar pelos portais; falar com
os 4 NPCs; comprar e vender com o Takuma; aceitar, avançar e entregar
as 6 missões; enfrentar Mahito e Jogo (dano, aviso do golpe, loot da
1ª vitória e repetição para farmar); carregar um save antigo da 0.0.3
e confirmar que nada se perde e o jogo abre no Treino.
