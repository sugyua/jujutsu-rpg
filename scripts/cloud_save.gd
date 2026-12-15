extends Node
## CloudSave — cross-save do Jujutsu RPG no Google Drive.
##
## O que este arquivo faz:
## - Guarda o MESMO save no PC e no iPhone, usando a pasta privada
##   appDataFolder do Google Drive (só o nosso jogo enxerga).
## - Funciona offline: quando não há internet, o envio entra numa fila
##   persistente (user://cloud-save-queue.json) e vai quando voltar.
## - Detecta conflito comparando a revisão remota com a revisão-base
##   local. Em conflito, PRESERVA OS DOIS saves e pede ao jogador
##   qual usar. NUNCA sobrescreve em silêncio e NUNCA mescla
##   moedas/itens sozinho.
##
## O que este arquivo NÃO faz:
## - NÃO guarda nenhuma credencial, token, chave, client_id ou
##   client_secret dentro do código. As credenciais do Google ficam
##   FORA do repositório, no arquivo cloud_save_config.json (ver
##   docs/CROSS_SAVE_SETUP.md). Sem esse arquivo, o cross-save fica
##   desligado e o jogo continua só com o save local.
## - NÃO muda o formato do save local (JSON v1). A revisão e a fila
##   vivem em arquivos separados (user://cloud-save-meta.json e
##   user://cloud-save-queue.json), e o save continua sendo lido e
##   escrito só por scripts/save_store.gd.
## - NÃO testa nada sozinho: a autenticação real (projeto Google
##   Cloud / OAuth), o vai-e-volta PC/iPhone e o conflito real ainda
##   precisam ser configurados e testados em aparelhos de verdade.
##
## Como ligar no jogo: adicione este script como filho da cena
## principal (ou como autoload "CloudSave") e chame sync_now()
## ao entrar, nos checkpoints, ao pausar e no botão de sincronizar.
## No iOS, o login é feito pelo SDK nativo do Google e o token é
## entregue aqui por set_tokens(). No PC, sign_in_desktop() faz o
## login OAuth com PKCE no navegador do sistema (retorno loopback).
##
## Sinais:
## - sync_finished(status): emitido no fim de cada sync_now().
## - conflict_detected: emitido quando há conflito (os dois lados
##   mudaram). O jogo deve mostrar a tela de escolha ao jogador.
## - login_required: emitido quando falta login para sincronizar.

signal sync_finished(status: int)
signal conflict_detected
signal login_required

## Estados possíveis do cross-save (ver status_text()).
enum Status {
	NOT_CONFIGURED,  ## Falta o arquivo cloud_save_config.json (fora do repo).
	NOT_SIGNED_IN,  ## Configurado, mas ninguém fez login no Google.
	OFFLINE,  ## Sem internet ou Drive fora do ar (fila guardada).
	SYNCED,  ## Local e nuvem iguais.
	PENDING,  ## Há envio na fila esperando internet/login.
	CONFLICT,  ## Os dois lados mudaram: jogador precisa escolher.
	ERROR,  ## Algum erro (save remoto inválido, Drive recusou etc.).
}

const SaveStore = preload("res://scripts/save_store.gd")
const RPG = preload("res://scripts/rpg.gd")

## Nome do arquivo do save dentro da appDataFolder do Drive.
const REMOTE_FILE_NAME = "jujutsu-save-v1.json"
## Arquivos locais de apoio (nunca vão para o repositório).
const CONFIG_PATHS = ["res://cloud_save_config.json", "user://cloud-save-config.json"]
const META_PATH = "user://cloud-save-meta.json"
const QUEUE_PATH = "user://cloud-save-queue.json"
const TOKENS_PATH = "user://cloud-tokens.json"
const CONFLICT_LOCAL_PATH = "user://save-conflict-local.json"
const CONFLICT_REMOTE_PATH = "user://save-conflict-remote.json"
## Limite do save local (o mesmo de save_store.gd): 256 KB.
const MAX_SAVE_BYTES = 262144
## Intervalo mínimo entre tentativas de envio (evita mandar o save
## a cada autosave de 15 segundos).
const MIN_UPLOAD_INTERVAL_SEC = 30
## Tentativas máximas de um item da fila antes de parar e avisar.
const MAX_QUEUE_ATTEMPTS = 5

const DRIVE_FILES_URL = "https://www.googleapis.com/drive/v3/files"
const DRIVE_UPLOAD_URL = "https://www.googleapis.com/upload/drive/v3/files"
const GOOGLE_TOKEN_URL = "https://oauth2.googleapis.com/token"
const GOOGLE_AUTH_URL = "https://accounts.google.com/o/oauth2/v2/auth"
## Escopo mínimo: só a pasta privada do aplicativo.
const DRIVE_SCOPE = "https://www.googleapis.com/auth/drive.appdata"
## Porta local do retorno OAuth no PC (loopback 127.0.0.1).
const LOOPBACK_PORT = 8765

