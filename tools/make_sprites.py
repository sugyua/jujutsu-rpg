#!/usr/bin/env python3
"""Gera a pixel art original do Jujutsu RPG (48x48, PNG RGBA).

Arte 100% original, desenhada do zero com retangulos (Python + PIL).
Nada extraido de anime, jogo, filme ou internet. Personagens genericos
no estilo do jogo: heroi de cabelo rosa, criaturas inventadas, NPCs
genericos. Regenerar: python3 tools/make_sprites.py
Originais da 0.0.4 estao em tools/backup-0.0.4-art/ (nao apagar).
"""
import os
from PIL import Image, ImageDraw

ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")

def new():
    img = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)

def box(d, x, y, w, h, c):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=c)

def shadow(d):
    d.ellipse([9, 43, 39, 47], fill=(0, 0, 0, 90))

def save(img, name):
    img.save(os.path.join(ART, name), "PNG")

# ---- heroi: Yuji generico (cabelo rosa, uniforme escuro, faixa vermelha)
def yuji():
    img, d = new(); shadow(d)
    box(d, 17, 38, 5, 6, (20, 22, 34)); box(d, 26, 38, 5, 6, (20, 22, 34))
    box(d, 17, 30, 14, 9, (37, 41, 66)); box(d, 17, 30, 3, 9, (28, 32, 52))
    box(d, 15, 20, 18, 11, (37, 41, 66)); box(d, 30, 20, 3, 11, (28, 32, 52))
    box(d, 15, 27, 18, 3, (199, 67, 84)); box(d, 22, 22, 4, 4, (199, 67, 84))
    box(d, 12, 21, 4, 9, (37, 41, 66)); box(d, 32, 21, 4, 9, (37, 41, 66))
    box(d, 12, 30, 4, 3, (228, 184, 162)); box(d, 32, 30, 4, 3, (228, 184, 162))
    box(d, 18, 8, 12, 11, (228, 184, 162)); box(d, 27, 8, 3, 11, (214, 168, 146))
    box(d, 16, 2, 16, 7, (238, 135, 148)); box(d, 20, 0, 8, 4, (238, 135, 148))
    box(d, 14, 4, 4, 5, (238, 135, 148)); box(d, 30, 4, 4, 5, (238, 135, 148))
    box(d, 16, 7, 3, 6, (222, 110, 126)); box(d, 29, 7, 3, 6, (222, 110, 126))
    box(d, 20, 12, 3, 3, (30, 22, 34)); box(d, 25, 12, 3, 3, (30, 22, 34))
    box(d, 22, 16, 4, 1, (150, 90, 90))
    save(img, "yuji.png")

# ---- inimigo 1: Bolha sombria (roxa, redonda, um olho)
def enemy_1():
    img, d = new(); shadow(d)
    box(d, 14, 8, 4, 6, (74, 58, 96)); box(d, 30, 8, 4, 6, (74, 58, 96))
    box(d, 14, 14, 20, 20, (101, 82, 125)); box(d, 12, 18, 24, 12, (101, 82, 125))
    box(d, 30, 14, 6, 20, (86, 68, 108))
    box(d, 19, 19, 10, 8, (255, 255, 255)); box(d, 22, 21, 4, 4, (30, 22, 34))
    box(d, 20, 29, 8, 2, (60, 46, 80))
    box(d, 10, 24, 4, 6, (101, 82, 125)); box(d, 34, 24, 4, 6, (101, 82, 125))
    box(d, 16, 36, 4, 3, (74, 58, 96)); box(d, 28, 36, 4, 3, (74, 58, 96))
    save(img, "enemy_1.png")

