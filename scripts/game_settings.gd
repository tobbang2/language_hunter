extends Node
## 통합 설정 (Autoload "GameSettings"). user://settings.cfg (ConfigFile) 에 자동 저장 — 웹에서는 IndexedDB 라
## 브라우저를 새로고침해도 유지된다. 값이 바뀌면 changed 신호로 HUD·월드·오디오가 즉시 반영한다.
##
## ▶ 새 설정 추가 방법 (코드 몇 줄):
##   1) SCHEMA 에 한 줄: "key": {"section": 섹션 id, "type": "choice"|"slider"|"toggle", "default": 값,
##        "label": [한국어, English], ("options": [값...], "option_labels": [[한, 영]...] — choice 전용)}
##   2) ORDER 에 key 를 원하는 위치에 넣는다 → 설정 팝업에 자동으로 줄이 생긴다.
##   3) 쓰는 곳에서 GameSettings.get_value("key") 를 읽거나 changed 신호를 받는다.
## 새 섹션은 SECTIONS 에 한 줄 추가.

const PATH := "user://settings.cfg"
const SAVE_DELAY := 0.4                  # 슬라이더를 움직이는 동안은 모아서 한 번에 저장
const SFX_BUS := "SFX"                   # 효과음 (BGM·발음을 뺀 모든 AudioStreamPlayer)
const VOICE_BUS := "Voice"               # 단어 발음 음성 파일 (TTS 는 tts_speak 볼륨으로)
const BGM_GROUP := &"bgm_player"         # BgmManager 의 BGM 플레이어 그룹 (효과음 버스로 옮기지 않는다)

signal changed(key: String, value: Variant)

const SECTIONS := [
	{"id": "learning", "title": ["학습 & 난이도", "Learning & Level"]},
	{"id": "sound", "title": ["사운드", "Sound"]},
	{"id": "more", "title": ["더 보기", "More"]},
]
const SCHEMA := {
	"difficulty": {"section": "learning", "type": "choice", "default": 2, "options": [1, 2, 3],
		"label": ["난이도 (가방·산소통)", "Level (pack / tank)"],
		"option_labels": [["1단계", "Lv.1"], ["2단계", "Lv.2"], ["3단계", "Lv.3"]]},
	"letter_density": {"section": "learning", "type": "choice", "default": 1, "options": [0, 1, 2],
		"label": ["화면 글자 수", "Letters on screen"],
		"option_labels": [["보통", "Some"], ["많음", "Many"], ["매우 많음", "Lots!"]]},
	"muted": {"section": "sound", "type": "toggle", "default": false,
		"label": ["전체 음소거", "Mute all"]},
	"bgm_volume": {"section": "sound", "type": "slider", "default": 0.8,
		"label": ["배경음악", "Music"]},
	"sfx_volume": {"section": "sound", "type": "slider", "default": 1.0,
		"label": ["효과음", "Sound FX"]},
	"voice_volume": {"section": "sound", "type": "slider", "default": 1.0,
		"label": ["발음 (학습 음성)", "Voice (learning)"]},
	"voice_speed": {"section": "sound", "type": "choice", "default": 1.0, "options": [0.85, 1.0],
		"label": ["발음 속도", "Voice speed"],
		"option_labels": [["천천히", "Slow"], ["보통", "Normal"]]},
	"voice_wrong": {"section": "sound", "type": "toggle", "default": true,
		"label": ["오답 글자 읽어주기", "Read wrong letters"]},
	"hint_bubbles": {"section": "more", "type": "toggle", "default": true,
		"label": ["가만히 있으면 힌트 기포", "Hint bubbles when idle"]},
	"hide_known": {"section": "learning", "type": "toggle", "default": true,
		"label": ["익숙한 단어 글자 숨기기", "Hide letters of known words"]},
}
const ORDER := ["difficulty", "letter_density", "hide_known", "muted", "bgm_volume", "sfx_volume", "voice_volume", "voice_speed", "voice_wrong",
		"hint_bubbles"]

## 저장된 볼륨이 이보다 낮으면(예전 단위 버그로 0 이 저장된 경우 등) 켤 때 기본값으로 되돌린다
const MIN_SANE_VOLUME := 0.05

## 발음이 나는 동안 VoiceManager 가 효과음 버스를 살짝 낮춘다 (dB, 0 = 그대로). 설정 값은 건드리지 않는다.
var sfx_duck_db := 0.0:
	set(v):
		sfx_duck_db = v
		_apply_bus_volumes()

var _values := {}
var _cfg := ConfigFile.new()
var _save_t := -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key: String in SCHEMA:
		_values[key] = SCHEMA[key].default
	var had_file := _cfg.load(PATH) == OK
	if had_file:
		for key: String in SCHEMA:
			_values[key] = _coerce(key, _cfg.get_value(str(SCHEMA[key].section), key, SCHEMA[key].default))
	else:
		_migrate_from_save()
	var repaired := _repair_volumes()
	_ensure_buses()
	_apply_bus_volumes()
	get_tree().node_added.connect(_route_audio)
	if not had_file or repaired:
		save()