## ATENÇÃO — placeholders, não são credenciais de verdade.
## Os valores reais ficam em cloud_save_config.json, FORA do repo.
const PLACEHOLDER_CLIENT_ID = "SEU_CLIENT_ID_AQUI"
const PLACEHOLDER_CLIENT_SECRET = "SEU_CLIENT_SECRET_AQUI"

var _config: Dictionary = {}
var _meta: Dictionary = {}
var _queue: Array = []
var _tokens: Dictionary = {}
var _status: int = Status.NOT_CONFIGURED
var _status_detail: String = ""
var _last_upload_attempt_unix: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_config = _load_json_file(CONFIG_PATHS[0])
	if _config.is_empty():
		_config = _load_json_file(CONFIG_PATHS[1])
	_meta = _load_json_file(META_PATH)
	_queue = _load_json_file(QUEUE_PATH).get("items", [])
	_tokens = _load_json_file(TOKENS_PATH)
	if not is_configured():
		_status = Status.NOT_CONFIGURED
		_status_detail = "Sem cloud_save_config.json. Cross-save desligado; só save local."
	elif _tokens.is_empty():
		_status = Status.NOT_SIGNED_IN
		_status_detail = "Faça login no Google para ligar o cross-save."
	elif not _queue.is_empty():
		_status = Status.PENDING
		_status_detail = "Há envios na fila esperando sincronizar."
	else:
		_status = Status.SYNCED


# ---------------------------------------------------------------------------
# Configuração (fora do repositório)
# ---------------------------------------------------------------------------


## Verdadeiro quando existe cloud_save_config.json com um client_id real
## (qualquer coisa diferente do placeholder).
func is_configured() -> bool:
	var client_id: String = String(_config.get("client_id", ""))
	return client_id != "" and client_id != PLACEHOLDER_CLIENT_ID


## Configuração carregada (só para leitura). O client_secret é opcional
## no fluxo PKCE de aplicativo desktop; no iOS o login usa o SDK nativo.
func get_config() -> Dictionary:
	return _config.duplicate(true)


## Verdadeiro quando há um token de acesso válido (ou renovável).
func is_signed_in() -> bool:
	return (
		String(_tokens.get("access_token", "")) != ""
		and String(_tokens.get("refresh_token", "")) != ""
	)


# ---------------------------------------------------------------------------
# Estado / status (para mostrar na tela)
# ---------------------------------------------------------------------------


func get_status() -> int:
	return _status


## Texto simples do estado atual, pronto para mostrar ao jogador.
func status_text() -> String:
	match _status:
		Status.NOT_CONFIGURED:
			return "Cross-save desligado (sem configuração)."
		Status.NOT_SIGNED_IN:
			return "Cross-save desligado. Faça login no Google."
		Status.OFFLINE:
			return "Sem internet. O progresso fica guardado e sincroniza depois."
		Status.SYNCED:
			return "Progresso sincronizado com o Google Drive."
		Status.PENDING:
			return "Sincronização pendente. Vai enviar quando houver internet."
		Status.CONFLICT:
			return "O progresso mudou no PC e no iPhone. Escolha qual manter."
		Status.ERROR:
			return "Erro na sincronização: " + _status_detail
	return "Cross-save: estado desconhecido."


func _set_status(status: int, detail: String = "") -> void:
	_status = status
	_status_detail = detail


# ---------------------------------------------------------------------------
# Revisão do save (o coração da detecção de conflito)
# ---------------------------------------------------------------------------


## Impressão digital do save local: muda sempre que qualquer campo muda.
## Serve para saber se o save local mudou desde a última sincronização.
func local_fingerprint(state: Dictionary) -> String:
	return JSON.stringify(state).sha256_text()


## Revisão local atual: número que sobe 1 a cada envio bem-sucedido.
func _local_revision() -> int:
	return int(_meta.get("revision", 0))


## Metadados do último estado sincronizado (a "revisão-base"):
## revision = nossa contagem de envios; remote_md5 = o que o Drive tinha;
## base_hash = impressão digital do save que foi sincronizado.
func _save_meta() -> void:
	_write_json_file(META_PATH, _meta)


func _load_meta_defaults() -> void:
	if not _meta.has("revision"):
		_meta["revision"] = 0
	if not _meta.has("remote_md5"):
		_meta["remote_md5"] = ""
	if not _meta.has("base_hash"):
		_meta["base_hash"] = ""
	if not _meta.has("remote_file_id"):
		_meta["remote_file_id"] = ""
	if not _meta.has("last_sync_unix"):
		_meta["last_sync_unix"] = 0


