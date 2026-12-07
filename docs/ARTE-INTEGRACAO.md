# Ligar a pixel art na arena (para o coordenador integrar depois)

> **Não edite `arena.gd` aqui.** Este arquivo só mostra o trecho.
> A integração é feita depois, pelo coordenador, no ramo da 0.0.4.

## O que muda hoje

Hoje a arena desenha os personagens com retângulos, na função
`sprite(at, body, hair, enemy)` de `scripts/arena.gd`, chamada em
`_draw()` para o herói e para cada inimigo. A pixel art troca esse
desenho por texturas, mas **mantém o desenho antigo como segurança**:
se um PNG faltar, o jogo continua com os retângulos de antes.

## Passo 1 — carregar no `_ready()` da arena

No começo de `_ready()`, depois de `Controls.setup()`:

```gdscript
const PixelArt = preload("res://scripts/pixel_art.gd")
var pixel_art: PixelArt

func _ready() -> void:
	# ... código que já existe ...
	pixel_art = PixelArt.new()
	var loaded: int = pixel_art.preload_all()
	print("Pixel art: %d/6 sprites" % loaded)
```

## Passo 2 — trocar o desenho em `_draw()`

Onde hoje está (herói):

```gdscript
sprite(pos, Color("252942"), Color("ee8794"))
```

Trocar por:

```gdscript
var hero_tex: Texture2D = pixel_art.get_texture("yuji")
if hero_tex != null:
	PixelArt.draw_sprite(self, pos, hero_tex)
else:
	sprite(pos, Color("252942"), Color("ee8794"))
```

Onde hoje está (inimigos, dentro do `for enemy in enemies`):

```gdscript
sprite(p, [Color("65527d"), Color("73444d"), Color("374f75")][kind], Color("b2a0c1"), true)
```

Trocar por:

```gdscript
var enemy_tex: Texture2D = pixel_art.enemy_texture(kind)
if enemy_tex != null:
	PixelArt.draw_sprite(self, p, enemy_tex)
else:
	sprite(p, [Color("65527d"), Color("73444d"), Color("374f75")][kind], Color("b2a0c1"), true)
```

## Passo 3 — chefões (quando existirem)

Quando a arena tiver chefões, o sprite é:

```gdscript
var boss_tex: Texture2D = pixel_art.boss_texture(0)  # 0 = Rei Sombra, 1 = General Carmesim
if boss_tex != null:
	PixelArt.draw_sprite(self, boss_pos, boss_tex)
```

## Detalhes

- Sprites de 48×48, desenhados centrados na posição do personagem
  (o desenho antigo ocupava uns 28×35, então o sprite novo é um
  pouco maior — conferir no teste se não cobre a barra de vida, que
  fica 25 px acima do inimigo).
- Para virar o sprite conforme a direção do herói, usar
  `PixelArt.draw_sprite_flipped(self, pos, hero_tex, facing.x < 0, -camera)`
  (o `-camera` é para o desenho não perder o deslocamento da câmera).
- Não precisa mexer em `scenes/arena.tscn`: os PNGs são carregados
  por código, não pela cena.
- Se algum PNG não carregar, `preload_all()` devolve menos que 6 e
  o jogo segue com os retângulos — nada trava.
