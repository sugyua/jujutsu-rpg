extends SceneTree
## JUJ-9: smoke test de cenas headless.
##
## Carrega toda cena .tscn de res://scenes (descoberta automatica, para
## cena nova entrar sozinha), instancia, deixa rodar alguns frames e
## lista OK/ERRO por cena. Sai com codigo 1 se alguma falhar; erro de
## script durante os frames aparece no log e o CI reprova pelo grep.
## Rodar: godot --headless --path . --script res://tests/test_cenas.gd

const PASTA_CENAS = "res://scenes"
const FRAMES_POR_CENA = 30

var _cenas: Array[String] = []
var _indice := 0
var _frames := 0
var _atual: Node = null
var _falhas := 0


func _initialize() -> void:
	_cenas = _listar_cenas()
	if _cenas.is_empty():
		_falhas += 1
		print("ERRO nenhuma cena .tscn em ", PASTA_CENAS)


func _process(_delta: float) -> bool:
	if _atual != null:
		_frames += 1
		if _frames < FRAMES_POR_CENA:
			return false
		print("OK ", _cenas[_indice], " (", FRAMES_POR_CENA, " frames)")
		root.remove_child(_atual)
		_atual.free()
		_atual = null
		_indice += 1
	if _indice >= _cenas.size():
		print("Smoke de cenas: ", _cenas.size(), " cenas, ", _falhas, " falhas")
		quit(1 if _falhas > 0 else 0)
		return true
	_abrir_cena(_cenas[_indice])
	return false


func _listar_cenas() -> Array[String]:
	var lista: Array[String] = []
	var pasta := DirAccess.open(PASTA_CENAS)
	if pasta == null:
		return lista
	for nome in pasta.get_files():
		if nome.ends_with(".tscn"):
			lista.append(PASTA_CENAS + "/" + nome)
	lista.sort()
	return lista


func _abrir_cena(caminho: String) -> void:
	var faltando := _dependencias_faltando(caminho)
	if not faltando.is_empty():
		_registrar_erro(caminho, "dependencia inexistente: " + ", ".join(faltando))
		return
	var recurso: Resource = load(caminho)
	if recurso == null or not recurso is PackedScene:
		_registrar_erro(caminho, "nao carregou como PackedScene")
		return
	_atual = (recurso as PackedScene).instantiate()
	if _atual == null:
		_registrar_erro(caminho, "instantiate() devolveu null")
		return
	_frames = 0
	root.add_child(_atual)
	if not _atual.is_inside_tree():
		root.remove_child(_atual)
		_atual.free()
		_atual = null
		_registrar_erro(caminho, "nao entrou na arvore")


func _registrar_erro(caminho: String, motivo: String) -> void:
	_falhas += 1
	_indice += 1
	print("ERRO ", caminho, ": ", motivo)


# O Godot carrega um .tscn com ext_resource quebrado sem falhar: a cena
# instancia sem o script e o smoke passaria. Conferir os caminhos
# res:// declarados no texto da cena fecha esse buraco (prova negativa
# da JUJ-9: cena com script inexistente passou no CI antes disto).
func _dependencias_faltando(caminho: String) -> Array[String]:
	var faltando: Array[String] = []
	var arquivo := FileAccess.open(caminho, FileAccess.READ)
	if arquivo == null:
		return [caminho]
	var regex := RegEx.new()
	regex.compile('path="(res://[^"]+)"')
	for achado in regex.search_all(arquivo.get_as_text()):
		var dependencia := achado.get_string(1)
		if not ResourceLoader.exists(dependencia):
			faltando.append(dependencia)
	return faltando