# ---------------------------------------------------------------------------
# Login — PC (OAuth com PKCE no navegador) e iOS (SDK nativo)
# ---------------------------------------------------------------------------


## Login no PC: abre o navegador do sistema, o jogador autoriza com a
## conta Google e o Google devolve o código para 127.0.0.1:8765.
## Retorna true quando o login deu certo. Em caso de erro, emite
## login_required e devolve false. NÃO guarda senha nenhuma.
func sign_in_desktop() -> bool:
	if not is_configured():
		_set_status(Status.NOT_CONFIGURED, "Sem cloud_save_config.json.")
		login_required.emit()
		return false
	var verifier: String = _random_verifier()
	var challenge: String = _code_challenge(verifier)
	var redirect_uri: String = "http://127.0.0.1:%d/" % LOOPBACK_PORT
	var auth_query: String = (
		(
			"?response_type=code&client_id=%s&redirect_uri=%s&scope=%s"
			+ "&code_challenge=%s&code_challenge_method=S256"
			+ "&access_type=offline&prompt=consent"
		)
		% [
			String(_config.get("client_id", "")).uri_encode(),
			redirect_uri.uri_encode(),
			DRIVE_SCOPE.uri_encode(),
			challenge,
		]
	)
	var auth_url: String = GOOGLE_AUTH_URL + auth_query
	var server: TCPServer = TCPServer.new()
	if server.listen(LOOPBACK_PORT, "127.0.0.1") != OK:
		_set_status(Status.ERROR, "Não consegui abrir a porta local de login.")
		return false
	OS.shell_open(auth_url)
	var code: String = ""
	var deadline: float = Time.get_ticks_msec() / 1000.0 + 120.0
	while Time.get_ticks_msec() / 1000.0 < deadline:
		if server.is_connection_available():
			var peer: StreamPeerTCP = server.take_connection()
			code = await _read_loopback_code(peer)
			break
		await get_tree().create_timer(0.2).timeout
	server.stop()
	if code == "":
		_set_status(Status.ERROR, "Login cancelado ou demorou demais.")
		return false
	return await _exchange_code_for_tokens(code, verifier, redirect_uri)


## Caminho do iOS: o SDK nativo do Google faz o login e entrega os
## tokens aqui. O resto (Drive, fila, conflito) é igual ao do PC.
## Chame também no PC se outro código já tiver os tokens.
func set_tokens(access_token: String, refresh_token: String, expires_in_sec: int) -> bool:
	if access_token == "" or refresh_token == "":
		return false
	_tokens = {
		"access_token": access_token,
		"refresh_token": refresh_token,
		"expires_at_unix": int(Time.get_unix_time_from_system()) + expires_in_sec,
	}
	_write_json_file(TOKENS_PATH, _tokens)
	_set_status(Status.SYNCED, "")
	return true


## Sai da conta Google. O save local NÃO é apagado: ele continua no
## aparelho e volta a sincronizar no próximo login. Os tokens são
## apagados deste aparelho.
func sign_out() -> void:
	_tokens = {}
	_write_json_file(TOKENS_PATH, _tokens)
	_set_status(Status.NOT_SIGNED_IN, "Faça login no Google para ligar o cross-save.")


func _read_loopback_code(peer: StreamPeerTCP) -> String:
	var code: String = ""
	var waited: float = 0.0
	while peer.get_available_bytes() <= 0 and waited < 5.0:
		await get_tree().create_timer(0.1).timeout
		waited += 0.1
	if peer.get_available_bytes() > 0:
		var result: Array = peer.get_data(peer.get_available_bytes())
		var request_text: String = (result[1] as PackedByteArray).get_string_from_utf8()
		var code_pos: int = request_text.find("code=")
		if code_pos >= 0:
			var after: String = request_text.substr(code_pos + 5)
			code = after.split("&")[0].split(" ")[0].uri_decode()
		var page: String = "<html><body><h1>Pode fechar esta aba e voltar ao jogo.</h1></body></html>"
		var response: String = (
			"HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s"
			% [page.length(), page]
		)
		peer.put_data(response.to_utf8_buffer())
	return code


func _exchange_code_for_tokens(code: String, verifier: String, redirect_uri: String) -> bool:
	var body: Dictionary = {
		"code": code,
		"client_id": String(_config.get("client_id", "")),
		"code_verifier": verifier,
		"redirect_uri": redirect_uri,
		"grant_type": "authorization_code",
	}
	# Client secret é opcional no PKCE; só vai se foi configurado de verdade.
	var secret: String = String(_config.get("client_secret", ""))
	if secret != "" and secret != PLACEHOLDER_CLIENT_SECRET:
		body["client_secret"] = secret
	var reply: Dictionary = await _http_json(
		HTTPClient.METHOD_POST,
		GOOGLE_TOKEN_URL,
		[],
		_form_encode(body),
		"application/x-www-form-urlencoded"
	)
	if reply.is_empty() or not reply.has("access_token"):
		_set_status(Status.ERROR, "O Google não devolveu o token de acesso.")
		return false
	return set_tokens(
		String(reply.get("access_token", "")),
		String(reply.get("refresh_token", "")),
		int(reply.get("expires_in", 3600))
	)


