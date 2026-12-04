extends Node2D
const RPG=preload("res://scripts/rpg.gd")
const Saves=preload("res://scripts/save_store.gd")
const Controls=preload("res://scripts/controls.gd")
const MAP_SIZE=Vector2(1120,720)
const VIEW=Vector2(640,360)
const CAMP=Vector2(120,220)
const COLORS=[Color("aab1bb"),Color("69d29c"),Color("67a9ff"),Color("c58aff"),Color("ffd36d"),Color("ff667b")]
const CATEGORIES=["Espírito amaldiçoado","Usuário de maldições","Feiticeiro hostil"]
const WALLS=[Rect2(300,120,110,165),Rect2(720,410,120,140),Rect2(480,510,120,90)]
var s:Dictionary={}
var pos= CAMP
var facing=Vector2.RIGHT
var camera=Vector2.ZERO
var enemies:Array[Dictionary]=[]
var drops:Array[Dictionary]=[]
var rng=RandomNumberGenerator.new()
var menu=""
var cursor=0
var notice=""
var notice_time=0.0
var attack_cd=0.0
var invulnerable=0.0
var dash_time=0.0
var combo_clock=0.0
var effect=0.0
var effect_color=Color.WHITE
var reinforce_time=0.0
var regen=0.0
var autosave=0.0
var font:Font=ThemeDB.fallback_font
const STICK_CENTER=Vector2(77,265)
const STICK_RADIUS=43.0
const TOUCH_BUTTONS=[
	["attack","ATQ",Vector2(584,270),28.0],
	["dash","ESQ",Vector2(520,290),23.0],
	["heavy","FORTE",Vector2(520,234),23.0],
	["divergent","PUNHO",Vector2(584,209),24.0],
	["reinforce","REF",Vector2(520,180),21.0],
	["hp","HP",Vector2(437,292),20.0],
	["ea","EA",Vector2(437,242),20.0],
	["interact","BOLSA",Vector2(580,132),23.0],
	["menu","MENU",Vector2(32,95),22.0],
	["save","SAVE",Vector2(89,95),22.0]]
var touch_mode:bool=false
var stick_id:int=-1
var touch_direction:Vector2=Vector2.ZERO
var touch_pending:Dictionary={}
var touch_tick:Dictionary={}
var menu_touch_row:int=-1
var menu_touch_context:String=""
var button_fingers:Dictionary={}

func action_pressed(action:String) -> bool:
	return Input.is_action_just_pressed(action) or touch_tick.has(action)

func reset_touch() -> void:
	stick_id=-1
	touch_direction=Vector2.ZERO
	touch_pending.clear()
	touch_tick.clear()
	button_fingers.clear()
	menu_touch_row=-1
	menu_touch_context=""

func update_stick(p:Vector2) -> void:
	var v:Vector2=(p-STICK_CENTER)/STICK_RADIUS
	touch_direction=Vector2.ZERO if v.length()<0.15 else v.limit_length(1.0)

func _input(event:InputEvent) -> void:
	if event is InputEventScreenTouch:
		touch_mode=true
		var finger:int=event.index
		var p:Vector2=event.position
		if not event.pressed:
			if finger==stick_id:
				stick_id=-1
				touch_direction=Vector2.ZERO
			button_fingers.erase(finger)
			return
		if menu!="":
			if Rect2(18,261,56,55).has_point(p):
				touch_pending["dash"]=true
			elif Rect2(566,261,56,55).has_point(p):
				touch_pending["attack"]=true
			elif Rect2(18,135,56,55).has_point(p):
				touch_pending["up"]=true
			elif Rect2(18,198,56,55).has_point(p):
				touch_pending["down"]=true
			elif Rect2(94,96,452,168).has_point(p):
				var rows:Array[String]=menu_rows()
				var first:int=clampi(cursor-4,0,maxi(0,rows.size()-8))
				var row:int=first+floori((p.y-96)/21)
				if row<rows.size():
					menu_touch_row=row
					menu_touch_context=menu
			return
		if stick_id<0 and p.distance_to(STICK_CENTER)<=STICK_RADIUS+13:
			stick_id=finger
			update_stick(p)
			return
		for b in TOUCH_BUTTONS:
			var center:Vector2=b[2]
			if p.distance_to(center)<=float(b[3]):
				var action:String=b[0]
				touch_pending[action]=true
				button_fingers[finger]=action
				return
	elif event is InputEventScreenDrag and event.index==stick_id and menu=="":
		update_stick(event.position)

