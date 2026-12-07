# Arte do Jujutsu RPG 0.0.5 — Pixel art original

## Garantia de originalidade

Todos os 13 sprites foram **desenhados do zero, pixel por pixel**, com
retângulos simples, por código Python + PIL. **Nada foi extraído de
anime, jogo, filme ou internet. Nada foi traçado, copiado ou baixado.**
O herói é um garoto genérico (cabelo rosa espetado, uniforme escuro,
faixa vermelha) — não é o desenho de nenhum personagem existente.
Os inimigos são criaturas inventadas. É um projeto de fã; a arte é
100% original para não ter nenhum problema de copyright.

## Os 13 sprites

Todos em `art/`, tamanho **48×48 pixels**, formato **PNG com fundo
transparente (RGBA)**, prontos para o Godot 4.4.1.

| Arquivo | Quem é | Cores principais | Descrição |
|---|---|---|---|
| `yuji.png` | Herói (Yuji, genérico) | Rosa `#ee8794`, azul-marinho `#252942`, vermelho `#c74354`, pele `#e4b8a2` | Garoto de cabelo rosa espetado, uniforme escuro, faixa vermelha na cintura, emblema vermelho no peito |
| `enemy_1.png` | Espírito pequeno — "Bolha sombria" (tipo 0, Maldição) | Roxo `#65527d` / `#806a98`, branco | Corpo redondo roxo flutuante, um olho grande, chifrinhos, bracinhos curtos |
| `enemy_2.png` | Usuário de maldições — "Capuz cinza" (tipo 1, Usuário) | Marrom-avermelhado `#73444d` / `#5a343c`, dourado `#ffd36d` | Figura de capa longa com capuz, rosto escuro com olhos vermelhos, bastão com ponta dourada |
| `enemy_3.png` | Feiticeiro hostil — "Soldado azul" (tipo 2, Feiticeiro) | Azul `#374f75` / `#466491`, dourado `#ffd36d` | Soldado de armadura azul com elmo e viseira, ombreiras, espada na mão |
| `boss_1.png` | Chefe 1 — "Rei Sombra" | Roxo-escuro `#4a3a60`, dourado `#ffd36d`, vermelho `#c82837` | Espírito grande com chifres, corpo largo, dois olhos vermelhos, boca com dentes, cinto dourado |
| `boss_2.png` | Chefe 2 — "General Carmesim" | Vermelho `#8c2834` / `#a0323c`, dourado `#ffd36d` | Guerreiro de armadura vermelha com elmo de crista dourada, capa, espada grande e escudo |
| `enemy_4.png` | Maldição voadora (tipo 3) | Azul-petróleo `#4d6b8a` / `#2c485a`, ciano `#78f0ff` | Criatura alada sem pernas, flutua com asas abertas, olhos brilhantes, presas e garras |
| `enemy_5.png` | Maldição gigante (tipo 4) | Marrom `#6b4d3a` / `#8c6c52`, vermelho | Brutamontes largo, punhos enormes, espinhos nos ombros, olhos vermelhos |
| `enemy_6.png` | Feiticeiro de grau especial (tipo 5) | Vinho `#78323f`, preto, dourado `#ffd36d`, roxo | Manto escuro com faixa dourada, máscara pálida com fenda vermelha, mãos com brilho roxo |
| `npc_gojo.png` | Gojo, o Mentor | Branco `#f0f0f5`, azul-marinho, pele | Cabelo branco espetado, venda preta nos olhos, terno escuro |
| `npc_takuma.png` | Takuma, o Vendedor | Marrom, verde `#3f6b4f`, dourado | Chapéu marrom, barba, avental verde, bolsa de ouro na mão |
| `npc_nanami.png` | Nanami, veterano | Loiro `#e8d27a`, bege, gravata vermelha | Cabelo loiro, óculos, terno bege, maleta marrom |
| `npc_aoi.png` | Aoi, moradora | Castanho, verde, avental branco | Cabelo castanho longo, vestido verde, avental branco |

## Como os tipos da arena usam os sprites

Hoje a arena (`scripts/arena.gd`) tem 3 tipos de inimigo, no campo
`enemy.type`: 0 = Maldição, 1 = Usuário, 2 = Feiticeiro. Cada tipo
ganha um sprite: `enemy_1.png`, `enemy_2.png`, `enemy_3.png`.
Os 2 chefões (`boss_1.png`, `boss_2.png`) são para a meta de 2 chefões
— ainda não há chefe na arena; o código já sabe carregá-los
(`boss_texture(0)` e `boss_texture(1)` em `scripts/pixel_art.gd`).

## Gráficos melhorados — 2026-12-07
- Inimigos tipo 3, 4 e 5 ganharam sprite (`enemy_4/5/6.png`): nenhum
  inimigo fica mais no desenho geométrico.
- Os 4 NPCs ganharam sprite (`npc_gojo/takuma/nanami/aoi.png`), ligados
  em `arena.gd` via `pixel_art.npc_texture(id)`, com fallback geométrico.
- Os 6 sprites da 0.0.4 foram refeitos no mesmo estilo e tamanho 48×48,
  com mais detalhe (sombra no chão, luz e sombra nas roupas, olhos e
  armas mais legíveis).
- Barra de vida do inimigo e do chefe subiu para y −32: o sprite ocupa
  até −24, então a barra (7 px) fica de −32 a −25, sem cobrir nada.

## Paleta geral

Poucas cores por sprite (8 a 16 cores cada), tons chapados, sem
degradê — estilo pixel art clássico, leve e fácil de ler na tela
pequena do celular. O fundo é transparente, então o sprite aparece
sobre o chão da arena sem quadrado em volta.

## Arquivos

- Sprites: `art/yuji.png`, `art/enemy_1.png` a `art/enemy_6.png`,
  `art/boss_1.png`, `art/boss_2.png`, `art/npc_gojo.png`, `art/npc_takuma.png`,
  `art/npc_nanami.png`, `art/npc_aoi.png` (13 no total)
- Gerador: `tools/make_sprites.py` (rode de novo para regenerar todos);
  originais da 0.0.4 guardados em `tools/backup-0.0.4-art/`
- Carregador: `scripts/pixel_art.gd`
- Como ligar na arena: `docs/ARTE-INTEGRACAO.md`