## Renova o token de acesso quando venceu. Retorna false se não der
## (aí o jogador precisa fazer login de novo).
func _refresh_access_token() -> bool:
	var refresh_token: String = String(_tokens.get("refresh_token", ""))
	if refresh_token == "":
		return false
	var body: Dictionary = {
		"refresh_token": refresh_token,
		"client_id": String(_config.get("client_id", "")),
		"grant_type": "refresh_token",
	}
	var secret: String = String(_config.get("client_secret", ""))
	if secret != "" and secret != PLACEHOLDER_CLIENT_SECRET:
		body["client_secret"] = secret
	var reply: Dictionary = await _http_json(
		HTTPClient.METHOD_POST,
		GOOGLE_TOKEN_URL,
		[],
		_form_encode(body),
		"application/x-www-form-urlencoded"
	)
	if reply.is_empty() or not reply.has("access_token"):
		return false
	_tokens["access_token"] = String(reply.get("access_token", ""))
	_tokens["expires_at_unix"] = (
		int(Time.get_unix_time_from_system()) + int(reply.get("expires_in", 3600))
	)
	_write_json_file(TOKENS_PATH, _tokens)
	return true


## Garante um token de acesso válido antes de falar com o Drive.
func _ensure_access_token() -> bool:
	if not is_signed_in():
		return false
	var expires_at: int = int(_tokens.get("expires_at_unix", 0))
	if expires_at - int(Time.get_unix_time_from_system()) > 60:
		return true
	return await _refresh_access_token()


func _auth_headers() -> PackedStringArray:
	return PackedStringArray(["Authorization: Bearer " + String(_tokens.get("access_token", ""))])


# ---------------------------------------------------------------------------
# Sincronização — decidir a direção, sem nunca sobrescrever em silêncio
# ---------------------------------------------------------------------------


## Sincroniza agora. Regras:
## - Nada mudou dos dois lados -> SYNCED, sem tocar em nada.
## - Só o local mudou -> envia (upload).
## - Só o remoto mudou -> baixa (download).
## - Os DOIS mudaram -> CONFLICT: preserva os dois e pede ao jogador.
## - Sem internet -> OFFLINE e o envio vai para a fila.
## Retorna o Status final e emite sync_finished(status).
func sync_now() -> int:
	_load_meta_defaults()
	if not is_configured():
		_set_status(Status.NOT_CONFIGURED, "Sem cloud_save_config.json.")
		sync_finished.emit(_status)
		return _status
	if not is_signed_in():
		_set_status(Status.NOT_SIGNED_IN, "Faça login no Google para ligar o cross-save.")
		login_required.emit()
		sync_finished.emit(_status)
		return _status
	var local_state: Dictionary = SaveStore.load_state()
	if local_state.is_empty():
		local_state = RPG.fresh()
	if not RPG.valid(local_state):
		_set_status(Status.ERROR, "Save local inválido. Nada foi enviado.")
		sync_finished.emit(_status)
		return _status
	var local_hash: String = local_fingerprint(local_state)
	var local_changed: bool = local_hash != String(_meta.get("base_hash", ""))
	var remote: Dictionary = await check_remote()
	if remote.has("offline") and bool(remote["offline"]):
		_set_status(Status.OFFLINE, "Sem internet no momento.")
		if local_changed:
			enqueue_upload(local_state)
		sync_finished.emit(_status)
		return _status
	if remote.has("error"):
		_set_status(Status.ERROR, String(remote.get("error", "Erro no Drive.")))
		sync_finished.emit(_status)
		return _status
	var remote_exists: bool = bool(remote.get("exists", false))
	var remote_changed: bool = (
		remote_exists and String(remote.get("md5", "")) != String(_meta.get("remote_md5", ""))
	)
	if not remote_exists and not local_changed:
		# Primeira vez dos dois lados vazios: nada a fazer.
		_set_status(Status.SYNCED, "")
		sync_finished.emit(_status)
		return _status
	if not remote_exists and local_changed:
		return await _finish_upload(local_state, local_hash)
	if local_changed and remote_changed:
		# CONFLITO: os dois lados mudaram desde a última sincronização.
		# Preserva os dois saves e NÃO decide nada sozinho.
		var remote_state: Dictionary = await download_state()
		if remote_state.is_empty():
			_set_status(Status.ERROR, "Conflito detectado, mas não consegui baixar o save remoto.")
			sync_finished.emit(_status)
			return _status
		_save_conflict_copies(local_state, remote_state)
		_set_status(Status.CONFLICT, "Os dois lados mudaram desde a última sincronização.")
		conflict_detected.emit()
		sync_finished.emit(_status)
		return _status
	if remote_changed:
		return await _finish_download()
	if local_changed:
		return await _finish_upload(local_state, local_hash)
	_set_status(Status.SYNCED, "")
	sync_finished.emit(_status)
	return _status