# ---- inimigo 2: Capuz cinza (capa longa, bastao dourado)
def enemy_2():
    img, d = new(); shadow(d)
    box(d, 34, 8, 3, 32, (110, 82, 52)); box(d, 33, 4, 5, 5, (255, 211, 109))
    box(d, 15, 16, 18, 24, (115, 68, 77)); box(d, 30, 16, 3, 24, (90, 52, 60))
    box(d, 16, 6, 16, 12, (115, 68, 77)); box(d, 16, 6, 16, 3, (90, 52, 60))
    box(d, 19, 10, 10, 8, (30, 22, 34))
    box(d, 20, 12, 3, 2, (255, 80, 80)); box(d, 25, 12, 3, 2, (255, 80, 80))
    box(d, 15, 38, 18, 2, (255, 211, 109))
    box(d, 28, 20, 6, 4, (115, 68, 77)); box(d, 28, 20, 6, 1, (90, 52, 60))
    save(img, "enemy_2.png")

# ---- inimigo 3: Soldado azul (armadura, elmo, espada)
def enemy_3():
    img, d = new(); shadow(d)
    box(d, 36, 10, 3, 20, (220, 228, 238)); box(d, 35, 30, 5, 3, (255, 211, 109))
    box(d, 12, 16, 6, 5, (70, 100, 145)); box(d, 30, 16, 6, 5, (70, 100, 145))
    box(d, 15, 18, 18, 16, (55, 79, 117)); box(d, 30, 18, 3, 16, (44, 64, 96))
    box(d, 21, 20, 6, 6, (255, 211, 109))
    box(d, 17, 6, 14, 10, (70, 100, 145)); box(d, 19, 11, 10, 2, (20, 26, 38))
    box(d, 22, 2, 4, 5, (255, 211, 109))
    box(d, 17, 34, 5, 7, (44, 64, 96)); box(d, 26, 34, 5, 7, (44, 64, 96))
    save(img, "enemy_3.png")

# ---- inimigo 4 (NOVO): Maldicao voadora (asas, sem pernas, flutua)
def enemy_4():
    img, d = new(); shadow(d)
    box(d, 4, 12, 12, 8, (46, 90, 110)); box(d, 6, 20, 10, 6, (36, 72, 90))
    box(d, 32, 12, 12, 8, (46, 90, 110)); box(d, 32, 20, 10, 6, (36, 72, 90))
    box(d, 22, 32, 4, 8, (77, 107, 138))
    box(d, 16, 14, 16, 18, (77, 107, 138)); box(d, 28, 14, 4, 18, (60, 88, 116))
    box(d, 18, 8, 12, 10, (77, 107, 138))
    box(d, 16, 4, 4, 5, (60, 88, 116)); box(d, 28, 4, 4, 5, (60, 88, 116))
    box(d, 20, 12, 3, 3, (120, 240, 255)); box(d, 25, 12, 3, 3, (120, 240, 255))
    box(d, 21, 20, 6, 2, (255, 255, 255))
    box(d, 14, 30, 4, 4, (60, 88, 116)); box(d, 30, 30, 4, 4, (60, 88, 116))
    save(img, "enemy_4.png")

# ---- inimigo 5 (NOVO): Maldicao gigante (corpo largo, punhos enormes)
def enemy_5():
    img, d = new(); shadow(d)
    box(d, 12, 12, 5, 5, (90, 70, 50)); box(d, 31, 12, 5, 5, (90, 70, 50))
    box(d, 8, 18, 6, 14, (107, 77, 58)); box(d, 34, 18, 6, 14, (107, 77, 58))
    box(d, 7, 32, 8, 6, (90, 70, 50)); box(d, 33, 32, 8, 6, (90, 70, 50))
    box(d, 12, 16, 24, 20, (107, 77, 58)); box(d, 32, 16, 4, 20, (90, 70, 50))
    box(d, 17, 22, 14, 10, (140, 108, 82))
    box(d, 19, 6, 10, 9, (140, 108, 82)); box(d, 18, 10, 12, 3, (90, 70, 50))
    box(d, 21, 12, 2, 2, (255, 80, 80)); box(d, 25, 12, 2, 2, (255, 80, 80))
    box(d, 16, 36, 6, 7, (90, 70, 50)); box(d, 26, 36, 6, 7, (90, 70, 50))
    save(img, "enemy_5.png")

