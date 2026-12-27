extends Node
## 전역 BGM 매니저 (Autoload "BgmManager"). 게임 전체 BGM 은 이 노드의 AudioStreamPlayer 하나만 쓴다.
##
##   play_bgm("bgm_lobby" | "bgm_ocean" | "bgm_forest")  — 같은 곡이 재생 중이면 그대로 둔다 (재시작·중복 재생 없음)
##   duck_for_voice()       — 단어·음절 발음이 시작될 때 부른다 → BGM 이 0.15초 동안 20% 로 내려간다
##   register_voice_player() — 발음 플레이어의 finished 를 받아 발음이 끝나면 0.3초 동안 원래 볼륨으로
##
## 최종 볼륨 = 설정 슬라이더(bgm_volume·muted) × duck_multiplier × 곡 시작 페이드. 덕킹은 설정 값을 건드리지 않는다.
## 복구는 "최소 유지 시간이 지났고 + 재생 중인 발음(음성 파일·TTS)이 하나도 없을 때"에만 하므로, 빠르게 연달아
## 눌러도 앞 발음의 finished 가 뒤 발음 도중에 볼륨을 올리지 않는다. MAX_DUCK 초가 넘으면 무조건 복구(안전장치).

const TRACKS := {
	"bgm_lobby": "res://audio/bgm/bgm_lobby.wav",
	"bgm_ocean": "res://audio/bgm/bgm_ocean.wav",
	"bgm_forest": "res://audio/bgm/bgm_forest.wav",
}
const GROUP := &"bgm_player"         # = GameSettings.BGM_GROUP (효과음 버스로 옮기지 않는다)
const HEADROOM_DB := -15.0           # 기본 BGM 음량 약 -15 dB — 단어 학습 발음을 가리지 않게
const DUCK_LEVEL := 0.2
const DUCK_IN := 0.15
const DUCK_OUT := 0.3
const DUCK_MIN_HOLD := 0.35          # TTS 는 SPEAK_LEAD 뒤에야 말하기 시작하므로 그 틈에 복구되지 않게
const MAX_DUCK := 8.0                # 발음 종료 신호를 못 받아도 이 시간 뒤엔 복구
const FADE_IN := 0.5

var duck_multiplier := 1.0:
	set(v):
		duck_multiplier = v
		_apply_volume()
var _fade := 1.0:
	set(v):
		_fade = v
		_apply_volume()

var _player: AudioStreamPlayer
var _current := ""
var _ducked := false
var _hold_t := 0.0
var _max_t := 0.0
var _duck_tween: Tween
var _fade_tween: Tween
var _voice_players: Array[AudioStreamPlayer] = []
var _quiet := false
var _hidden := false                 # 앱이 백그라운드(웹 visibility hidden / 모바일 일시정지)면 BGM 을 틀지 않는다
var _js_visibility_cb: JavaScriptObject   # 웹 셸이 부르는 콜백 (참조를 들고 있어야 살아 있다)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.name = "BGM"
	_player.bus = &"Master"
	_player.add_to_group(GROUP)
	add_child(_player)
	GameSettings.changed.connect(func(key: String, _v: Variant) -> void:
		if key == "bgm_volume" or key == "muted":
			_apply_volume())
	# TTS 끝 신호 콜백은 VoiceManager 가 갖는다 (이벤트당 콜백이 하나뿐) — 여기선 _process 에서 상태를 본다.
	if OS.has_feature("web"):
		# web/shell.html 이 visibilitychange 때 window.lhGodotVisibility(hidden) 을 부른다.
		_js_visibility_cb = JavaScriptBridge.create_callback(func(args: Array) -> void:
			set_app_hidden(bool(args[0]) if args.size() > 0 else false))
		var win := JavaScriptBridge.get_interface("window")
		if win:
			win.lhGodotVisibility = _js_visibility_cb


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			set_app_hidden(true)
		NOTIFICATION_APPLICATION_RESUMED:
			set_app_hidden(false)


## 앱이 백그라운드로 가면(true) BGM·발음을 완전히 멈추고, 돌아오면(false) 지금 곡을 처음부터 페이드인으로 다시 튼다.
## 곡 선택(_current)은 남겨 두므로 돌아왔을 때 같은 화면의 곡이 나온다.
func set_app_hidden(h: bool) -> void:
	if h == _hidden:
		return
	_hidden = h
	if h:
		if _fade_tween:
			_fade_tween.kill()
			_fade_tween = null
		_player.stop()
		var vm := get_node_or_null(^"/root/VoiceManager")
		if vm:
			vm.clear()
		if _tts_available():
			DisplayServer.tts_stop()
	elif _current != "" and _player.stream != null:
		_start()


func is_app_hidden() -> bool:
	return _hidden