## Chamado pelo jogo sempre que o save local muda (inclusive no autosave
## de 15 s). Se houver internet e login, tenta enviar; senão, enfileira.
## Respeita o intervalo mínimo entre envios para não sobrecarregar.
func notify_local_save_changed(state: Dictionary) -> void:
	if not is_configured() or not is_signed_in():
		return
	if not RPG.valid(state):
		return
	var now_unix: int = int(Time.get_unix_time_from_system())
	if now_unix - _last_upload_attempt_unix < MIN_UPLOAD_INTERVAL_SEC:
		enqueue_upload(state)
		return
	_last_upload_attempt_unix = now_unix
	if await sync_now() == Status.OFFLINE:
		enqueue_upload(state)


## Envia o save local agora (sem checar o remoto antes). Use sync_now()
## no fluxo normal; upload_now() é só para o botão "Enviar agora".
func upload_now() -> bool:
	_load_meta_defaults()
	var state: Dictionary = SaveStore.load_state()
	if state.is_empty() or not RPG.valid(state):
		_set_status(Status.ERROR, "Save local inválido. Nada foi enviado.")
		return false
	var result: int = await _finish_upload(state, local_fingerprint(state))
	return result == Status.SYNCED


## Baixa o save remoto agora e aplica no local (sem checar conflito).
## Use sync_now() no fluxo normal; download_now() é só para o botão
## "Baixar agora" — e só aparece quando não há conflito pendente.
func download_now() -> bool:
	if _status == Status.CONFLICT:
		_set_status(Status.CONFLICT, "Resolva o conflito antes de baixar.")
		return false
	var result: int = await _finish_download()
	return result == Status.SYNCED


func _finish_upload(state: Dictionary, state_hash: String) -> int:
	_last_upload_attempt_unix = int(Time.get_unix_time_from_system())
	var ok: bool = await _upload_to_drive(state)
	if not ok:
		_set_status(Status.OFFLINE, "Não consegui enviar. Ficou na fila para tentar depois.")
		enqueue_upload(state)
		sync_finished.emit(_status)
		return _status
	# Confirma o md5 que o Drive guardou (a resposta do upload nem
	# sempre traz o md5): sem isso, o próximo sync acharia que o
	# remoto mudou e baixaria o arquivo que acabamos de enviar.
	var remote_meta: Dictionary = await check_remote()
	_meta["remote_md5"] = String(remote_meta.get("md5", ""))
	_meta["revision"] = _local_revision() + 1
	_meta["base_hash"] = state_hash
	_meta["last_sync_unix"] = int(Time.get_unix_time_from_system())
	_save_meta()
	_remove_queue_uploads()
	_set_status(Status.SYNCED, "")
	sync_finished.emit(_status)
	return _status


func _finish_download() -> int:
	var remote_meta: Dictionary = await check_remote()
	var remote_state: Dictionary = await download_state()
	if remote_state.is_empty():
		_set_status(Status.ERROR, "Não consegui baixar o save do Drive.")
		sync_finished.emit(_status)
		return _status
	if not RPG.valid(remote_state):
		_set_status(Status.ERROR, "O save do Drive está inválido. Seu save local foi preservado.")
		sync_finished.emit(_status)
		return _status
	if not SaveStore.write_state(remote_state):
		_set_status(Status.ERROR, "Não consegui gravar o save baixado no aparelho.")
		sync_finished.emit(_status)
		return _status
	_meta["remote_md5"] = String(remote_meta.get("md5", ""))
	_meta["base_hash"] = local_fingerprint(remote_state)
	_meta["last_sync_unix"] = int(Time.get_unix_time_from_system())
	_save_meta()
	_set_status(Status.SYNCED, "")
	sync_finished.emit(_status)
	return _status


# ---------------------------------------------------------------------------
# Conflito — preservar os dois, jogador escolhe
# ---------------------------------------------------------------------------


## Salva as duas versões do conflito em arquivos separados, para o
## jogador comparar (ou para recuperar depois, mesmo se ele errar).
func _save_conflict_copies(local_state: Dictionary, remote_state: Dictionary) -> void:
	_write_json_file(CONFLICT_LOCAL_PATH, local_state)
	_write_json_file(CONFLICT_REMOTE_PATH, remote_state)