func touch_button(center:Vector2,radius:float,caption:String,active:bool=false) -> void:
	draw_circle(center,radius,Color(0.13,0.16,0.23,0.82) if active else Color(0.08,0.11,0.16,0.65))
	draw_circle(center,radius,Color(0.76,0.72,0.95,0.8),false,1.4)
	var width:float=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
	label_at(center+Vector2(-width/2,4),caption,10)

func draw_touch_controls() -> void:
	if menu!="":
		touch_button(Vector2(46,162),23,"CIMA")
		touch_button(Vector2(46,225),23,"BAIXO")
		touch_button(Vector2(46,288),23,"VOLTAR")
		touch_button(Vector2(594,288),25,"OK")
		return
	draw_circle(STICK_CENTER,STICK_RADIUS,Color(0.08,0.11,0.16,0.65))
	draw_circle(STICK_CENTER,STICK_RADIUS,Color(0.76,0.72,0.95,0.7),false,1.5)
	draw_circle(STICK_CENTER+touch_direction*STICK_RADIUS*0.65,18,Color(0.66,0.61,0.89,0.8))
	for b in TOUCH_BUTTONS:
		touch_button(b[2],float(b[3]),b[1],button_fingers.values().has(b[0]))

func _ready() -> void:
	Controls.setup()
	touch_mode=OS.has_feature("mobile") and Input.get_connected_joypads().is_empty()
	rng.randomize()
	var loaded:Dictionary=Saves.load_state()
	s=RPG.fresh() if loaded.is_empty() else loaded
	pos=Vector2(float(s.x),float(s.y)).clamp(Vector2(24,24),MAP_SIZE-Vector2(24,24))
	if blocked(pos) or int(s.hp)<=0:
		pos=CAMP
		s.hp=RPG.max_hp(s)
		s.ea=RPG.max_ea(s)
	for i in range(9):
		var home:Vector2=Vector2(470+(i%3)*240,100+floori(float(i)/3.0)*240)
		var category:int=i%3
		enemies.append({"home":home,"pos":home,"type":category,"hp":45+category*25,"max":45+category*25,"cd":0.0,"respawn":0.0})
	Input.joy_connection_changed.connect(_controller_changed)
	say("Treinamento • Explore, derrote inimigos e recolha loot.")

func _controller_changed(_device:int,connected:bool) -> void:
	if not connected and Input.get_connected_joypads().is_empty():
		touch_mode=OS.has_feature("mobile") or touch_mode
		reset_touch()
		menu="pause"
		cursor=0
		say("Controle desconectado. Jogo pausado.")
	elif connected:
		reset_touch()
		touch_mode=false

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
		reset_touch()
		if not s.is_empty():
			save_game(false)

func say(message:String) -> void:
	notice=message
	notice_time=3.4

func save_game(show:bool=true) -> void:
	s.x=pos.x
	s.y=pos.y
	var ok:bool=Saves.write_state(s)
	if show:
		say("Progresso salvo localmente." if ok else "Falha ao salvar. Backup preservado quando disponível.")
	elif not ok:
		say("Falha no salvamento automático.")

func blocked(p:Vector2) -> bool:
	if p.x<18 or p.y<18 or p.x>MAP_SIZE.x-18 or p.y>MAP_SIZE.y-18:
		return true
	for w in WALLS:
		if w.grow(12).has_point(p):
			return true
	return false

func move_safe(p:Vector2,step:Vector2) -> Vector2:
	var next=p+Vector2(step.x,0)
	if not blocked(next):
		p=next
	next=p+Vector2(0,step.y)
	if not blocked(next):
		p=next
	return p