func _process(delta: float) -> void:
	if _save_t >= 0.0:
		_save_t -= delta
		if _save_t < 0.0:
			save()


func get_value(key: String) -> Variant:
	return _values.get(key, SCHEMA.get(key, {}).get("default"))


## 값 변경 → 즉시 changed 신호. save=false 면 SAVE_DELAY 뒤 한 번에 저장 (슬라이더 드래그용).
func set_value(key: String, value: Variant, save_now: bool = true) -> void:
	if not SCHEMA.has(key):
		return
	value = _coerce(key, value)
	if _values.get(key) == value:
		return
	_values[key] = value
	if key in ["sfx_volume", "voice_volume", "muted"]:
		_apply_bus_volumes()
	if save_now:
		save()
	else:
		_save_t = SAVE_DELAY
	changed.emit(key, value)


func save() -> void:
	_save_t = -1.0
	for key: String in SCHEMA:
		_cfg.set_value(str(SCHEMA[key].section), key, _values[key])
	_cfg.save(PATH)


## 이 섹션의 설정 key 들 (ORDER 순서)
func keys_in(section_id: String) -> Array[String]:
	var out: Array[String] = []
	for key: String in ORDER:
		if SCHEMA.has(key) and SCHEMA[key].section == section_id:
			out.append(key)
	return out


## 단어 발음 TTS 볼륨 (0~100)
func tts_volume() -> int:
	return 0 if bool(get_value("muted")) else roundi(float(get_value("voice_volume")) * 100.0)


func _coerce(key: String, v: Variant) -> Variant:
	var spec: Dictionary = SCHEMA[key]
	match str(spec.type):
		"slider":
			return clampf(float(v), 0.0, 1.0)
		"toggle":
			return bool(v)
		_:
			var opts: Array = spec.options
			if opts.has(v):
				return v
			for o: Variant in opts:                       # 저장 파일의 int/float 차이 (1 ↔ 1.0)
				if typeof(o) in [TYPE_INT, TYPE_FLOAT] and typeof(v) in [TYPE_INT, TYPE_FLOAT] \
						and is_equal_approx(float(o), float(v)):
					return o
			return spec.default


## 처음 실행: 예전 세이브(save_data.json)의 BGM 볼륨·음소거를 그대로 가져온다.
func _migrate_from_save() -> void:
	var sm := get_node_or_null(^"/root/SaveManager")
	if sm:
		_values["bgm_volume"] = clampf(float(sm.bgm_volume), 0.0, 1.0)
		_values["muted"] = bool(sm.is_muted)


## 비정상적으로 낮은(≈0) 볼륨이 저장돼 있으면 기본값으로 보정 → 고쳤으면 true
func _repair_volumes() -> bool:
	var fixed := false
	for key: String in ["bgm_volume", "sfx_volume", "voice_volume"]:
		if float(_values[key]) < MIN_SANE_VOLUME:
			_values[key] = SCHEMA[key].default
			fixed = true
	return fixed


## 버스는 default_bus_layout.tres 에 미리 정의한다. 웹(샘플 재생)에서 실행 중 add_bus() 를 하면
## Master 출력이 브라우저 스피커(destination)에서 끊겨 게임 전체가 무음이 되므로, 아래는 비상용일 뿐이다.
func _ensure_buses() -> void:
	for bus_name: String in [SFX_BUS, VOICE_BUS]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


func _apply_bus_volumes() -> void:
	AudioServer.set_bus_volume_db(0, 0.0)                     # Master 는 항상 0 dB (음소거는 mute 로만)
	AudioServer.set_bus_mute(0, bool(get_value("muted")))
	for pair in [[SFX_BUS, "sfx_volume"], [VOICE_BUS, "voice_volume"]]:
		var idx := AudioServer.get_bus_index(pair[0])
		if idx < 0:
			continue
		var v := float(get_value(pair[1]))
		AudioServer.set_bus_mute(idx, v <= 0.01)
		var duck := sfx_duck_db if pair[0] == SFX_BUS else 0.0
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.001)) + duck)


## 새로 생긴 효과음 플레이어를 SFX 버스로 (BGM 그룹은 제외, 발음 플레이어는 CatDiver 가 Voice 로 옮긴다)
func _route_audio(n: Node) -> void:
	if n is AudioStreamPlayer and (n as AudioStreamPlayer).bus == &"Master" and not n.is_in_group(BGM_GROUP):
		(n as AudioStreamPlayer).bus = SFX_BUS
	elif n is AudioStreamPlayer2D and (n as AudioStreamPlayer2D).bus == &"Master":
		(n as AudioStreamPlayer2D).bus = SFX_BUS