## A versão local que estava em conflito (a do aparelho atual).
func load_conflict_local() -> Dictionary:
	return _load_json_file(CONFLICT_LOCAL_PATH)


## A versão remota que estava em conflito (a que veio do outro aparelho).
func load_conflict_remote() -> Dictionary:
	return _load_json_file(CONFLICT_REMOTE_PATH)


## Verdadeiro quando há um conflito esperando a escolha do jogador.
func has_conflict() -> bool:
	return _status == Status.CONFLICT


## Resolve o conflito com a escolha do jogador:
## - "local": mantém o save deste aparelho e envia ele para a nuvem.
## - "remote": usa o save que veio do outro aparelho neste aparelho.
## As cópias do conflito continuam guardadas até a próxima
## sincronização bem-sucedida. Nunca mescla os dois saves.
func resolve_conflict(choice: String) -> bool:
	if _status != Status.CONFLICT:
		return false
	if choice == "local":
		var local_state: Dictionary = load_conflict_local()
		if local_state.is_empty() or not RPG.valid(local_state):
			_set_status(Status.ERROR, "A cópia local do conflito está inválida.")
			return false
		# O save local já é o escolhido; só falta enviar.
		_set_status(Status.SYNCED, "")
		var ok: bool = await _upload_to_drive(local_state)
		if not ok:
			enqueue_upload(local_state)
			_set_status(Status.OFFLINE, "Escolha guardada. Vai enviar quando houver internet.")
			return true
		var remote_meta: Dictionary = await check_remote()
		_meta["remote_md5"] = String(remote_meta.get("md5", ""))
		_meta["revision"] = _local_revision() + 1
		_meta["base_hash"] = local_fingerprint(local_state)
		_meta["last_sync_unix"] = int(Time.get_unix_time_from_system())
		_save_meta()
		_clear_conflict_copies()
		_set_status(Status.SYNCED, "")
		sync_finished.emit(_status)
		return true
	if choice == "remote":
		var remote_state: Dictionary = load_conflict_remote()
		if remote_state.is_empty() or not RPG.valid(remote_state):
			_set_status(Status.ERROR, "A cópia remota do conflito está inválida.")
			return false
		if not SaveStore.write_state(remote_state):
			_set_status(Status.ERROR, "Não consegui gravar o save escolhido.")
			return false
		var remote_meta: Dictionary = await check_remote()
		_meta["remote_md5"] = String(remote_meta.get("md5", ""))
		_meta["base_hash"] = local_fingerprint(remote_state)
		_meta["last_sync_unix"] = int(Time.get_unix_time_from_system())
		_save_meta()
		_clear_conflict_copies()
		_set_status(Status.SYNCED, "")
		sync_finished.emit(_status)
		return true
	return false


func _clear_conflict_copies() -> void:
	# Só apaga as cópias depois que a escolha já foi sincronizada.
	# Enquanto houver conflito pendente, os dois arquivos ficam.
	if FileAccess.file_exists(CONFLICT_LOCAL_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CONFLICT_LOCAL_PATH))
	if FileAccess.file_exists(CONFLICT_REMOTE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CONFLICT_REMOTE_PATH))


# ---------------------------------------------------------------------------
# Fila offline — persistente, nunca perde um envio em silêncio
# ---------------------------------------------------------------------------


## Coloca um envio na fila (arquivo user://cloud-save-queue.json).
## A fila sobrevive a fechar o jogo: nada se perde se faltar internet.
func enqueue_upload(state: Dictionary) -> bool:
	if not RPG.valid(state):
		return false
	var entry: Dictionary = {
		"op": "upload",
		"state": state,
		"queued_at_unix": int(Time.get_unix_time_from_system()),
		"attempts": 0,
	}
	# Se já houver um envio na fila, troca pelo mais novo: só o save
	# mais recente precisa subir (o antigo já está dentro do novo).
	for i in range(_queue.size()):
		if String(_queue[i].get("op", "")) == "upload":
			_queue[i] = entry
			_save_queue()
			if _status != Status.CONFLICT:
				_set_status(Status.PENDING, "Envio na fila.")
			return true
	_queue.append(entry)
	_save_queue()
	if _status != Status.CONFLICT:
		_set_status(Status.PENDING, "Envio na fila.")
	return true


## Quantos envios estão esperando na fila.
func pending_upload_count() -> int:
	return _queue.size()