func _physics_process(dt:float) -> void:
	touch_tick=touch_pending.duplicate()
	touch_pending.clear()
	if menu!="":
		stick_id=-1
		touch_direction=Vector2.ZERO
		if menu_touch_row>=0 and menu_touch_context==menu:
			cursor=menu_touch_row
	menu_touch_row=-1
	menu_touch_context=""
	if notice_time>0:
		notice_time-=dt
	if action_pressed("menu"):
		menu="" if menu!="" else "pause"
		cursor=0
		queue_redraw()
		return
	if action_pressed("save"):
		save_game()
	if menu!="":
		handle_menu()
		queue_redraw()
		return
	attack_cd=maxf(0,attack_cd-dt)
	invulnerable=maxf(0,invulnerable-dt)
	dash_time=maxf(0,dash_time-dt)
	combo_clock=maxf(0,combo_clock-dt)
	effect=maxf(0,effect-dt)
	reinforce_time=maxf(0,reinforce_time-dt)
	var direction=(Input.get_vector("left","right","up","down")+touch_direction).limit_length(1.0)
	if direction.length()>0.05:
		facing=direction.normalized()
	if action_pressed("dash") and dash_time<=0 and int(s.ea)>=5:
		s.ea=int(s.ea)-5
		dash_time=0.18
		invulnerable=0.24
	var speed:float=120.0+float(s.attrs.agilidade)*4.0
	pos=move_safe(pos,(facing*speed*3.3 if dash_time>0 else direction*speed)*dt)
	if action_pressed("attack") and attack_cd<=0:
		var black:bool=combo_clock>=0.08 and combo_clock<=0.22
		hit(2.5 if black else 1.0,48.0,Color("ff3c58") if black else Color("e2ecff"),"BLACK FLASH!" if black else "")
		combo_clock=0.0 if black else 0.48
		attack_cd=0.24
	elif action_pressed("heavy") and attack_cd<=0:
		hit(1.6,58.0,Color("ffd38a"),"")
		attack_cd=0.55
	elif action_pressed("divergent") and attack_cd<=0 and int(s.ea)>=10:
		s.ea=int(s.ea)-10
		hit(1.7+0.2*int(s.spell_level),76.0,Color("9e86ff"),"Punho Divergente")
		attack_cd=0.55
	if action_pressed("reinforce") and reinforce_time<=0 and int(s.ea)>=12:
		s.ea=int(s.ea)-12
		reinforce_time=6.0
		say("Reforço amaldiçoado: +40% de dano.")
	if action_pressed("hp") and RPG.consume(s,"hp"):
		say("Poção de vida utilizada.")
	if action_pressed("ea") and RPG.consume(s,"ea"):
		say("Poção de energia utilizada.")
	if action_pressed("interact"):
		menu="shop" if pos.distance_to(CAMP)<85 else "inventory"
		cursor=0
	regen+=dt
	if regen>=2.0:
		regen=0.0
		s.ea=mini(RPG.max_ea(s),int(s.ea)+1+floori(float(s.attrs.controle)/3.0))
	update_enemies(dt)
	if int(s.hp)<=0:
		s.gold=maxi(0,int(s.gold)-10)
		s.hp=RPG.max_hp(s)
		s.ea=RPG.max_ea(s)
		pos=CAMP
		invulnerable=2.0
		say("Derrotado. Retorno ao acampamento (-10 G).")
		save_game(false)
	collect_drops(dt)
	camera=(pos-VIEW/2).clamp(Vector2.ZERO,MAP_SIZE-VIEW)
	autosave+=dt
	if autosave>=15:
		autosave=0
		save_game(false)
	queue_redraw()

func hit(mult:float,reach:float,color:Color,message:String) -> void:
	effect=0.18
	effect_color=color
	if message!="":
		say(message)
	for enemy in enemies:
		if int(enemy.hp)<=0:
			continue
		var offset:Vector2=enemy.pos-pos
		if offset.length()>reach or (offset.length()>12 and facing.dot(offset.normalized())<0.05):
			continue
		var critical:float=1.5 if rng.randf()<minf(0.35,0.03+float(s.attrs.agilidade)*0.007) else 1.0
		var bonus:float=1.4 if reinforce_time>0 else 1.0
		enemy.hp=maxi(0,int(enemy.hp)-roundi(float(RPG.damage(s))*mult*critical*bonus))
		enemy.pos=move_safe(enemy.pos,offset.normalized()*14)
		if int(enemy.hp)==0:
			enemy.respawn=8.0
			s.kills=int(s.kills)+1
			var old_level:int=int(s.level)
			RPG.grant_xp(s,18+int(enemy.type)*12)
			drops.append({"pos":enemy.pos,"kind":"gold","value":rng.randi_range(8,16)+int(enemy.type)*5,"ttl":35.0})
			if rng.randf()<0.55:
				drops.append({"pos":enemy.pos+Vector2(12,8),"kind":"item","value":RPG.roll_item(rng,int(s.level)),"ttl":35.0})
			if rng.randf()<0.25:
				drops.append({"pos":enemy.pos+Vector2(-12,8),"kind":"hp" if rng.randf()<0.5 else "ea","value":1,"ttl":35.0})
			if int(s.level)>old_level:
				say("NÍVEL %d! +3 atributos / +1 habilidade" % int(s.level))