# ---- inimigo 6 (NOVO): Feiticeiro de grau especial (manto escuro, mascara)
def enemy_6():
    img, d = new(); shadow(d)
    box(d, 10, 8, 2, 2, (158, 110, 255)); box(d, 36, 10, 2, 2, (158, 110, 255))
    box(d, 38, 22, 2, 2, (158, 110, 255))
    box(d, 16, 2, 16, 8, (120, 40, 55))
    box(d, 19, 6, 10, 8, (228, 200, 180)); box(d, 20, 9, 8, 2, (200, 40, 55))
    box(d, 15, 12, 18, 5, (140, 50, 65))
    box(d, 16, 14, 16, 26, (48, 32, 48)); box(d, 23, 14, 2, 26, (255, 211, 109))
    box(d, 12, 16, 4, 12, (48, 32, 48)); box(d, 32, 16, 4, 12, (48, 32, 48))
    box(d, 12, 28, 4, 4, (158, 110, 255)); box(d, 32, 28, 4, 4, (158, 110, 255))
    box(d, 16, 30, 16, 3, (255, 211, 109))
    save(img, "enemy_6.png")

# ---- chefe 1: Rei Sombra (chifres, dentes, cinto dourado)
def boss_1():
    img, d = new(); shadow(d)
    box(d, 10, 2, 6, 10, (74, 58, 96)); box(d, 32, 2, 6, 10, (74, 58, 96))
    box(d, 10, 2, 6, 3, (255, 211, 109)); box(d, 32, 2, 6, 3, (255, 211, 109))
    box(d, 8, 18, 5, 12, (74, 58, 96)); box(d, 35, 18, 5, 12, (74, 58, 96))
    box(d, 12, 14, 24, 24, (74, 58, 96)); box(d, 32, 14, 4, 24, (58, 44, 76))
    box(d, 17, 18, 5, 4, (255, 60, 60)); box(d, 26, 18, 5, 4, (255, 60, 60))
    box(d, 18, 26, 12, 4, (255, 255, 255)); box(d, 22, 26, 2, 4, (40, 30, 50))
    box(d, 26, 26, 2, 4, (40, 30, 50))
    box(d, 12, 32, 24, 4, (255, 211, 109))
    save(img, "boss_1.png")

# ---- chefe 2: General Carmesim (capa, elmo de crista, espadao, escudo)
def boss_2():
    img, d = new(); shadow(d)
    box(d, 11, 12, 26, 28, (110, 30, 40))
    box(d, 38, 6, 4, 26, (220, 228, 238)); box(d, 37, 32, 6, 3, (255, 211, 109))
    box(d, 6, 20, 8, 14, (140, 150, 165)); box(d, 6, 20, 8, 3, (200, 40, 55))
    box(d, 11, 14, 7, 6, (255, 211, 109)); box(d, 30, 14, 7, 6, (255, 211, 109))
    box(d, 13, 16, 22, 20, (140, 40, 52)); box(d, 31, 16, 4, 20, (110, 30, 40))
    box(d, 17, 4, 14, 10, (160, 50, 60)); box(d, 19, 9, 10, 3, (20, 26, 38))
    box(d, 22, 0, 4, 6, (255, 211, 109))
    box(d, 17, 36, 5, 7, (110, 30, 40)); box(d, 26, 36, 5, 7, (110, 30, 40))
    save(img, "boss_2.png")