## Tenta enviar tudo que está na fila, em ordem. Para no primeiro
## erro ou conflito e mantém o resto na fila (nunca apaga sem enviar).
func process_queue() -> void:
	if _queue.is_empty():
		return
	if not is_configured() or not is_signed_in():
		return
	while not _queue.is_empty():
		var entry: Dictionary = _queue[0]
		var state: Dictionary = entry.get("state", {})
		if not RPG.valid(state):
			_queue.pop_front()
			_save_queue()
			continue
		var result: int = await sync_now()
		if result == Status.SYNCED:
			# sync_now() já enviou e limpou a fila.
			continue
		if result == Status.CONFLICT:
			# Conflito: para tudo e espera o jogador escolher.
			return
		# Offline ou erro: conta a tentativa e tenta de novo depois.
		entry["attempts"] = int(entry.get("attempts", 0)) + 1
		_queue[0] = entry
		_save_queue()
		if int(entry.get("attempts", 0)) >= MAX_QUEUE_ATTEMPTS:
			_set_status(
				Status.ERROR,
				"Não consegui enviar após várias tentativas. O envio continua na fila."
			)
		return


func _remove_queue_uploads() -> void:
	_queue.clear()
	_save_queue()


func _save_queue() -> void:
	_write_json_file(QUEUE_PATH, {"items": _queue})


# ---------------------------------------------------------------------------
# Google Drive API v3 (pasta appDataFolder)
# ---------------------------------------------------------------------------


## Procura o save na nuvem e devolve os metadados:
## {"exists": bool, "file_id": String, "md5": String,
##  "modified_time": String, "revision": int}
## Se não houver internet, devolve {"offline": true}.
## Se o Drive recusar, devolve {"error": String}.
func check_remote() -> Dictionary:
	if not await _ensure_access_token():
		return {"offline": true}
	var query: String = "name = '%s' and trashed = false" % REMOTE_FILE_NAME
	var url: String = (
		DRIVE_FILES_URL
		+ (
			"?spaces=appDataFolder&q=%s&fields=files(id,name,md5Checksum,modifiedTime,appProperties)"
			% query.uri_encode()
		)
	)
	var reply: Dictionary = await _http_json(HTTPClient.METHOD_GET, url, _auth_headers())
	if reply.has("offline"):
		return {"offline": true}
	if reply.has("error"):
		return {"error": String(reply.get("error", "Erro ao consultar o Drive."))}
	var files: Array = reply.get("files", [])
	if files.is_empty():
		return {"exists": false}
	var file_info: Dictionary = files[0]
	var app_props: Dictionary = file_info.get("appProperties", {})
	# Leitura pura: NÃO atualiza _meta aqui. O md5 guardado em _meta só
	# muda depois de um upload ou download bem-sucedido — é ele que o
	# sync_now() compara para saber se o remoto mudou.
	return {
		"exists": true,
		"file_id": String(file_info.get("id", "")),
		"md5": String(file_info.get("md5Checksum", "")),
		"modified_time": String(file_info.get("modifiedTime", "")),
		"revision": int(app_props.get("jujutsu_revision", 0)),
	}


