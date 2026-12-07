# Feitiços e som — Jujutsu RPG 0.0.4 (itens 9 e 10)

> **Aviso: nada disto foi testado no iPhone nem no PC.** O som nunca foi
> ouvido e os atalhos no controle nunca foram apertados de verdade.
> Só o teste no iPhone (e no PC, com DualSense) dirá se soa bem e se
> os botões fazem o que está escrito aqui.

## Os 8 feitiços

| # | Feitiço | Desbloqueia | Custo (EA) | Recarga | O que faz |
|---|---------|-------------|------------|---------|-----------|
| 1 | Punho Divergente | Nível 1 | 10 | 0,55 s | Soco duplo. Dano 1.7x + 0.2x por nível de feitiço, alcance 76. Já existia na 0.0.3. |
| 2 | Reforço Amaldiçoado | Nível 2 | 12 | 6 s | +40% de dano por 6 s. Já existia na 0.0.3. |
| 3 | Black Flash | Nível 3 | 0 | — | Acerte o ataque na janela 0,08–0,22 s do combo: 2,5x de dano. Sem botão próprio. Já existia na 0.0.3. |
| 4 | Técnica Reversa | Nível 4 | 20 | 12 s | Cura 50% do HP máximo. |
| 5 | Ataque à Alma | Nível 5 | 15 | 4 s | 2,0x de dano, alcance 64. |
| 6 | Manipulação de Sangue | Nível 7 | 18 | 8 s | 1,2x de dano + sangramento (6 de dano/s por 5 s), alcance 90. |
| 7 | Santuário Malevolente | Nível 9 | 30 | 15 s | 1,8x de dano em área (raio 120) ao redor de Yuji. |
| 8 | Expansão de Domínio | Nível 12 | 50 | 60 s | Por 10 s, golpes dão 2,0x de dano; inimigos próximos sofrem 1,5x. |

Regras em `scripts/spells.gd`: custo em energia amaldiçoada (a mesma
reserva `s.ea` de `rpg.gd`), recarga por feitiço, desbloqueio por nível
do personagem, Punho Divergente crescendo com `s.spell_level`.

## Atalhos no controle (Controller First)

DualSense no PC e GameSir X5 Lite no iPhone. 4 atalhos equipáveis:

| Slot | Botão | Padrão |
|------|-------|--------|
| 1 | L1 / LB | Punho Divergente |
| 2 | R1 / RB | Reforço Amaldiçoado |
| 3 | L2 / LT | Técnica Reversa |
| 4 | R2 / RT | Ataque à Alma |

- **Domínio (nº 8):** L2 + R2 juntos (janela de 0,25 s). Não ocupa slot,
  para não disparar por acidente ao usar os feitiços 3 e 4.
- **Black Flash (nº 3):** sem botão — é por timing, como na 0.0.3.
- **Troca de atalhos:** Manipulação de Sangue e Santuário entram no
  lugar de Punho Divergente e Ataque à Alma quando o jogador equipar
  (`Spells.equip_slot`). Menu de feitiços navegável pelo controle.
- **Teclado (PC):** 1–4 lançam os slots 1–4; o domínio continua sendo
  L2+R2 no controle (sem atalho de teclado por enquanto).
- **O que já existia na 0.0.3 e NÃO muda:** Punho Divergente na tecla 3
  / analógico direito para a esquerda, Reforço na tecla 4 / analógico
  direito para a direita. O novo mapeamento L1/R1/L2/R2 é a proposta
  para o coordenador ligar em `controls.gd` (ver integração abaixo).

## Som e música (item 10)

Tudo gerado em código (`scripts/audio.gd`, `AudioStreamGenerator`):
nenhum arquivo de áudio, nenhuma música com copyright, nada extraído
de outro jogo.

- **Efeitos (12):** ataque, pesado, acerto, esquiva, Black Flash,
  feitiço, cura, subir de nível, poção, domínio, clique de menu, erro.
- **Trilha:** progressão original Lá menor – Fá – Dó – Sol, em arpejo,
  2 s por acorde, volume baixo (0,25) para não cobrir os efeitos.
- **DESLIGADO por padrão.** O jogo começa em silêncio, como na 0.0.3.
  Para ligar: menu de ajustes → "Som: ligado" (ou `audio.set_enabled(true)`
  no código). Volume 0 a 1 (padrão 0,7); música tem liga/desliga próprio
  (`set_music_enabled`).

## Arquivos criados (só estes 4)

- `scripts/spells.gd` — regras dos 8 feitiços, recargas, slots, domínio.
- `scripts/audio.gd` — som e música gerados em código, desligados por padrão.
- `tests/test_spells_audio.gd` — testes de lógica (rodar com
  `godot --headless -s tests/test_spells_audio.gd`).
- `docs/FEITICOS-SOM.md` — este documento.

Nenhum arquivo existente foi editado (`arena.gd`, `rpg.gd` e
`controls.gd` continuam iguais aos da 0.0.3).

## Integração (para o coordenador ligar depois — NÃO aplicar aqui)

### 1. `controls.gd` — novas ações no `setup()`

