# Arte do Jujutsu RPG 0.0.4 — Pixel art original

## Garantia de originalidade

Todos os 6 sprites foram **desenhados do zero, pixel por pixel**, com
retângulos simples, por código Python + PIL. **Nada foi extraído de
anime, jogo, filme ou internet. Nada foi traçado, copiado ou baixado.**
O herói é um garoto genérico (cabelo rosa espetado, uniforme escuro,
faixa vermelha) — não é o desenho de nenhum personagem existente.
Os inimigos são criaturas inventadas. É um projeto de fã; a arte é
100% original para não ter nenhum problema de copyright.

## Os 6 sprites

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

## Como os tipos da arena usam os sprites

Hoje a arena (`scripts/arena.gd`) tem 3 tipos de inimigo, no campo
`enemy.type`: 0 = Maldição, 1 = Usuário, 2 = Feiticeiro. Cada tipo
ganha um sprite: `enemy_1.png`, `enemy_2.png`, `enemy_3.png`.
Os 2 chefões (`boss_1.png`, `boss_2.png`) são para a meta de 2 chefões
— ainda não há chefe na arena; o código já sabe carregá-los
(`boss_texture(0)` e `boss_texture(1)` em `scripts/pixel_art.gd`).

## Paleta geral

Poucas cores por sprite (8 a 16 cores cada), tons chapados, sem
degradê — estilo pixel art clássico, leve e fácil de ler na tela
pequena do celular. O fundo é transparente, então o sprite aparece
sobre o chão da arena sem quadrado em volta.

## Arquivos

- Sprites: `art/yuji.png`, `art/enemy_1.png`, `art/enemy_2.png`,
  `art/enemy_3.png`, `art/boss_1.png`, `art/boss_2.png`
- Carregador: `scripts/pixel_art.gd`
- Como ligar na arena: `docs/ARTE-INTEGRACAO.md`