func update_enemies(dt:float) -> void:
	for enemy in enemies:
		if int(enemy.hp)<=0:
			enemy.respawn=float(enemy.respawn)-dt
			if float(enemy.respawn)<=0:
				enemy.hp=enemy.max
				enemy.pos=enemy.home
				enemy.cd=0.8
			continue
		enemy.cd=maxf(0,float(enemy.cd)-dt)
		var delta:Vector2=pos-enemy.pos
		if delta.length()<200 and pos.distance_to(CAMP)>90:
			if delta.length()>24:
				enemy.pos=move_safe(enemy.pos,delta.normalized()*(48.0+float(enemy.type)*12.0)*dt)
			elif float(enemy.cd)<=0 and invulnerable<=0:
				s.hp=maxi(0,int(s.hp)-(7+int(enemy.type)*4))
				invulnerable=0.6
				enemy.cd=1.0
		elif enemy.pos.distance_to(enemy.home)>4:
			enemy.pos=move_safe(enemy.pos,(enemy.home-enemy.pos).normalized()*35*dt)

func collect_drops(dt:float) -> void:
	for i in range(drops.size()-1,-1,-1):
		var d:Dictionary=drops[i]
		d.ttl=float(d.ttl)-dt
		if float(d.ttl)<=0:
			drops.remove_at(i)
			continue
		if pos.distance_to(d.pos)>26:
			continue
		match d.kind:
			"gold":
				s.gold=int(s.gold)+int(d.value)
			"item":
				if s.bag.size()>=40:
					continue
				s.bag.append(d.value)
				say("Loot: "+RPG.item_name(d.value))
			"hp","ea":
				var key:String="potions_"+str(d.kind)
				if int(s[key])>=999:
					continue
				s[key]=int(s[key])+1
		drops.remove_at(i)

func menu_rows() -> Array[String]:
	var rows:Array[String]=[]
	match menu:
		"pause":
			rows.assign(["Continuar","Inventário","Atributos","Feitiços","Salvar localmente","Voltar ao acampamento"])
		"inventory":
			for item in s.bag:
				rows.append(RPG.item_name(item)+" • "+RPG.RARITIES[int(item.tier)])
			if rows.is_empty():
				rows.append("Bolsa vazia")
		"attributes":
			for i in range(RPG.ATTRS.size()):
				rows.append("%s: %d" % [RPG.ATTR_NAMES[i],int(s.attrs[RPG.ATTRS[i]])])
		"spells":
			rows.append("Punho Divergente Nv. %d — aprimorar" % int(s.spell_level))
			rows.append("Reforço — +40%% dano por 6s")
		"shop":
			rows.assign(["Comprar poção HP — 15 G","Comprar poção EA — 15 G"])
			for item in s.bag:
				rows.append("Vender "+RPG.item_name(item)+" — %d G" % (5+int(item.power)*2))
	return rows