```gdscript
bind("spell_1", [KEY_1], [JOY_BUTTON_LEFT_SHOULDER])
bind("spell_2", [KEY_2], [JOY_BUTTON_RIGHT_SHOULDER])
bind("spell_3", [KEY_3], [JOY_BUTTON_LEFT_TRIGGER])
bind("spell_4", [KEY_4], [JOY_BUTTON_RIGHT_TRIGGER])
```

Atenção: hoje `hp` usa L1/tecla 1 e `ea` usa R1/tecla 2. Ao ligar os
atalhos de feitiço, mover as poções para o D-pad (cima = HP, baixo = EA),
como propõe o GAME_DESIGN.md, ou escolher outros botões com o Marcio.
Não ligar os dois mapeamentos ao mesmo tempo no mesmo botão.

### 2. `arena.gd` — carregar os módulos e o estado

```gdscript
const Spells = preload("res://scripts/spells.gd")
const AudioBank = preload("res://scripts/audio.gd")
var audio: Node
var spell_cooldowns: Dictionary = {}
var spell_slots: Array = []
var l2_time := -99.0
var r2_time := -99.0
```

No `_ready()`, depois de carregar `s`:

```gdscript
audio = AudioBank.new()
add_child(audio)  # som nasce DESLIGADO; o menu de ajustes liga
spell_cooldowns = Spells.fresh_cooldowns()
spell_slots = Spells.fresh_slots()
```

### 3. `arena.gd` — lançar feitiços no `_physics_process()`

No lugar dos blocos atuais de `divergent` e `reinforce` (ou junto a
eles, durante a transição), e antes do `update_enemies(dt)`:

```gdscript
Spells.tick_cooldowns(spell_cooldowns, dt)
if action_pressed("spell_1"):
    _cast_slot(0)
if action_pressed("spell_2"):
    _cast_slot(1)
if action_pressed("spell_3"):
    l2_time = Time.get_ticks_msec() / 1000.0
    _cast_slot(2)
if action_pressed("spell_4"):
    r2_time = Time.get_ticks_msec() / 1000.0
    _cast_slot(3)
if Spells.domain_chord(l2_time, r2_time):
    _cast_spell("domain")
```

Funções novas em `arena.gd`:

```gdscript
func _cast_slot(i: int) -> void:
    _cast_spell(String(spell_slots[i]))

func _cast_spell(spell_id: String) -> void:
    var res: Dictionary = Spells.cast(spell_id, s, spell_cooldowns)
    if not bool(res.ok):
        audio.play_sfx("error")
        say(String(res.motivo))
        return
    var fx: Dictionary = res.efeito
    audio.play_sfx("spell")
    match String(fx.tipo):
        "golpe", "area":
            hit(float(fx.mult), float(fx.alcance), Color("9e86ff"), String(fx.nome))
        "buff":
            reinforce_time = float(fx.duracao)
            say("Reforço amaldiçoado: +40% de dano.")
        "cura":
            s.hp = mini(RPG.max_hp(s), int(s.hp) + RPG.max_hp(s) * int(fx.cura_pct) / 100)
            audio.play_sfx("heal")
            say("Técnica Reversa: ferimentos fechados.")
        "sangramento":
            hit(float(fx.mult), float(fx.alcance), Color("ff667b"), String(fx.nome))
            # TODO (update de monstros): aplicar dano_dot por fx.duracao
        "dominio":
            audio.play_sfx("domain")
            say("Expansão de Domínio!")
            # TODO: aplicar mult 2.0x por fx.duracao (buff como reinforce_time)
```

Efeitos sonoros nos pontos que já existem em `arena.gd`:

```gdscript
# ataque normal / pesado: audio.play_sfx("attack") / ("heavy")
# Black Flash: audio.play_sfx("black_flash")
# esquiva (dash): audio.play_sfx("dodge")
# inimigo derrotado em hit(): audio.play_sfx("hit")
# poção usada: audio.play_sfx("potion") — nível up: audio.play_sfx("level_up")
```

### 4. Menu de ajustes — ligar o som

Adicionar ao menu de pausa uma linha "Som: desligado/ligado" que chama
`audio.toggle()` e mostra o estado, e outra "Música: desligada/ligada"
que chama `audio.set_music_enabled(...)`. Guardar a preferência no save
(chave nova opcional, ex.: `s.audio_on`), para o som continuar ligado
depois de fechar e abrir o jogo.

## O que FALTA testar (só no iPhone / PC, com o jogo rodando)

1. **O som soa bem?** Nunca foi ouvido. Ligar o som no iPhone e ouvir
   cada efeito e a trilha: volume, chiado, atraso, trilha repetitiva.
2. **Atalhos no controle de verdade:** DualSense no PC e GameSir X5 Lite
   no iPhone — L1/R1/L2/R2 lançam os feitiços certos? L2+R2 abre o
   domínio sem disparar os feitiços 3 e 4 por acidente?
3. **Black Flash continua funcionando** com a janela 0,08–0,22 s.
4. **Punição de EA:** lançar sem energia mostra a mensagem e não gasta nada.
5. **Salvar/carregar:** recargas zeram ao carregar (esperado); slots
   equipados precisam ser salvos quando o menu de feitiços existir.