## 곡 이름("bgm_ocean" 또는 "ocean")으로 재생. 이미 그 곡이 재생 중이면 아무것도 하지 않는다.
## 다른 곡이면 지금 곡을 완전히 멈추고(스트림까지 비움) 새 곡 하나만 튼다.
func play_bgm(track_name: String) -> void:
	var id := track_name if track_name.begins_with("bgm_") else "bgm_" + track_name
	if not TRACKS.has(id):
		push_warning("BgmManager: unknown track %s" % track_name)
		return
	if id == _current and _player.stream != null:
		if not _player.playing:
			_start()                          # 웹 첫 터치 전이라 멈춰 있던 경우만 이어서 튼다
		return
	stop_bgm()
	var stream := load(TRACKS[id]) as AudioStreamWAV
	if stream == null:
		return
	if stream.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
	_player.stream = stream
	_current = id
	_start()


## 지금 곡이 정해져 있는데 멈춰 있으면 다시 튼다 (웹 오디오 잠금이 풀린 첫 터치에서 HUD 가 부른다).
func resume() -> void:
	if _current != "" and _player.stream != null and not _player.playing:
		_player.stop()                        # 웹: playing 이 false 여도 소리는 나고 있을 수 있다 → 겹치지 않게 먼저 멈춤
		_start()


func stop_bgm() -> void:
	if _fade_tween:
		_fade_tween.kill()
		_fade_tween = null
	_player.stop()
	_player.stream = null
	_current = ""


func current_track() -> String:
	return _current


func is_playing() -> bool:
	return _player.playing


## 설정 슬라이더·음소거가 바뀌었을 때 (GameSettings.changed 로도 자동 반영)
func refresh_volume() -> void:
	_apply_volume()


# ───────────────────────── 덕킹 ─────────────────────────

## 발음 하나가 시작될 때마다 부른다. 이미 줄어 있으면 유지 시간만 늘린다.
func duck_for_voice() -> void:
	_hold_t = maxf(_hold_t, DUCK_MIN_HOLD)
	_max_t = MAX_DUCK
	if _ducked:
		return
	_ducked = true
	_tween_duck(DUCK_LEVEL, DUCK_IN)


## 발음 전용 AudioStreamPlayer 를 등록 — 끝나면 복구 조건을 바로 검사한다.
func register_voice_player(p: AudioStreamPlayer) -> void:
	if p == null or _voice_players.has(p):
		return
	_voice_players.append(p)
	p.finished.connect(_try_release)


func is_ducked() -> bool:
	return _ducked


func _process(delta: float) -> void:
	if not _ducked:
		return
	_hold_t -= delta
	_max_t -= delta
	_try_release()


func _try_release() -> void:
	if not _ducked:
		return
	if _max_t > 0.0 and (_hold_t > 0.0 or _voice_active()):
		return
	_ducked = false
	_hold_t = 0.0
	_tween_duck(1.0, DUCK_OUT)


func _voice_active() -> bool:
	var vm := get_node_or_null(^"/root/VoiceManager")
	if vm and vm.is_busy():
		return true
	for p in _voice_players:
		if is_instance_valid(p) and p.playing:
			return true
	return _tts_available() and DisplayServer.tts_is_speaking()


func _tween_duck(to: float, time: float) -> void:
	if _duck_tween:
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_property(self, "duck_multiplier", to, time).set_trans(Tween.TRANS_SINE)


# ───────────────────────── 내부 ─────────────────────────

func _start() -> void:
	if DisplayServer.get_name() == "headless":     # 소리 장치 없음
		return
	if _hidden:                                    # 백그라운드에선 틀지 않는다 (돌아올 때 set_app_hidden 이 튼다)
		_player.stop()
		return
	if _fade_tween:
		_fade_tween.kill()
	_fade = 0.03
	_player.stop()                            # 같은 플레이어의 이전 재생이 남지 않게
	_player.play()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "_fade", 1.0, FADE_IN)


## 마이크로 녹음하는 놀이 동안 BGM 을 들리지 않게 (곡은 계속 흐른다)
func set_quiet(q: bool) -> void:
	_quiet = q
	_apply_volume()


func _apply_volume() -> void:
	if _player == null:
		return
	var v := float(GameSettings.get_value("bgm_volume"))
	if _quiet or v <= 0.01 or bool(GameSettings.get_value("muted")):
		_player.volume_db = -80.0
		return
	_player.volume_db = linear_to_db(v) + HEADROOM_DB + linear_to_db(maxf(duck_multiplier * _fade, 0.0001))


func _tts_available() -> bool:
	return bool(ProjectSettings.get_setting("audio/general/text_to_speech", false)) \
			and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)


func _exit_tree() -> void:
	if _player:
		_player.stop()
		_player.stream = null