func handle_menu() -> void:
	var rows:Array[String]=menu_rows()
	if action_pressed("dash"):
		menu="" if menu=="pause" else "pause"
		cursor=0
		return
	if rows.is_empty():
		return
	if action_pressed("up"):
		cursor=posmod(cursor-1,rows.size())
	if action_pressed("down"):
		cursor=posmod(cursor+1,rows.size())
	if not action_pressed("attack"):
		return
	match menu:
		"pause":
			match cursor:
				0: menu=""
				1: menu="inventory"
				2: menu="attributes"
				3: menu="spells"
				4: save_game()
				5:
					pos=CAMP
					menu=""
			cursor=0
		"inventory":
			if RPG.equip(s,cursor):
				say("Equipado: "+RPG.item_name(s.equipped))
		"attributes":
			if RPG.allocate(s,RPG.ATTRS[cursor]):
				say("Atributo aprimorado.")
		"spells":
			if cursor==0 and int(s.skill_points)>0 and int(s.spell_level)<RPG.MAX_LEVEL:
				s.skill_points=int(s.skill_points)-1
				s.spell_level=int(s.spell_level)+1
				say("Punho Divergente aprimorado.")
		"shop":
			var ok:bool=RPG.buy(s,"hp" if cursor==0 else "ea") if cursor<2 else RPG.sell(s,cursor-2)
			say("Transação concluída." if ok else "Transação indisponível.")
	cursor=clampi(cursor,0,maxi(0,menu_rows().size()-1))

func label_at(at:Vector2,value:String,size:int=13,color:Color=Color.WHITE) -> void:
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func bar(at:Vector2,width:float,ratio:float,color:Color) -> void:
	draw_rect(Rect2(at,Vector2(width,7)),Color("1b2130"))
	draw_rect(Rect2(at,Vector2(width*clampf(ratio,0,1),7)),color)

func sprite(at:Vector2,body:Color,hair:Color,enemy:bool=false) -> void:
	var p:Vector2=at.round()
	draw_rect(Rect2(p+Vector2(-10,8),Vector2(20,5)),Color(0,0,0,0.3))
	draw_rect(Rect2(p+Vector2(-7,-5),Vector2(14,15)),body)
	draw_rect(Rect2(p+Vector2(-10,-3),Vector2(4,11)),body.lightened(0.15))
	draw_rect(Rect2(p+Vector2(6,-3),Vector2(4,11)),body.lightened(0.15))
	draw_rect(Rect2(p+Vector2(-6,-16),Vector2(12,12)),Color("b78491") if enemy else Color("e4b8a2"))
	draw_rect(Rect2(p+Vector2(-7,-19),Vector2(14,7)),hair)
	draw_rect(Rect2(p+Vector2(-6,10),Vector2(5,5)),Color("101621"))
	draw_rect(Rect2(p+Vector2(1,10),Vector2(5,5)),Color("101621"))