# ---- NPC Gojo: cabelo branco espetado, venda preta, terno escuro
def npc_gojo():
    img, d = new(); shadow(d)
    box(d, 17, 40, 5, 5, (20, 22, 34)); box(d, 26, 40, 5, 5, (20, 22, 34))
    box(d, 15, 22, 18, 18, (37, 41, 66))
    box(d, 21, 22, 6, 6, (255, 255, 255)); box(d, 23, 22, 2, 14, (60, 60, 70))
    box(d, 18, 13, 12, 8, (228, 184, 162))
    box(d, 17, 9, 14, 4, (20, 20, 26))
    box(d, 16, 2, 16, 8, (240, 240, 245)); box(d, 20, 0, 8, 4, (240, 240, 245))
    box(d, 14, 4, 4, 4, (240, 240, 245)); box(d, 30, 4, 4, 4, (240, 240, 245))
    save(img, "npc_gojo.png")

# ---- NPC Takuma, o Vendedor: chapeu, barba, avental verde, bolsa de ouro
def npc_takuma():
    img, d = new(); shadow(d)
    box(d, 17, 40, 5, 5, (60, 45, 30)); box(d, 26, 40, 5, 5, (60, 45, 30))
    box(d, 14, 4, 20, 5, (120, 85, 45)); box(d, 12, 8, 24, 3, (100, 70, 35))
    box(d, 18, 11, 12, 8, (228, 184, 162))
    box(d, 18, 17, 12, 5, (100, 70, 35))
    box(d, 20, 13, 2, 2, (30, 22, 34)); box(d, 26, 13, 2, 2, (30, 22, 34))
    box(d, 15, 22, 18, 18, (90, 70, 50))
    box(d, 18, 22, 12, 16, (63, 107, 79))
    box(d, 28, 30, 7, 6, (255, 211, 109)); box(d, 30, 28, 3, 3, (220, 180, 80))
    save(img, "npc_takuma.png")

# ---- NPC Nanami: cabelo loiro, oculos, terno bege, gravata
def npc_nanami():
    img, d = new(); shadow(d)
    box(d, 17, 40, 5, 5, (30, 28, 26)); box(d, 26, 40, 5, 5, (30, 28, 26))
    box(d, 15, 20, 18, 20, (200, 185, 150)); box(d, 30, 20, 3, 20, (175, 160, 125))
    box(d, 21, 20, 6, 6, (255, 255, 255)); box(d, 23, 20, 2, 10, (180, 50, 50))
    box(d, 34, 32, 8, 8, (120, 85, 45)); box(d, 36, 30, 4, 3, (90, 65, 35))
    box(d, 18, 10, 12, 9, (228, 184, 162))
    box(d, 18, 10, 12, 3, (40, 40, 50))
    box(d, 20, 13, 3, 2, (40, 40, 50)); box(d, 25, 13, 3, 2, (40, 40, 50))
    box(d, 17, 4, 14, 6, (232, 210, 122))
    save(img, "npc_nanami.png")

# ---- NPC Aoi, moradora: cabelo castanho longo, vestido verde, avental
def npc_aoi():
    img, d = new(); shadow(d)
    box(d, 17, 40, 5, 5, (60, 45, 35)); box(d, 26, 40, 5, 5, (60, 45, 35))
    box(d, 15, 20, 18, 20, (63, 107, 79)); box(d, 30, 20, 3, 20, (50, 88, 64))
    box(d, 18, 24, 12, 12, (240, 240, 235))
    box(d, 14, 10, 4, 14, (110, 75, 45)); box(d, 30, 10, 4, 14, (110, 75, 45))
    box(d, 19, 10, 10, 8, (228, 184, 162))
    box(d, 21, 13, 2, 2, (30, 22, 34)); box(d, 25, 13, 2, 2, (30, 22, 34))
    box(d, 16, 4, 16, 8, (110, 75, 45)); box(d, 18, 2, 12, 4, (110, 75, 45))
    save(img, "npc_aoi.png")

if __name__ == "__main__":
    for fn in (yuji, enemy_1, enemy_2, enemy_3, enemy_4, enemy_5, enemy_6,
               boss_1, boss_2, npc_gojo, npc_takuma, npc_nanami, npc_aoi):
        fn()
    print("13 sprites gerados em", ART)
