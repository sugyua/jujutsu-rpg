extends RefCounted
## PixelArt — carrega e desenha os sprites originais do Jujutsu RPG 0.0.4.
##
## ARTE ORIGINAL: todos os 13 PNGs em res://art/ foram desenhados do zero,
## pixel por pixel, com formas simples (retangulos). NADA foi extraido de
## anime, jogo, filme ou internet. Nao ha traco, copia nem imagem de
## personagem existente: o heroi e um garoto generico de cabelo rosa e
## uniforme escuro, e os inimigos sao criaturas inventadas (bolha roxa,
## figura de capuz, soldado de armadura, dois chefes). Projeto de fa:
## a arte e 100% original para evitar qualquer problema de copyright.
## Ver docs/ARTE.md para a lista completa e as paletas.
##
## Como funciona: a arena hoje desenha os personagens com retangulos
## (funcao sprite() em arena.gd). Este arquivo oferece a troca por
## texturas: carrega os PNGs uma vez e desenha com draw_texture_rect.
## Se um PNG faltar ou falhar, devolve null e a arena continua usando
## o desenho geometrico antigo — o jogo nunca trava por causa da arte.

const SPRITE_SIZE := Vector2(48, 48)

## Caminhos das texturas originais.
const PATHS := {
	"yuji": "res://art/yuji.png",
	"enemy_1": "res://art/enemy_1.png",
	"enemy_2": "res://art/enemy_2.png",
	"enemy_3": "res://art/enemy_3.png",
	"boss_1": "res://art/boss_1.png",
	"boss_2": "res://art/boss_2.png",
	"enemy_4": "res://art/enemy_4.png",
	"enemy_5": "res://art/enemy_5.png",
	"enemy_6": "res://art/enemy_6.png",
	"npc_gojo": "res://art/npc_gojo.png",
	"npc_takuma": "res://art/npc_takuma.png",
	"npc_nanami": "res://art/npc_nanami.png",
	"npc_aoi": "res://art/npc_aoi.png",
}

## Nomes dos 6 tipos de inimigo da arena (arena.gd usa enemy.type
## 0..5: 0 Maldicao, 1 Usuario, 2 Feiticeiro, 3 Voadora, 4 Gigante,
## 5 Especial) e dos 2 chefoes.
const ENEMY_TEXTURES := ["enemy_1", "enemy_2", "enemy_3", "enemy_4", "enemy_5", "enemy_6"]

## Sprite de cada NPC pelo id de npcs.gd (gojo, takuma, nanami, aoi).
const NPC_TEXTURES := {
	"gojo": "npc_gojo",
	"takuma": "npc_takuma",
	"nanami": "npc_nanami",
	"aoi": "npc_aoi",
}
const BOSS_TEXTURES := ["boss_1", "boss_2"]

var _cache: Dictionary = {}


## Carrega um sprite pelo nome ("yuji", "enemy_1", "npc_gojo", ...). Devolve a
## Texture2D ou null se o arquivo nao existir / nao carregar.
func get_texture(sprite_name: String) -> Texture2D:
	if _cache.has(sprite_name):
		return _cache[sprite_name]
	if not PATHS.has(sprite_name):
		return null
	var tex: Texture2D = load(PATHS[sprite_name])
	_cache[sprite_name] = tex
	return tex


## Sprite do inimigo pelo tipo da arena (0..5).
func enemy_texture(enemy_type: int) -> Texture2D:
	if enemy_type < 0 or enemy_type >= ENEMY_TEXTURES.size():
		return null
	return get_texture(ENEMY_TEXTURES[enemy_type])


## Sprite do chefe pelo indice (0 ou 1).
func boss_texture(boss_index: int) -> Texture2D:
	if boss_index < 0 or boss_index >= BOSS_TEXTURES.size():
		return null
	return get_texture(BOSS_TEXTURES[boss_index])


## Sprite do NPC pelo id ("gojo", "takuma", "nanami", "aoi").
## Devolve null se nao houver textura para esse NPC (fallback geometrico).
func npc_texture(npc_id: String) -> Texture2D:
	if not NPC_TEXTURES.has(npc_id):
		return null
	return get_texture(String(NPC_TEXTURES[npc_id]))


## Carrega todos os sprites de uma vez (chamar no _ready da arena).
## Devolve quantos carregaram (esperado: 13).
func preload_all() -> int:
	var ok := 0
	for sprite_name in PATHS.keys():
		if get_texture(sprite_name) != null:
			ok += 1
	return ok


## Desenha um sprite centrado na posicao, no tamanho original 48x48.
## Se a textura for null, nao desenha nada (a arena usa o fallback).
## Uso dentro de _draw(): PixelArt.draw_sprite(self, pos, tex)
static func draw_sprite(canvas: CanvasItem, at: Vector2, tex: Texture2D) -> void:
	if tex == null:
		return
	canvas.draw_texture_rect(tex, Rect2(at - SPRITE_SIZE / 2, SPRITE_SIZE), false)


## Desenha com espelho horizontal (olhar para a esquerda/direita).
## draw_offset e o deslocamento que a arena ja usa no _draw()
## (em arena.gd e -camera): ele e reaplicado no final para nao
## quebrar o desenho do resto da cena. Sem ele, o padrao e ZERO.
static func draw_sprite_flipped(
	canvas: CanvasItem,
	at: Vector2,
	tex: Texture2D,
	flip_h: bool,
	draw_offset: Vector2 = Vector2.ZERO
) -> void:
	if tex == null:
		return
	canvas.draw_set_transform(at + draw_offset, 0.0, Vector2(-1.0 if flip_h else 1.0, 1.0))
	canvas.draw_texture_rect(tex, Rect2(-SPRITE_SIZE / 2, SPRITE_SIZE), false)
	canvas.draw_set_transform(draw_offset, 0.0, Vector2.ONE)