func _draw() -> void:
	if s.is_empty():
		return
	draw_set_transform(-camera)
	draw_rect(Rect2(Vector2.ZERO,MAP_SIZE),Color("323d47"))
	for y in range(0,int(MAP_SIZE.y),32):
		for x in range(0,int(MAP_SIZE.x),32):
			if (x/32+y/32)%2==0:
				draw_rect(Rect2(Vector2(x,y),Vector2(32,32)),Color("35414b"))
			draw_rect(Rect2(Vector2(x,y),Vector2(32,32)),Color("29343d"),false,1)
	draw_rect(Rect2(CAMP-Vector2(65,55),Vector2(130,110)),Color("385747"))
	label_at(CAMP+Vector2(-52,-24),"ACAMPAMENTO",11,Color("a4e6b6"))
	label_at(CAMP+Vector2(-42,34),"Y / △ Comércio",10)
	for wall in WALLS:
		draw_rect(wall,Color("202934"))
		draw_rect(wall.grow(-5),Color("515d68"),false,2)
	for enemy in enemies:
		if int(enemy.hp)<=0:
			continue
		var p:Vector2=enemy.pos
		var kind:int=int(enemy.type)
		sprite(p,[Color("65527d"),Color("73444d"),Color("374f75")][kind],Color("b2a0c1"),true)
		bar(p+Vector2(-18,-25),36,float(enemy.hp)/float(enemy.max),Color("eb6576"))
		label_at(p+Vector2(-24,28),["Maldição","Usuário","Feiticeiro"][kind],10)
	for d in drops:
		var color:Color=Color("ffcd59") if d.kind=="gold" else Color("69d29c")
		if d.kind=="item":
			color=COLORS[int(d.value.tier)]
		draw_circle(d.pos,4,color)
		draw_circle(d.pos,7,Color(color,0.25),false,1)
	if reinforce_time>0:
		draw_circle(pos,22,Color("9076ec"),false,2)
	sprite(pos,Color("252942"),Color("ee8794"))
	draw_rect(Rect2(pos+Vector2(-7,-5),Vector2(14,4)),Color("c74354"))
	if not s.equipped.is_empty():
		draw_rect(Rect2(pos+Vector2(-11,2),Vector2(4,5)),COLORS[int(s.equipped.tier)])
		draw_rect(Rect2(pos+Vector2(7,2),Vector2(4,5)),COLORS[int(s.equipped.tier)])
	if effect>0:
		var angle:float=facing.angle()
		draw_arc(pos,34,angle-0.9,angle+0.9,16,effect_color,4,true)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0,0,640,48),Color(0.04,0.06,0.09,0.93))
	label_at(Vector2(12,15),"YUJI  •  NV %d" % int(s.level),13)
	bar(Vector2(12,20),130,float(s.hp)/RPG.max_hp(s),Color("e35a68"))
	bar(Vector2(12,31),130,float(s.ea)/RPG.max_ea(s),Color("8275e8"))
	label_at(Vector2(150,27),"HP %d/%d" % [int(s.hp),RPG.max_hp(s)],11)
	label_at(Vector2(150,40),"EA %d/%d" % [int(s.ea),RPG.max_ea(s)],11)
	label_at(Vector2(302,15),"EXP %d / %d" % [int(s.xp),RPG.xp_needed(int(s.level))],11)
	bar(Vector2(302,20),110,float(s.xp)/RPG.xp_needed(int(s.level)),Color("f2c464"))
	label_at(Vector2(450,20),"%d G  •  %d abates" % [int(s.gold),int(s.kills)],12,Color("f2c464"))
	label_at(Vector2(450,37),"HP x%d  EA x%d" % [int(s.potions_hp),int(s.potions_ea)],11)
	draw_rect(Rect2(0,328,640,32),Color(0.04,0.06,0.09,0.93))
	label_at(Vector2(12,341),"Toque: analógico, ataque, esquiva e feitiços" if touch_mode else "A/✕ Ataque • B/○ Esquiva • LB/RB Poções • RS ←/→ Feitiços • Menu",11)
	label_at(Vector2(12,354),"Bolsa / Menu / Save   |   v0.0.3   |   Save local" if touch_mode else "Y/△ Bolsa/Comércio   |   v0.0.3   |   Save local",10,Color("aab1bb"))
	if combo_clock>=0.08 and combo_clock<=0.22:
		label_at(Vector2(235,315),"BLACK FLASH — ATAQUE!",14,Color("ff667b"))
	if notice_time>0:
		draw_rect(Rect2(8,51,624,21),Color(0.04,0.06,0.09,0.88))
		label_at(Vector2(14,66),notice,12,Color("ffd38a"))
	if menu!="":
		draw_rect(Rect2(0,0,640,360),Color(0,0,0,0.65))
		draw_rect(Rect2(80,45,480,270),Color("17202e"))
		draw_rect(Rect2(80,45,480,270),Color("737e9c"),false,2)
		label_at(Vector2(98,69),{"pause":"MENU","inventory":"INVENTÁRIO","attributes":"ATRIBUTOS","spells":"FEITIÇOS","shop":"COMERCIANTE"}[menu],18)
		label_at(Vector2(98,88),"G %d • Pontos %d • Feitiços %d • Bolsa %d/40" % [int(s.gold),int(s.points),int(s.skill_points),s.bag.size()],12,Color("f2c464"))
		var rows:Array[String]=menu_rows()
		var first:int=clampi(cursor-4,0,maxi(0,rows.size()-8))
		for i in range(first,mini(first+8,rows.size())):
			var y:int=96+(i-first)*21
			if i==cursor:
				draw_rect(Rect2(94,y,452,20),Color("3c4d68"))
			label_at(Vector2(101,y+15),rows[i],13)
		label_at(Vector2(98,287),"Equipado: "+RPG.item_name(s.equipped),12)
		label_at(Vector2(98,303),"Toque para selecionar • OK confirma • Voltar" if touch_mode else "A/✕ Confirmar  •  B/○ Voltar  •  ↑↓ Navegar",12,Color("aab1bb"))
	if touch_mode:
		draw_touch_controls()