## Baixa o save do Drive e devolve o Dictionary. Devolve {} se falhar
## ou se o conteúdo não for um JSON válido.
func download_state() -> Dictionary:
	var remote: Dictionary = await check_remote()
	if not bool(remote.get("exists", false)):
		return {}
	var file_id: String = String(remote.get("file_id", ""))
	if not await _ensure_access_token():
		return {}
	var url: String = DRIVE_FILES_URL + "/" + file_id + "?alt=media"
	var http: HTTPRequest = _new_http_request()
	var err: Error = http.request(url, _auth_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		return {}
	var result: Array = await http.request_completed
	http.queue_free()
	if int(result[1]) != 200:
		return {}
	var text: String = (result[3] as PackedByteArray).get_string_from_utf8()
	if text.length() > MAX_SAVE_BYTES:
		return {}
	var data: Variant = JSON.parse_string(text)
	return data if data is Dictionary else {}


## Envia o save para o Drive. Cria o arquivo na primeira vez e atualiza
## nas seguintes, gravando a revisão nova nas appProperties.
## Retorna false sem internet ou se o Drive recusar.
func _upload_to_drive(state: Dictionary) -> bool:
	if not RPG.valid(state):
		return false
	if not await _ensure_access_token():
		return false
	var save_json: String = JSON.stringify(state)
	if save_json.length() > MAX_SAVE_BYTES:
		return false
	var new_revision: int = _local_revision() + 1
	var remote: Dictionary = await check_remote()
	if remote.has("offline"):
		return false
	var file_id: String = String(remote.get("file_id", ""))
	var metadata: Dictionary = {
		"name": REMOTE_FILE_NAME,
		"mimeType": "application/json",
		"appProperties": {"jujutsu_revision": str(new_revision)},
	}
	var http: HTTPRequest = _new_http_request()
	var err: Error = OK
	var result: Array = []
	if file_id == "":
		# Criar: multipart (metadados + conteúdo) na appDataFolder.
		metadata["parents"] = ["appDataFolder"]
		var body: PackedByteArray = _multipart_body(JSON.stringify(metadata), save_json)
		var create_headers: PackedStringArray = _auth_headers()
		create_headers.append("Content-Type: multipart/related; boundary=jujutsu-boundary")
		err = http.request_raw(
			DRIVE_UPLOAD_URL + "?uploadType=multipart", create_headers, HTTPClient.METHOD_POST, body
		)
	else:
		# Atualizar: só o conteúdo (os metadados já existem).
		var update_headers: PackedStringArray = _auth_headers()
		update_headers.append("Content-Type: application/json")
		err = http.request(
			DRIVE_UPLOAD_URL + "/" + file_id + "?uploadType=media",
			update_headers,
			HTTPClient.METHOD_PATCH,
			save_json
		)
	if err != OK:
		http.queue_free()
		return false
	result = await http.request_completed
	http.queue_free()
	if int(result[1]) != 200:
		return false
	var reply_text: String = (result[3] as PackedByteArray).get_string_from_utf8()
	var reply: Variant = JSON.parse_string(reply_text)
	if not reply is Dictionary:
		return false
	_meta["remote_file_id"] = String(reply.get("id", file_id))
	_meta["remote_md5"] = String(reply.get("md5Checksum", ""))
	_save_meta()
	return true


func _multipart_body(metadata_json: String, media_json: String) -> PackedByteArray:
	var boundary: String = "jujutsu-boundary"
	var body: String = ""
	body += "--" + boundary + "\r\n"
	body += "Content-Type: application/json; charset=UTF-8\r\n\r\n"
	body += metadata_json + "\r\n"
	body += "--" + boundary + "\r\n"
	body += "Content-Type: application/json\r\n\r\n"
	body += media_json + "\r\n"
	body += "--" + boundary + "--\r\n"
	return body.to_utf8_buffer()


# ---------------------------------------------------------------------------
# Utilidades: HTTP, JSON, OAuth PKCE
# ---------------------------------------------------------------------------


func _new_http_request() -> HTTPRequest:
	var http: HTTPRequest = HTTPRequest.new()
	http.timeout = 30.0
	add_child(http)
	return http


## Requisição HTTP que devolve um Dictionary. Em falha de rede devolve
## {"offline": true}; em erro HTTP devolve {"error": String}.
func _http_json(
	method: int,
	url: String,
	headers: PackedStringArray = [],
	body: String = "",
	content_type: String = "application/json"
) -> Dictionary:
	var http: HTTPRequest = _new_http_request()
	var all_headers: PackedStringArray = headers.duplicate()
	if body != "":
		all_headers.append("Content-Type: " + content_type)
	var err: Error = http.request(url, all_headers, method, body)
	if err != OK:
		http.queue_free()
		return {"offline": true}
	var result: Array = await http.request_completed
	http.queue_free()
	var http_result: int = int(result[0])
	var status_code: int = int(result[1])
	var text: String = (result[3] as PackedByteArray).get_string_from_utf8()
	if http_result != HTTPRequest.RESULT_SUCCESS:
		return {"offline": true}
	var data: Variant = JSON.parse_string(text)
	if not data is Dictionary:
		return {"error": "Resposta inesperada do servidor (HTTP %d)." % status_code}
	if status_code < 200 or status_code >= 300:
		var message: String = String(
			data.get("error_description", data.get("error", "Erro HTTP %d." % status_code))
		)
		return {"error": message}
	return data


func _random_verifier() -> String:
	var chars: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
	var out: String = ""
	for i in range(64):
		out += chars.substr(_rng.randi_range(0, chars.length() - 1), 1)
	return out


## Monta um corpo application/x-www-form-urlencoded a partir de um
## Dictionary (usado no endpoint de token do Google).
func _form_encode(params: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for key in params.keys():
		parts.append(String(key).uri_encode() + "=" + String(params[key]).uri_encode())
	return "&".join(parts)


func _code_challenge(verifier: String) -> String:
	var digest: PackedByteArray = verifier.sha256_buffer()
	return _base64url(digest)


func _base64url(data: PackedByteArray) -> String:
	var encoded: String = Marshalls.raw_to_base64(data)
	encoded = encoded.replace("+", "-").replace("/", "_")
	while encoded.ends_with("="):
		encoded = encoded.substr(0, encoded.length() - 1)
	return encoded


func _load_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text: String = file.get_as_text()
	file.close()
	var data: Variant = JSON.parse_string(text)
	return data if data is Dictionary else {}


func _write_json_file(path: String, data: Dictionary) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return file.get_error() == OK
